let sanitise =
  String.map (function
    | c when CCChar.is_letter_ascii c || CCChar.is_digit_ascii c -> c
    | _ -> '_')

let quote = Printf.sprintf {|%S|}
let escape = String.escaped

(** Module parameter type of {!Graph.Graphviz.Dot}. *)
module type DotSig = sig
  open Graph.Graphviz

  type t

  module V : sig
    type t
  end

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

(** Modifies the given {!DotSig} so that it is a subgraph of the given [parent]
    graph. *)
let make_subgraph_of (type t) ~(parent : Graph.Graphviz.DotAttributes.subgraph)
    (dot : (module DotSig with type t = t)) : (module DotSig with type t = t) =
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

    The vertices/edges of each {!DotSig} are kept totally disconnected from any
    other {!DotSig}'s vertices/edges. *)
let union_dot_graphs (type t1 t2) (dot1 : (module DotSig with type t = t1))
    (dot2 : (module DotSig with type t = t2)) :
    (module DotSig with type t = Either.t) =
  let module Dot1 = (val dot1) in
  let module Dot2 = (val dot2) in
  (module struct
    type nonrec t = t list

    module V = struct
      type t = (Dot1.V.t, Dot2.V.t) Either.t
    end

    module E = struct
      type t = (Dot1.E.t, Dot2.E.t) Either.t

      let src = Either.map ~left:Dot1.E.src ~right:Dot2.E.src
      let dst = Either.map ~left:Dot1.E.dst ~right:Dot2.E.dst
    end

    let iter_vertex
  end)
