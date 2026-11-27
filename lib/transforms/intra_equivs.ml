open Lang
open Common
module E = Expr.ExprHashCons

(* constant value type; todo: expand and unify with value type used by partial evaluator *)
module VT = struct
  type t = BV of Bitvec.t | I of Z.t | Bool of bool [@@deriving eq, ord, show]

  let of_const = function
    | `Bitvector i -> BV i
    | `Bool i -> Bool i
    | `Integer i -> I i
    | _ -> failwith "idk"

  let to_const = function
    | BV i -> `Bitvector i
    | Bool i -> `Bool i
    | I i -> `Integer i

  let to_const_e = function
    | BV i -> Expr.BasilExpr.bvconst i
    | Bool i -> Expr.BasilExpr.boolconst i
    | I i -> Expr.BasilExpr.intconst i

  let hash i =
    let v = match i with BV _ -> 7 | Bool _ -> 8 | I _ -> 9 in
    let j =
      match i with
      | BV i -> Bitvec.hash i
      | Bool i -> Bool.hash i
      | I i -> Z.hash i
    in
    Hash.pair Fun.id Fun.id (v, j)
end

module Pack =
functor
  ()
  ->
  struct
    module Consed = Expr.EggExprFix (VT)
    include Expr.Make (Consed)

    let find = UnionFind.find
    let fix = Consed.fix
    let unfix = Consed.unfix

    include Constructors

    let of_var v = Consed.Var.create v |> UnionFind.find
    let expr_of_var v = rvar (Consed.Var.create v |> UnionFind.find)

    let of_expr e =
      Expr.BasilExpr.cata
        (Expr.AbstractExpr.map_var of_var
        %> Expr.AbstractExpr.map_const VT.of_const
        %> fix)
        e

    let to_expr e =
      cata
        (Expr.AbstractExpr.map_var UnionFind.get
        %> Expr.AbstractExpr.map_const VT.to_const
        %> Expr.BasilExpr.fix)
        e

    let of_const (o : Ops.AllOps.const) =
      match o with
      | `Bool i -> Some (find @@ const (Bool i))
      | `Integer i -> Some (find @@ const (I i))
      | `Bitvector i -> Some (find @@ const (BV i))
      | _ -> None

    let show e =
      let print_alg e =
        Expr.AbstractExpr.show VT.pp
          (fun f v -> Var.pp f (UnionFind.get v))
          Ops.AllOps.pp_unary Ops.AllOps.pp_binary Ops.AllOps.pp_intrin Types.pp
          Format.pp_print_string e
      in
      cata print_alg e

    let gen = Fix.Gensym.make ()
    let unwrap e = Fix.HashCons.data e |> function Consed.E e -> e

    let merge f (a : Consed.t) (b : Consed.t) =
      let f a b = Consed.H.make (E (f (unwrap a) (unwrap b))) in
      UnionFind.merge f a b

    let merge_var f a b = UnionFind.merge f a b
    let union = UnionFind.union
    let equal = UnionFind.eq
  end

module type S = module type of Pack ()

let of_expr (module P : S) e = P.of_expr e

let merge_vars v1 v2 =
  (* hack to prioritise params in 'extraction' *)
  let priority v =
    if String.ends_with ~suffix:"_in" (Var.name v) then 2
    else if String.ends_with ~suffix:"_out" (Var.name v) then 0
    else 1
  in
  if priority v1 > priority v2 then v1 else v2

let merge_vars v1 v2 = UnionFind.merge merge_vars v1 v2

let merge_fn a b =
  (*Logs.debug (fun m -> m "unify %a %a" Value.pp a Value.pp b);*)
  let open Expr.AbstractExpr in
  match (a, b) with
  | RVar { id = v1; attrib; typ }, RVar { id = v2 } ->
      RVar { id = merge_vars v1 v2; attrib; typ }
  | Constant { const = i }, Constant { const = j } ->
      if not @@ VT.equal i j then failwith "contradiction" else a
  | Constant { const; attrib; typ }, _ | _, Constant { const; attrib; typ } ->
      Constant { const; attrib; typ }
  | i, j -> j

let partial_eval_expr (module P : S) e =
  (* funny hehe *)
  let read_var v =
    P.expr_of_var v |> P.unfix |> function
    | Expr.AbstractExpr.Constant { const } -> Some (VT.to_const_e const)
    | _ -> None
  in
  let e = Expr.BasilExpr.substitute read_var e in
  Algsimp.normalise @@ Expr_eval.partial_eval_expr e

let eval_expr (module P : S) e =
  partial_eval_expr (module P : S) e |> of_expr (module P)

let const_prop_expr (module P : S) e =
  let extract_const = function
    | Expr.AbstractExpr.Constant { const = v } -> Some (VT.to_const_e v)
    | e -> None
  in
  e
  |> Expr.BasilExpr.substitute (fun v ->
      P.of_expr (Expr.BasilExpr.rvar v) |> P.unfix |> extract_const)
  |> partial_eval_expr (module P)
  |> Algsimp.normalise

let extract_expr (module P : S) e =
  P.unfix e
  |> ( function
  | Expr.AbstractExpr.RVar { id = v } ->
      Expr.BasilExpr.rvar (UnionFind.find v |> UnionFind.get)
  | Expr.AbstractExpr.Constant { const = v } -> VT.to_const_e v
  | _ -> P.to_expr e )
  |> Expr_eval.partial_eval_expr

let simplify (module P : S) e =
  let of_expr = of_expr (module P) in

  let rec simplify (e : P.Consed.t) : P.Consed.t =
    let true_v = P.const (Bool true) in
    let false_v = P.const (Bool false) in
    let binexp ~op arg1 arg2 = P.binexp ~op arg1 arg2 in
    let unexp ~op arg1 = P.unexp ~op arg1 in
    let intrin ~op args = P.applyintrin ~op args in

    let equal e i = P.equal e i in
    let expr = e in
    let expr = P.unfix e in
    let result =
      match expr with
      | Expr.AbstractExpr.BinaryExpr { op = `EQ; arg1; arg2 } ->
          let arg1 = simplify arg1 in
          let arg2 = simplify arg2 in
          if equal arg1 arg2 then true_v else binexp ~op:`EQ arg1 arg2
      | Expr.AbstractExpr.BinaryExpr
          { op = (`BVULE | `BVSLE) as op; arg1; arg2 } ->
          let arg1 = simplify arg1 in
          let arg2 = simplify arg2 in
          if equal arg1 arg2 then true_v else binexp ~op arg1 arg2
      | Expr.AbstractExpr.ApplyIntrin { op = `AND; args } ->
          let args = List.map simplify args in
          if List.for_all (equal true_v) args then true_v
          else if List.exists (equal false_v) args then false_v
          else intrin ~op:`AND args
      | Expr.AbstractExpr.ApplyIntrin { op = `OR; args } ->
          let args = List.map simplify args in
          if List.exists (equal true_v) args then true_v
          else intrin ~op:`AND args
      | o -> P.fix @@ Expr.AbstractExpr.map simplify o
    in
    let _ = P.merge merge_fn e result in
    result
  in
  simplify e

let analyse_expr (module P : S) e =
  e |> const_prop_expr (module P) |> of_expr (module P) |> simplify (module P)

let analyse_phi (module P : S) lhs rhs =
  let lhs = P.of_var lhs in
  let rhs = List.map P.of_var rhs in
  match rhs with
  | [ h ] ->
      ignore (merge_vars h lhs);
      Some ()
  | h :: tl ->
      if List.for_all (P.equal h) tl then
        if not (P.equal lhs h) then (
          ignore (merge_vars h lhs);
          Some ())
        else None
      else None
  | _ -> None

let analyse_stmt (module P : S) stmt =
  let s =
    Stmt.map ~f_lvar:P.of_var ~f_rvar:P.of_var
      ~f_expr:(analyse_expr (module P))
      stmt
  in
  let did_anything = ref false in
  let cond_unif = function
    | a, b ->
        let lhs = P.rvar a in
        ignore @@ P.merge merge_fn lhs b;
        if not @@ P.equal lhs b then (
          ignore @@ P.merge merge_fn lhs b;
          did_anything := true)
        else ()
  in
  (match s with Stmt.Instr_Assign { al } -> List.iter cond_unif al | _ -> ());
  if !did_anything then Some () else None

let analyse_stmt (module S : S) ~widen st (v : Analysis.Dataflow_graph.Vertex.t)
    =
  (*Logs.debug (fun m -> m "%s" (Analysis.Dataflow_graph.Vertex.show v));*)
  match snd v with
  | Entry | Return -> None
  | Stmt (widen, stmt) -> analyse_stmt (module S) stmt
  | Phi { lhs; rhs; widen_point } -> analyse_phi (module S) lhs rhs

let extract_var (module P : S) v = P.of_var v |> UnionFind.find |> UnionFind.get

let replace_phi (module P : S) (phi : Var.t Block.phi) =
  let extract_var = extract_var (module P) in
  let lhs = extract_var phi.lhs in
  let rhs = List.map (Pair.map_snd extract_var) phi.rhs in
  Some Block.{ lhs; rhs }

let phi_redundant (phi : Var.t Block.phi) =
  List.for_all (snd %> Var.equal phi.lhs) phi.rhs

let assigns_redundant assigns =
  let equal (v, e) =
    Expr.BasilExpr.unfix e |> function
    | RVar { id } -> Var.equal v id
    | _ -> false
  in
  let assigns = List.filter (not % equal) assigns in
  assigns

let filter_stmt stmt =
  match stmt with
  | Stmt.Instr_Assign { al; attrib } ->
      begin match assigns_redundant al with
      | [] -> None
      | al -> Some (Stmt.Instr_Assign { al; attrib })
      end
  | o -> Some o

let transform_proc (module P : S) =
  let extract_var = extract_var (module P) in
  let extract_expr = extract_expr (module P) in
  Procedure.map_blocks_nondet (fun (id, b) ->
      let b =
        b
        |> Block.map ~phi:Fun.id
             (Stmt.map ~f_lvar:extract_var ~f_rvar:extract_var
                ~f_expr:(analyse_expr (module P) %> extract_expr))
      in
      Vector.filter_map_in_place filter_stmt b.stmts;
      { b with phis = List.filter (not % phi_redundant) b.phis })

let analyse_proc p =
  let module P = Pack () in
  Analysis.Dataflow_graph.SimpleSolver.fixpoint_fwd
    ~transfer:(analyse_stmt (module P))
    ~initial:() p;
  transform_proc (module P) p

let%expect_test "blah" =
  let module P = Pack () in
  let v = Var.create "blah" Boolean in
  let a = P.of_var v in
  let b = P.of_var v in
  if P.equal a b then print_endline "ok";
  [%expect {| ok |}]

let%expect_test "blah2" =
  let module P = Pack () in
  let v = Var.create "blah" Boolean in
  let a = P.expr_of_var v in
  let b = P.expr_of_var v in
  let c = P.expr_of_var (Var.create "c" Boolean) in
  let d = P.merge merge_fn a b in
  if P.equal d a then print_endline "ok";
  [%expect {| ok |}]

let%expect_test "blah2" =
  let module P = Pack () in
  let v = Var.create "blah" Boolean in
  let value = of_expr (module P) (Expr.BasilExpr.boolconst true) in
  let a = P.expr_of_var v in
  let d = P.merge merge_fn a value in
  let b = P.expr_of_var v in
  let c = P.expr_of_var (Var.create "c" Boolean) in
  let d = P.merge merge_fn a c in
  let d = P.merge merge_fn c b in
  let rvar = Expr.BasilExpr.rvar v in
  let e = P.find @@ of_expr (module P) rvar in
  let nv = P.expr_of_var (Var.create "blah" Boolean) in
  let nnv = P.expr_of_var v in
  if P.equal d a then print_endline "ok";
  print_endline
    (Expr.BasilExpr.to_string
    @@ extract_expr (module P) (of_expr (module P) rvar));
  print_endline (P.show e);
  print_endline (P.show value);
  print_endline (P.show b);
  print_endline (P.show nv);
  print_endline (P.show nnv);
  [%expect
    {|
    ok
    blah:bool
    RVar {attrib = {  }; id = blah:bool; typ = bool}
    Constant {attrib = {  }; const = (Intra_equivs.VT.Bool true); typ = bool}
    Constant {attrib = {  }; const = (Intra_equivs.VT.Bool true); typ = bool}
    Constant {attrib = {  }; const = (Intra_equivs.VT.Bool true); typ = bool}
    Constant {attrib = {  }; const = (Intra_equivs.VT.Bool true); typ = bool}
    |}]

let%expect_test "vars" =
  let a = Var.create "a" Boolean in
  let b = Var.create "a" Boolean in
  assert (Var.to_int a = Var.to_int b)
