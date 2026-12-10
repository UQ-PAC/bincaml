(** Pretty-printing of the graph to Dot format. *)

open Bincaml_util.Graph_helpers.Dot_helpers

include Graph.Graphviz.Dot (struct
  include DotGraphWithSelf (struct
    include Graph_internal
    include DotDefaults

    let edge_attributes (_, edge, _) =
      [ `Label (escape (Graph_types.show_relation edge)) ]

    let graph_attributes _ = [ `Rankdir `LeftToRight ]
    let vertex_name v = quote (Graph_types.show_vert v)
    let vertex_attributes v = [ `Fontname "Mono"; `Label "" ]
  end)

  let get_subgraph (v, g) =
    match
      Graph_query.function_of_block g v
      |> Option.map (Graph_query.function_name g)
      |> Option.map (Graph_query.self_data g)
    with
    | Some (Symbol_data { name }) ->
        let sg_name = sanitise name and sg_parent = None in
        let sg_attributes = [ `Label name; `Fontsize 16 ] in
        Some { Graph.Graphviz.DotAttributes.sg_name; sg_attributes; sg_parent }
    | _ | (exception _) -> None
end)
