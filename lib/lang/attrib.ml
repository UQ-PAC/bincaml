open Common

(** associative datastructure for attributes *)

type t =
  [ `String of string
  | `Assoc of t StringMap.t
  | `Bool of bool
  | `Integer of Z.t
  | `CamlInt of int
  | `Bitvector of Bitvec.t
  | `List of t list ]
[@@deriving eq, ord]

let rec to_sexp (p : t) : Containers.Sexp.t =
  match p with
  | `String n -> `Atom n
  | `Assoc n ->
      StringMap.to_list n
      |> List.map (Pair.map (fun k -> `Atom k) to_sexp)
      |> List.map (fun (k, v) -> `List [ k; v ])
      |> fun l -> `List l
  | `Bool true -> `Atom "true"
  | `Bool false -> `Atom "false"
  | `Integer i -> `Atom (Z.to_string i)
  | `CamlInt i -> `Atom (Int.to_string i)
  | `Bitvector i -> `Atom (Bitvec.to_string i)
  | `List ls -> `List (List.map to_sexp ls)

let is_internal_key = String.starts_with ~prefix:"__"
let location_key = "__text_range"
let triggers_key = ".triggers"

let rec attrib_pretty ?(show_internal = false) (e : t) : Containers_pp.t =
  let open Containers_pp in
  match e with
  | `String s -> text_quoted s
  | `CamlInt s -> int s
  | `Bool b -> bool b
  | `Bitvector bv -> text @@ Bitvec.to_string bv
  | `Integer bv -> text @@ Z.to_string bv
  | `List s ->
      nest 2
      @@ bracket "[ "
           (fill
              (text ";" ^ newline)
              (List.map (attrib_pretty ~show_internal) s))
           " ]"
  | `Assoc sm ->
      let pairs =
        sm
        |> StringMap.filter (fun i _ ->
            show_internal || (not @@ is_internal_key i))
        |> StringMap.bindings
        |> List.map (function k, v ->
            text k ^ text " = " ^ (attrib_pretty ~show_internal) v)
      in
      let int = fill (text ";" ^ newline) pairs in
      nest 2 (bracket "{ " int " }")

type attrib_map = t StringMap.t [@@deriving eq, ord]

let to_string ?show_internal e =
  attrib_pretty ?show_internal e |> Containers_pp.Pretty.to_string ~width:80

let empty : attrib_map = StringMap.empty

let to_attrib_map : t -> attrib_map = function
  | `Assoc x -> x
  | _ -> invalid_arg "to_attrib_map: not an `Assoc"

type loc = int * int
(** a text token range; beginchar, endchar*)

let attr_of_loc l =
  let s, e = l in
  StringMap.singleton location_key (`List [ `CamlInt s; `CamlInt e ])

let join_range (a, b) (c, d) =
  (List.fold_left min a [ b; c; d ], List.fold_left max a [ b; c; d ])

let loc_of_attr l =
  match l with
  | `List [ `CamlInt s; `CamlInt e ] -> (s, e)
  | _ -> failwith "bad structure"

let join_map_locs (a : attrib_map) (b : attrib_map) =
  StringMap.merge
    (fun k l r ->
      match (l, r) with
      | ( Some (`List [ `CamlInt a; `CamlInt b ]),
          Some (`List [ `CamlInt c; `CamlInt d ]) )
        when String.equal k location_key ->
          Some
            (let a, b = join_range (a, b) (c, d) in
             `List [ `CamlInt a; `CamlInt b ])
      | _, Some a -> Some a
      | Some a, None -> Some a
      | None, None -> None)
    a b

let merge_map_shadow (a : attrib_map) (b : attrib_map) =
  StringMap.merge
    (fun _ l r ->
      match (l, r) with
      | _, Some a -> Some a
      | Some a, None -> Some a
      | None, None -> None)
    a b

let merge_assoc_shadow a b =
  match (a, b) with
  | `Assoc a, `Assoc b -> `Assoc (merge_map_shadow a b)
  | _ -> failwith "not an assoc"

let set_assoc k v a =
  match a with
  | `Assoc a -> `Assoc (StringMap.add k v a)
  | _ -> failwith "not an assoc"

let find_opt k (e : t option) =
  Option.bind e (function `Assoc es -> StringMap.find_opt k es | _ -> None)

let find_str_opt k (e : t option) =
  let open Option in
  (e >>= function `Assoc es -> StringMap.find_opt k es | _ -> None)
  >>= function
  | `String s -> Some s
  | _ -> None

let find_int_opt k (e : t option) =
  let open Option in
  (e >>= function `Assoc es -> StringMap.find_opt k es | _ -> None)
  >>= function
  | `Integer i -> Some i
  | _ -> None

let get_location a = StringMap.find_opt location_key a |> Option.map loc_of_attr

let find_loc_opt (e : t option) =
  find_opt location_key e |> Option.map loc_of_attr

let find_int_map k (m : attrib_map) =
  match StringMap.get k m with
  | Some (`CamlInt n) -> Some (Z.of_int n)
  | Some (`Integer n) -> Some n
  | _ -> None

let add_loc_error_ctx ~msg attrib continue =
  let loc =
    (fun ~msg e ->
      get_location e |> Option.map (fun l -> Errors.location_loc ~msg l))
      ~msg attrib
  in
  match loc with
  | None -> continue ()
  | Some loc ->
      Errors.update_error (Errors.add_error_context ~ctx_info:loc) continue
