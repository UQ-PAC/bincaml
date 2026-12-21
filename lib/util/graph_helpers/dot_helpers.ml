(** Utilities to implement and compose DOT generators for Ocamlgraph's
    {!Graph.Graphviz.Dot}. *)

open Common

(** {1 Helper functions} *)

(** Replaces all non-alphanumeric characters with [_]. *)
let sanitise =
  String.map (function
    | c when CCChar.is_letter_ascii c || CCChar.is_digit_ascii c -> c
    | _ -> '_')

(** Escapes special characters, then wraps it in double-quotes. *)
let quote = Printf.sprintf {|%S|}

(** Escapes special characters. *)
let escape = String.escaped

(** {!quote} is just {!escape} followed by wrapping with double-quotes. *)

(** {2 Module signatures and defaults} *)

(** Module parameter type of {!Graph.Graphviz.Dot}. *)
module type DotSig = sig
  open Graph.Graphviz

  type t

  module V : Graph.Sig.ANY_TYPE

  module E : sig
    type t

    val src : t -> V.t
    val dst : t -> V.t
  end

  val iter_vertex : (V.t -> unit) -> t -> unit
  val iter_edges_e : (E.t -> unit) -> t -> unit
  val graph_attributes : t -> DotAttributes.graph list
  val default_vertex_attributes : t -> DotAttributes.vertex list
  val vertex_name : V.t -> string
  val vertex_attributes : V.t -> DotAttributes.vertex list
  val get_subgraph : V.t -> DotAttributes.subgraph option
  val default_edge_attributes : t -> DotAttributes.edge list
  val edge_attributes : E.t -> DotAttributes.edge list
end

(** Like {!DotSig}, but with additional vertex and edge types at the top level
    of the module (these are constrained to be equal to [V.t] and [E.t], resp.).

    This allows them to be constrained in the type of a first-class module, as
    first-class modules can only have constrained top-level type variables. *)
module type DotSig' = sig
  type t
  type v
  type e

  include DotSig with type t := t and type V.t = v and type E.t = e
end

(** Default implementations for some {!Graph.Graphviz.Dot} parameter functions,
    returning empty for various DOT attributes. *)
module DotDefaults = struct
  let graph_attributes = []
  let default_vertex_attributes _ = []
  let default_edge_attributes _ = []
  let vertex_attributes _ = []
  let get_subgraph _ = None
  let edge_attributes _ = []
end

(** {2 DOT graph with self} *)

(** A module for {!Graph.Graphviz.Dot} where the graph itself is available
    alongside the vertices and edges.

    This allows for the vertex and edge rendering functions to inspect other
    parts of the graph. *)
module DotGraphWithSelf (G : DotSig) :
  DotSig' with type t = G.t and type v = G.V.t * G.t and type e = G.E.t * G.t =
struct
  module V = struct
    type nonrec t = G.V.t * G.t
  end

  module E = struct
    type nonrec t = G.E.t * G.t

    let src (x, extra) = (G.E.src x, extra)
    let dst (x, extra) = (G.E.dst x, extra)
  end

  type t = G.t
  type v = V.t
  type e = E.t

  let iter_vertex k gr = G.iter_vertex (fun x -> k (x, gr)) gr
  let iter_edges_e k gr = G.iter_edges_e (fun x -> k (x, gr)) gr
  let graph_attributes = G.graph_attributes
  let default_vertex_attributes = G.default_vertex_attributes
  let default_edge_attributes = G.default_edge_attributes
  let vertex_name (x, _) = G.vertex_name x
  let vertex_attributes (x, _) = G.vertex_attributes x
  let get_subgraph (x, _) = G.get_subgraph x
  let edge_attributes (x, _) = G.edge_attributes x
end

(** {2 Nesting (subgraphs) of DOT graphs} *)

(** Modifies the given {!DotSig} so that it produces a subgraph of the given
    [parent] graph.

    This implementation is a bit of a hack. This is needed because subgraphs are
    attached to a vertex, but this causes problems when a subgraph only wraps
    other subgraphs. In that case, there is no vertex with the wrapping subgraph
    as its immediate parent, and so that subgraph never gets printed. *)
