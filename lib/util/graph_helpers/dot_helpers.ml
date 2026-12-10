open CCFun.Infix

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

module DotGraphCombinators (DOT : sig
  type t
  type v
  type e
end) =
struct
  module type DotSig' =
    DotSig with type t = DOT.t and type V.t = DOT.v and type E.t = DOT.e

  (** Modifies the given {!DotSig} so that it is a subgraph of the given
      [parent] graph. *)
  let make_subgraph_of ~(parent : Graph.Graphviz.DotAttributes.subgraph)
      (dot : (module DotSig')) : (module DotSig') =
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
  let union (dots : (module DotSig') list) :
      (module DotSig with type t = DOT.t list) =
    (module struct
      type t = DOT.t list

      module V = struct
        type t = int * DOT.v
      end

      module E = struct
        type t = int * DOT.e

        let src (i, e) =
          let module X = (val List.nth dots i) in
          (i, X.E.src e)

        let dst (i, e) =
          let module X = (val List.nth dots i) in
          (i, X.E.dst e)
      end

      let iter_vertex k =
        List.iteri (fun i ->
            let module X = (val List.nth dots i) in
            X.iter_vertex (fun v -> k (i, v)))

      let iter_edges_e k =
        List.iteri (fun i ->
            let module X = (val List.nth dots i) in
            X.iter_edges_e (fun e -> k (i, e)))

      let graph_attributes =
        CCList.flat_map_i (fun i ->
            let module X = (val List.nth dots i) in
            X.graph_attributes)

      let default_vertex_attributes =
        CCList.flat_map_i (fun i ->
            let module X = (val List.nth dots i) in
            X.default_vertex_attributes)

      let default_edge_attributes =
        CCList.flat_map_i (fun i ->
            let module X = (val List.nth dots i) in
            X.default_edge_attributes)

      let vertex_name (i, v) =
        let module X = (val List.nth dots i) in
        X.vertex_name v

      let vertex_attributes (i, v) =
        let module X = (val List.nth dots i) in
        X.vertex_attributes v

      let edge_attributes (i, e) =
        let module X = (val List.nth dots i) in
        X.edge_attributes e

      let get_subgraph (i, v) =
        let module X = (val List.nth dots i) in
        X.get_subgraph v
    end)
end
