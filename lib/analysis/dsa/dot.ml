open struct
  module DSGraph = Dsgraph
  module NodeFlags = Node_flags
end

open Bincaml_util.Common
open Bincaml_util.Graph_helpers

type dsa_phase = [ `Local | `BU | `TD ]

let show_dsa_phase : dsa_phase -> string =
  [%derive.show: [ `Local | `BU | `TD ]]

(** {1 Ocamlgraph-compatible representation of DSGraph} *)

module Dsgraph_ocamlgraph = struct
  type t = DSGraph.t

  module V = struct
    type t = DSGraph.cell
  end

  module E = struct
    type t = DSGraph.cell * DSGraph.cell

    let src = fst
    let dst = snd
  end

  let iter_vertex k gr =
    DSGraph.distinct_nodes gr |> List.to_iter
    |> Iter.flat_map_l DSGraph.cells
    |> Iter.iter k

  (** Iterates over vertices, but only includes the {i first} cell of each
      record node in the graph. *)
  let iter_vertex_bases k gr =
    Fun.flip iter_vertex gr
    |> Iter.filter (fun v -> 0 = snd (DSGraph.indices_of_cell v))
    |> Iter.iter k

  let iter_edges_e k gr =
    Fun.flip iter_vertex gr
    |> Iter.flat_map (fun src ->
        match !src with
        | DSGraph.Cell { pointees } ->
            pointees |> List.to_iter |> Iter.map (fun dst -> (src, dst))
        | _ -> failwith "non-terminal cell")
    |> Iter.iter k
end

(** {1 Ocamlgraph Dot instantiation} *)

module Dsgraph_ocamlgraph_dot = struct
  include Dot_helpers.DotGraphWithSelf (struct
    include Dsgraph_ocamlgraph

    (** When using record nodes, by default, the Dot emitter will repeat the
        node declaration for each field in the record, and the entire field list
        is repeated at each declaration.

        To avoid that repetition, we want to only return the first cell of each
        record node. *)
    let iter_vertex = Dsgraph_ocamlgraph.iter_vertex_bases

    let graph_attributes g = [ `Rankdir `LeftToRight ]
    let default_vertex_attributes g = []

    (** Vertex "name" must be unique in a particular DOT file. Our graph's
        "vertices" are cells, so this needs to include the record field number.
    *)
    let vertex_name cell =
      let node, cell = DSGraph.indices_of_cell cell in
      Printf.sprintf "node%d:%d" node cell

    let get_subgraph _ = None
    let default_edge_attributes _ = []
    let edge_attributes _ = []
    let vertex_attributes _ = failwith "overridden"
  end)

  let vertex_attributes (cell, gr) =
    (* TODO: this computes sym_bases_in_nodes for each call to this function. SLOW. *)
    let sym_bases_in_nodes = DSGraph.sym_bases_in_nodes gr in
    let parent_node = DSGraph.node_of cell in
    let parent_str = DSGraph.show_node parent_node in

    let sym_base_strs =
      IDMap.find_opt (DSGraph.node_id parent_node) sym_bases_in_nodes
      |> Option.map_or ~default:Iter.empty List.to_iter
      |> Iter.map Sva.SymBase.show |> Iter.intersperse "\\n"
    in

    let cell_strs =
      DSGraph.cells parent_node |> Iter.of_list
      |> Iter.map DSGraph.show_cell_interval
      |> Iter.zip_i
      |> Iter.map (fun (i, s) -> [ "<"; string_of_int i; ">"; s ])
      |> Iter.intersperse [ "|" ] |> Iter.flat_map_l Fun.id
    in

    let parts =
      Iter.append_l
        [
          Iter.doubleton parent_str "\\n";
          sym_base_strs;
          Iter.doubleton "|" "{";
          cell_strs;
          Iter.singleton "}";
        ]
    in
    [ `Label (Iter.concat_str parts); `Shape `Record ]
end

include Graph.Graphviz.Dot (Dsgraph_ocamlgraph_dot)

open struct
  let string_of_fprint fprint x =
    let b = Buffer.create 10 in
    let fmt = Format.formatter_of_buffer b in
    Format.pp_set_margin fmt Format.pp_infinity;
    fprint fmt x;
    Format.pp_print_flush fmt ();
    Buffer.to_bytes b |> Bytes.unsafe_to_string
end

(** Renders DOT for the {!DSGraph.t} of {b one} procedure. *)
let dot_string = string_of_fprint fprint_graph

let make_dot_subgraph label =
  let sg_name = Dot_helpers.sanitise label
  and sg_attributes = [ `Label label; `Fontsize 24 ] in
  { Graph.Graphviz.DotAttributes.sg_name; sg_attributes; sg_parent = None }

let dot_graphs_of_dsgraphs ?parent (dsgraphs : DSGraph.t IDMap.t) =
  IDMap.to_iter dsgraphs
  |> Iter.map (fun (pid, g) ->
      (pid, Dot_helpers.precompute (module Dsgraph_ocamlgraph_dot) g))
  |> Iter.map2 (fun pid ->
      Dot_helpers.make_subgraph_of ~parent:(make_dot_subgraph (ID.name pid)))
  |> Iter.map (Dot_helpers.make_subgraph_of ?parent)
  |> Iter.to_list

(** Renders DOT for the {!DSGraph.t} of multiple procedures, labelling them with
    the procedure name. *)
let dot_string_of_many_procs (gs : DSGraph.t IDMap.t) =
  let module Dsgraph_of_many =
    (val dot_graphs_of_dsgraphs gs |> Dot_helpers.union_of_precomputed)
  in
  let module Dot_dsgraph_of_many = Graph.Graphviz.Dot (Dsgraph_of_many) in
  string_of_fprint Dot_dsgraph_of_many.fprint_graph ()

let dot_graphs_of_phases (phases : (dsa_phase * DSGraph.t IDMap.t) list) =
  List.to_iter phases
  |> Iter.map2 (fun phase ->
      dot_graphs_of_dsgraphs ~parent:(make_dot_subgraph (show_dsa_phase phase)))
  |> Iter.flat_map_l Fun.id |> Iter.to_list
  |> Bincaml_util.Graph_helpers.Dot_helpers.union_of_precomputed
