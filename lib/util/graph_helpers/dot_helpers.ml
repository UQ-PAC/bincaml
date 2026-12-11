(** Utilities to implement and compose DOT generators for Ocamlgraph's
    {!Graph.Graphviz.Dot}. *)

open CCFun.Infix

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

(** A module for {!Graph.Graphviz.Dot} where the graph itself is available
    alongside the vertices and edges.

    This allows for the vertex and edge rendering functions to inspect other
    parts of the graph. *)
module DotGraphWithSelf (G : DotSig) :
  DotSig with type V.t = G.V.t * G.t and type E.t = G.E.t * G.t and type t = G.t =
struct
  type t = G.t

  module V = struct
    type nonrec t = G.V.t * G.t
  end

  module E = struct
    type nonrec t = G.E.t * G.t

    let src (x, extra) = (G.E.src x, extra)
    let dst (x, extra) = (G.E.dst x, extra)
  end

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

module DotGraphCombinators (DOT : sig
  module V : Graph.Sig.ANY_TYPE
  module E : Graph.Sig.ANY_TYPE
end) =
struct
  module type DotSig' = DotSig with type V.t = DOT.V.t and type E.t = DOT.E.t

  include DOT

  (** Modifies the given {!DotSig} so that it produces a subgraph of the given
      [parent] graph. *)
  let make_subgraph_of (type t)
      ~(parent : Graph.Graphviz.DotAttributes.subgraph)
      (dot : (module DotSig' with type t = t)) :
      (module DotSig' with type t = t) =
    (module struct
      include (val dot)

      let get_subgraph gr =
        Some
          (match get_subgraph gr with
          | None -> parent
          | Some ({ sg_parent = None } as sg) ->
              { sg with sg_parent = Some parent.sg_name }
          | Some sg -> sg)
    end)

  (** Combines the given list of {!DotSig} into one single {!DotSig}.

      The vertices/edges of each {!DotSig} are kept totally disconnected from
      any other {!DotSig}'s vertices/edges. *)
  let union (type t) (dots : (module DotSig' with type t = t) list) :
      (module DotSig with type t = t list) =
    (* Extracts a value from the [i]-th packed module. *)
    let nth i f =
      let module X = (val List.nth dots i) in
      f (module X : DotSig' with type t = t)
    in

    (module struct
      type nonrec t = t list

      module V = struct
        type t = int * DOT.V.t
      end

      module E = struct
        type t = int * DOT.E.t

        let src (i, e) = (i, nth i (fun (module X) -> X.E.src) e)
        let dst (i, e) = (i, nth i (fun (module X) -> X.E.dst) e)
      end

      let iter_vertex k =
        List.iteri (fun i ->
            nth i (fun (module X) -> X.iter_vertex) (fun v -> k (i, v)))

      let iter_edges_e k =
        List.iteri (fun i ->
            nth i (fun (module X) -> X.iter_edges_e) (fun e -> k (i, e)))

      let graph_attributes =
        CCList.flat_map_i (fun i ->
            nth i (fun (module X) -> X.graph_attributes))

      let default_vertex_attributes =
        CCList.flat_map_i (fun i ->
            nth i (fun (module X) -> X.default_vertex_attributes))

      let default_edge_attributes =
        CCList.flat_map_i (fun i ->
            nth i (fun (module X) -> X.default_edge_attributes))

      let vertex_name (i, v) = nth i (fun (module X) -> X.vertex_name) v

      let vertex_attributes (i, v) =
        nth i (fun (module X) -> X.vertex_attributes) v

      let edge_attributes (i, e) = nth i (fun (module X) -> X.edge_attributes) e
      let get_subgraph (i, v) = nth i (fun (module X) -> X.get_subgraph) v
    end)

  let precompute (type t) (module Dot : DotSig' with type t = t) (g : t) :
      (module DotSig with type t = unit) =
    let verts = Iter.to_array (Fun.flip Dot.iter_vertex g) in
    let vert_to_index : Dot.V.t -> int =
      let vert_indices_by_name =
        Iter.of_array verts
        |> Iter.mapi (fun i v -> (Dot.vertex_name v, i))
        |> Iter.to_hashtbl
      in
      fun v -> Hashtbl.find vert_indices_by_name (Dot.vertex_name v)
    in
    let edges = Iter.to_array (Fun.flip Dot.iter_edges_e g) in

    let precompute_for vals f = Array.get (Array.map f vals) in

    (module struct
      type t = unit

      module V = struct
        type t = int
      end

      module E = struct
        type t = int

        let src = precompute_for edges (Dot.E.src %> vert_to_index)
        let dst = precompute_for edges (Dot.E.dst %> vert_to_index)
      end

      let iter_vertex k () = Array.iteri (fun i _ -> k i) verts
      let iter_edges_e k () = Array.iteri (fun i _ -> k i) edges
      let graph_attributes = Fun.const (Dot.graph_attributes g)

      let default_vertex_attributes =
        Fun.const (Dot.default_vertex_attributes g)

      let default_edge_attributes = Fun.const (Dot.default_edge_attributes g)
      let vertex_name = precompute_for verts Dot.vertex_name
      let vertex_attributes = precompute_for verts Dot.vertex_attributes
      let edge_attributes = precompute_for edges Dot.edge_attributes
      let get_subgraph = precompute_for verts Dot.get_subgraph
    end)
end