let make_subgraph_of (type t v e) ?parent
    (module DOT : DotSig' with type t = t and type v = v and type e = e) :
    (module DotSig'
       with type t = t
        and type v = (v, unit) Either.t
        and type e = e) =
  let open Graph.Graphviz.DotAttributes in
  let parent_name = Option.map (fun x -> x.sg_name) parent in
  let prefix =
    match parent_name with
    | None -> Fun.id
    | Some parent_name -> fun s -> parent_name ^ "_" ^ s
  in

  (module struct
    open struct
      type (!'a, !'b) either = ('a, 'b) Either.t = Left of 'a | Right of 'b
    end

    module V = struct
      type t = (v, unit) either
    end

    module E = struct
      type t = e

      let src x = Left (DOT.E.src x)
      let dst x = Left (DOT.E.dst x)
    end

    type t = DOT.t
    type v = V.t
    type e = E.t

    let iter_vertex k gr =
      Fun.flip DOT.iter_vertex gr
      |> Iter.map Either.left
      |> Iter.cons (Either.Right ())
      |> Iter.iter k

    let iter_edges_e = DOT.iter_edges_e
    let graph_attributes = DOT.graph_attributes
    let default_vertex_attributes = DOT.default_vertex_attributes
    let default_edge_attributes = DOT.default_edge_attributes
    let edge_attributes = DOT.edge_attributes

    let vertex_name =
      ( function Left v -> DOT.vertex_name v | Right () -> "subgraph_vertex" )
      %> Option.map_or ~default:Fun.id String.cat parent_name

    let vertex_attributes = function
      | Left v -> DOT.vertex_attributes v
      | Right () -> [ `Style `Invis ]

    let get_subgraph v =
      (match v with Left v -> DOT.get_subgraph v | Right () -> None)
      |> function
      | Some sg ->
          let sg_name = prefix sg.sg_name
          and sg_parent =
            Option.map prefix sg.sg_parent |> Option.or_ ~else_:parent_name
          in
          Some { sg with sg_name; sg_parent }
      | None -> parent
  end)

(** {2 Union of DOT graphs} *)

(** Combines the given iterable of {!DotSig} into one single {!DotSig}.

    The vertices/edges of each {!DotSig} are kept totally disconnected from any
    other {!DotSig}'s vertices/edges. *)
let union (type t v e)
    (dots : (module DotSig' with type t = t and type v = v and type e = e) list)
    : (module DotSig' with type t = t list) =
  let dots = Array.of_list dots in
  (* Extracts a value from the [i]-th packed module. *)
  let nth i f =
    let module X = (val Array.get dots i) in
    f (module X : DotSig' with type t = t and type v = v and type e = e)
  in

  (module struct
    module V = struct
      type t = int * v
    end

    module E = struct
      type t = int * e

      let src (i, e) = (i, nth i (fun (module X) -> X.E.src) e)
      let dst (i, e) = (i, nth i (fun (module X) -> X.E.dst) e)
    end

    type nonrec t = t list
    type v = V.t
    type e = E.t

    let iter_vertex k =
      List.iteri (fun i ->
          nth i (fun (module X) -> X.iter_vertex) (fun v -> k (i, v)))

    let iter_edges_e k =
      List.iteri (fun i ->
          nth i (fun (module X) -> X.iter_edges_e) (fun e -> k (i, e)))

    let graph_attributes =
      CCList.flat_map_i (fun i -> nth i (fun (module X) -> X.graph_attributes))

    let default_vertex_attributes =
      CCList.flat_map_i (fun i ->
          nth i (fun (module X) -> X.default_vertex_attributes))

    let default_edge_attributes =
      CCList.flat_map_i (fun i ->
          nth i (fun (module X) -> X.default_edge_attributes))

    let vertex_name (i, v) =
      Printf.sprintf "union%d_%s" i (nth i (fun (module X) -> X.vertex_name) v)

    let vertex_attributes (i, v) =
      nth i (fun (module X) -> X.vertex_attributes) v

    let edge_attributes (i, e) = nth i (fun (module X) -> X.edge_attributes) e
    let get_subgraph (i, v) = nth i (fun (module X) -> X.get_subgraph) v
  end)

let contramap (type t1 t2 v e) (f : t2 -> t1)
    (module DOT : DotSig' with type t = t1 and type v = v and type e = e) :
    (module DotSig' with type t = t2 and type v = v and type e = e) =
  (module struct
    include DOT

    type t = t2

    let iter_vertex k = f %> iter_vertex k
    let iter_edges_e k = f %> iter_edges_e k
    let graph_attributes = f %> graph_attributes
    let default_vertex_attributes = f %> default_vertex_attributes
    let default_edge_attributes = f %> default_edge_attributes
  end)

let union_of_precomputed (type v e)
    (dots :
      (module DotSig' with type t = unit and type v = v and type e = e) list) :
    (module DotSig' with type t = unit) =
  let module Unioned = (val union dots) in
  (module (val contramap
                 (fun () -> List.map (Fun.const ()) dots)
                 (module Unioned)))

(** {2 Precompute a DOT graph} *)

let const (type t v e)
    (module DOT : DotSig' with type t = t and type v = v and type e = e) (g : t)
    : (module DotSig' with type t = unit and type v = v and type e = e) =
  contramap (fun () -> g) (module DOT)

let precompute (type t) (module DOT : DotSig' with type t = t) (g : t) :
    (module DotSig' with type t = unit and type v = string and type e = int) =
  let verts =
    Fun.flip DOT.iter_vertex g
    |> Iter.map (fun v -> (DOT.vertex_name v, v))
    |> StringMap.of_iter
  and edges = Iter.to_array (Fun.flip DOT.iter_edges_e g) in

  let precompute_verts f = Fun.flip StringMap.find (StringMap.map f verts)
  and precompute_edges f = Array.get (Array.map f edges) in

  (module struct
    type t = unit
    type v = string (* vertex_name is used as the precomputed vertex *)
    type e = int

    module V = struct
      type t = v
    end

    module E = struct
      type t = e

      let src = precompute_edges (DOT.E.src %> DOT.vertex_name)
      let dst = precompute_edges (DOT.E.dst %> DOT.vertex_name)
    end

    let iter_vertex k () = StringMap.keys verts k

    let iter_edges_e k () =
      Iter.int_range ~start:0 ~stop:(Array.length edges - 1) k

    let graph_attributes = Fun.const (DOT.graph_attributes g)
    let default_vertex_attributes = Fun.const (DOT.default_vertex_attributes g)
    let default_edge_attributes = Fun.const (DOT.default_edge_attributes g)
    let vertex_name = Fun.id
    let vertex_attributes = precompute_verts DOT.vertex_attributes
    let edge_attributes = precompute_edges DOT.edge_attributes
    let get_subgraph = precompute_verts DOT.get_subgraph
  end)
