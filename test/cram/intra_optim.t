
  $ echo blah
  blah

Mostly dead computation of a conditional


  $ cat << EOF | bincaml script -
  > (load-il ../../examples/conds.il)
  > (run-transforms intra-dead-store-elim ssa)
  > (dump-il ssa.il)
  > (run-transforms equiv-partial-eval intra-dead-store-elim)
  > (dump-il pe.il)
  > (! diff ssa.il pe.il)
  > (! wc -l ssa.il)
  > (! wc -l pe.il)
  > EOF
  (load-il ../../examples/conds.il)
  (run-transforms intra-dead-store-elim ssa)
  bincaml: [WARNING] Invariants not satisfied during 'intra-dead-store-elim'. Needs [NoPhis] but only have [].
  (dump-il ssa.il)
  (run-transforms equiv-partial-eval intra-dead-store-elim)
  bincaml: [WARNING] Invariants not satisfied during 'intra-dead-store-elim'. Needs [NoPhis] but only have [SSA, Params].
  (dump-il pe.il)
  (! diff ssa.il pe.il)
  13,21c13
  <    block %inputs [
  <      (var BTypeNext_1:bv2 := BTypeNext_in:bv2, var CF_1:bv1 := CF_in:bv1,
  <       var NF_1:bv1 := NF_in:bv1, var R0_1:bv64 := R0_in:bv64,
  <       var R1_1:bv64 := R1_in:bv64, var R30_1:bv64 := R30_in:bv64,
  <       var VF_1:bv1 := VF_in:bv1, var ZF_1:bv1 := ZF_in:bv1,
  <       var _PC_1:bv64 := _PC_in:bv64,
  <       var __BranchTaken_1:bv1 := __BranchTaken_in:bv1);
  <      goto (%main_entry);
  <    ];
  ---
  >    block %inputs [ goto (%main_entry); ];
  24,29c16,17
  <      var _PC_2:bv64 := _PC_1:bv64;
  <      assert eq(_PC_2:bv64, 0x4007a4:bv64);
  <      var _PC_3:bv64 := 0x4007a4:bv64;
  <      var _PC_4:bv64 := _PC_3:bv64 { .comment = "pc-tracking eq($_PC:bv64, 0x4007a4:bv64)";
  <          .label = "pc-tracking" };
  <      assert eq(_PC_4:bv64, 0x4007a4:bv64) { .comment = "pc-tracking eq($_PC:bv64, 0x4007a4:bv64)";
  ---
  >      assert eq(_PC_in:bv64, 0x4007a4:bv64);
  >      assert true { .comment = "pc-tracking eq($_PC:bv64, 0x4007a4:bv64)";
  31,57c19,21
  <      var _PC_5:bv64 := bvadd(_PC_4:bv64, 0x4:bv64) { .label = "pc-tracking" };
  <      var R0_2:bv64 := 0x420000:bv64 { .comment = "op: 0x90000100" };
  <      var _PC_6:bv64 := bvadd(_PC_5:bv64, 0x4:bv64) { .label = "pc-tracking" };
  <      var var1_4196264_bv64_1:bv64 := R0_2:bv64 { .comment = "op: 0xf9401800" };
  <      var var2_4196264_bv64_1:bv64 := load le $mem:(bv64->bv8) bvadd(var1_4196264_bv64_1:bv64,
  <       0x30:bv64) 64 { .comment = "op: 0xf9401800" };
  <      var R0_3:bv64 := var2_4196264_bv64_1:bv64 { .comment = "op: 0xf9401800" };
  <      var _PC_7:bv64 := bvadd(_PC_6:bv64, 0x4:bv64) { .label = "pc-tracking" };
  <      var var2_4196268_bv64_1:bv64 := R0_3:bv64 { .comment = "op: 0xd142e801" };
  <      var R1_2:bv64 := bvadd(bvadd(var2_4196268_bv64_1:bv64,
  <        0xfffffffffff45fff:bv64), 0x1:bv64) { .comment = "op: 0xd142e801" };
  <      var _PC_8:bv64 := bvadd(_PC_7:bv64, 0x4:bv64) { .label = "pc-tracking" };
  <      var var2_4196272_bv64_1:bv64 := R1_2:bv64 { .comment = "op: 0xf1144421" };
  <      var VF_2:bv1 := bvnot(booltobv1(eq(sign_extend(64,
  <         bvadd(bvadd(var2_4196272_bv64_1:bv64, 0xfffffffffffffaee:bv64), 0x1:bv64)),
  <         bvadd(bvadd(sign_extend(64, var2_4196272_bv64_1:bv64),
  <           0xfffffffffffffffffffffffffffffaee:bv128), 0x1:bv128)))) { .comment = "op: 0xf1144421" };
  <      var CF_2:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <         bvadd(bvadd(var2_4196272_bv64_1:bv64, 0xfffffffffffffaee:bv64), 0x1:bv64)),
  <         bvadd(bvadd(zero_extend(64, var2_4196272_bv64_1:bv64),
  <           0xfffffffffffffaee:bv128), 0x1:bv128)))) { .comment = "op: 0xf1144421" };
  <      var ZF_2:bv1 := booltobv1(eq(bvadd(bvadd(var2_4196272_bv64_1:bv64,
  <          0xfffffffffffffaee:bv64), 0x1:bv64), 0x0:bv64)) { .comment = "op: 0xf1144421" };
  <      var NF_2:bv1 := extract(64,63, bvadd(bvadd(var2_4196272_bv64_1:bv64,
  <        0xfffffffffffffaee:bv64), 0x1:bv64)) { .comment = "op: 0xf1144421" };
  <      var R1_3:bv64 := bvadd(bvadd(var2_4196272_bv64_1:bv64,
  <        0xfffffffffffffaee:bv64), 0x1:bv64) { .comment = "op: 0xf1144421" };
  ---
  >      var var2_4196264_bv64_1:bv64 := load le $mem:(bv64->bv8) 0x420030:bv64 64 { .comment = "op: 0xf9401800" };
  >      var R1_3:bv64 := bvadd(bvadd(var2_4196264_bv64_1:bv64,
  >        0xfffffffffff46000:bv64), 0xfffffffffffffaef:bv64) { .comment = "op: 0xf1144421" };
  61c25,26
  <      var ZF_4:bv1 := ZF_2:bv1;
  ---
  >      var ZF_4:bv1 := booltobv1(eq(bvadd(bvadd(var2_4196264_bv64_1:bv64,
  >          0xfffffffffff46000:bv64), 0xfffffffffffffaef:bv64), 0x0:bv64));
  63,67c28
  <      var __BranchTaken_2:bv1 := booltobv1(true);
  <      var _PC_13:bv64 := 0x4007c4:bv64;
  <      var _PC_14:bv64 := _PC_13:bv64 { .comment = "pc-tracking eq($_PC:bv64, 0x4007c4:bv64)";
  <          .label = "pc-tracking" };
  <      assert eq(_PC_14:bv64, 0x4007c4:bv64) { .comment = "pc-tracking eq($_PC:bv64, 0x4007c4:bv64)";
  ---
  >      assert true { .comment = "pc-tracking eq($_PC:bv64, 0x4007c4:bv64)";
  69d29
  <      var _PC_15:bv64 := bvadd(_PC_14:bv64, 0x4:bv64) { .label = "pc-tracking" };
  71c31
  <      var __BranchTaken_3:bv1 := booltobv1(true) { .comment = "op: 0x17fffffe" };
  ---
  >      var __BranchTaken_3:bv1 := 0x1:bv1 { .comment = "op: 0x17fffffe" };
  79,82c39,41
  <      var ZF_3:bv1 := ZF_2:bv1;
  <      guard boolnot(eq(ZF_3:bv1, 0x1:bv1));
  <      var _PC_9:bv64 := bvadd(_PC_8:bv64, 0x4:bv64) { .label = "pc-tracking" };
  <      var _PC_10:bv64 := _PC_9:bv64 { .comment = "pc-tracking eq($_PC:bv64, 0x4007b8:bv64)";
  ---
  >      guard boolnot(eq(booltobv1(eq(bvadd(bvadd(var2_4196264_bv64_1:bv64,
  >            0xfffffffffff46000:bv64), 0xfffffffffffffaef:bv64), 0x0:bv64)), 0x1:bv1));
  >      assert true { .comment = "pc-tracking eq($_PC:bv64, 0x4007b8:bv64)";
  84,86d42
  <      assert eq(_PC_10:bv64, 0x4007b8:bv64) { .comment = "pc-tracking eq($_PC:bv64, 0x4007b8:bv64)";
  <          .label = "pc-tracking" };
  <      var _PC_11:bv64 := bvadd(_PC_10:bv64, 0x4:bv64) { .label = "pc-tracking" };
  88,89c44,45
  <      var _PC_12:bv64 := bvadd(_PC_11:bv64, 0x4:bv64) { .label = "pc-tracking" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R1_4:bv64, 0x30:bv64) R0_3:bv64 64 { .comment = "op: 0xf9001820" };
  ---
  >      var _PC_12:bv64 := 0x4007c0:bv64 { .label = "pc-tracking" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) 0x420030:bv64 var2_4196264_bv64_1:bv64 64 { .comment = "op: 0xf9001820" };
  103,105c59
  <      var _PC_18:bv64 := _PC_17:bv64 { .comment = "pc-tracking eq($_PC:bv64, 0x4007c0:bv64)";
  <          .label = "pc-tracking" };
  <      assert eq(_PC_18:bv64, 0x4007c0:bv64) { .comment = "pc-tracking eq($_PC:bv64, 0x4007c0:bv64)";
  ---
  >      assert eq(_PC_17:bv64, 0x4007c0:bv64) { .comment = "pc-tracking eq($_PC:bv64, 0x4007c0:bv64)";
  107,109d60
  <      var BTypeNext_2:bv2 := 0x0:bv2 { .comment = "op: 0xd65f03c0" };
  <      var __BranchTaken_5:bv1 := booltobv1(true) { .comment = "op: 0xd65f03c0" };
  <      var _PC_19:bv64 := R30_1:bv64 { .comment = "op: 0xd65f03c0" };
  113,120c64
  <    block %returns [
  <      (var BTypeNext_out_1:bv2 := BTypeNext_2:bv2, var CF_out_1:bv1 := CF_2:bv1,
  <       var NF_out_1:bv1 := NF_2:bv1, var R0_out_1:bv64 := R0_5:bv64,
  <       var R1_out_1:bv64 := R1_5:bv64, var VF_out_1:bv1 := VF_2:bv1,
  <       var ZF_out_1:bv1 := ZF_5:bv1, var _PC_out_1:bv64 := _PC_19:bv64,
  <       var __BranchTaken_out_1:bv1 := __BranchTaken_5:bv1);
  <      goto (%Return);
  <    ];
  ---
  >    block %returns [ goto (%Return); ];
  122,126c66,81
  <      (var BTypeNext_out:bv2 := BTypeNext_out_1:bv2, var CF_out:bv1 := CF_out_1:bv1,
  <       var NF_out:bv1 := NF_out_1:bv1, var R0_out:bv64 := R0_out_1:bv64,
  <       var R1_out:bv64 := R1_out_1:bv64, var VF_out:bv1 := VF_out_1:bv1,
  <       var ZF_out:bv1 := ZF_out_1:bv1, var _PC_out:bv64 := _PC_out_1:bv64,
  <       var __BranchTaken_out:bv1 := __BranchTaken_out_1:bv1);
  ---
  >      (var BTypeNext_out:bv2 := 0x0:bv2,
  >       var CF_out:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  >          bvadd(bvadd(var2_4196264_bv64_1:bv64, 0xfffffffffff46000:bv64),
  >           0xfffffffffffffaef:bv64)),
  >          bvadd(zero_extend(64,
  >           bvadd(var2_4196264_bv64_1:bv64, 0xfffffffffff46000:bv64)),
  >           0xfffffffffffffaef:bv128)))),
  >       var NF_out:bv1 := extract(64,63, bvadd(bvadd(var2_4196264_bv64_1:bv64,
  >         0xfffffffffff46000:bv64), 0xfffffffffffffaef:bv64)),
  >       var VF_out:bv1 := bvnot(booltobv1(eq(sign_extend(64,
  >          bvadd(bvadd(var2_4196264_bv64_1:bv64, 0xfffffffffff46000:bv64),
  >           0xfffffffffffffaef:bv64)),
  >          bvadd(sign_extend(64,
  >           bvadd(var2_4196264_bv64_1:bv64, 0xfffffffffff46000:bv64)),
  >           0xfffffffffffffffffffffffffffffaef:bv128)))),
  >       var __BranchTaken_out:bv1 := 0x1:bv1);
  (! wc -l ssa.il)
  228 ssa.il
  (! wc -l pe.il)
  183 pe.il

Sqrt: loop example

  $ cat << EOF | bincaml script -
  > (load-il ../../examples/sqrt.il)
  > (run-transforms ssa intra-dead-store-elim)
  > (dump-il ssa.il)
  > (run-transforms equiv-partial-eval )
  > (dump-il pe.il)
  > (! diff ssa.il pe.il)
  > (! wc -l ssa.il)
  > (! wc -l pe.il)
  > EOF
  (load-il ../../examples/sqrt.il)
  (run-transforms ssa intra-dead-store-elim)
  bincaml: [WARNING] Invariants not satisfied during 'intra-dead-store-elim'. Needs [NoPhis] but only have [SSA, Params].
  (dump-il ssa.il)
  (run-transforms equiv-partial-eval)
  (dump-il pe.il)
  (! diff ssa.il pe.il)
  27,30c27,28
  <      (var var1_4196328_bv64_5:bv64 := var1_4196328_bv64_3:bv64,
  <       var var1_4196336_bv64_5:bv64 := var1_4196336_bv64_3:bv64);
  <      guard boolnot(eq(var1_4196336_bv64_5:bv64,
  <        bvadd(var1_4196328_bv64_5:bv64, 0x1:bv64)));
  ---
  >      guard boolnot(eq(var1_4196336_bv64_3:bv64,
  >        bvadd(var1_4196328_bv64_3:bv64, 0x1:bv64)));
  50,51c48
  <        0xffffffff00000000:bv64),
  <       bvand(bvand(R0_18:bv64, 0xffffffff:bv64), 0xffffffff:bv64));
  ---
  >        0xffffffff00000000:bv64), bvand(R0_18:bv64, 0xffffffff:bv64));
  57,59c54,56
  <      (var R0_21:bv64 := R0_19:bv64,
  <       var var1_4196296_bv64_5:bv64 := var1_4196296_bv64_3:bv64);
  <      guard bvslt(var1_4196296_bv64_5:bv64, R0_21:bv64);
  ---
  >      var R0_21:bv64 := bvor(bvand(sign_extend(63, extract(32,31, R0_18:bv64)),
  >        0xffffffff00000000:bv64), bvand(R0_18:bv64, 0xffffffff:bv64));
  >      guard bvslt(var1_4196296_bv64_3:bv64, R0_21:bv64);
  67,69c64,68
  <      (var R0_20:bv64 := R0_19:bv64,
  <       var var1_4196296_bv64_4:bv64 := var1_4196296_bv64_3:bv64);
  <      guard boolnot(bvslt(var1_4196296_bv64_4:bv64, R0_20:bv64));
  ---
  >      var R0_19:bv64 := bvor(bvand(sign_extend(63, extract(32,31, R0_18:bv64)),
  >        0xffffffff00000000:bv64), bvand(R0_18:bv64, 0xffffffff:bv64));
  >      guard boolnot(bvslt(var1_4196296_bv64_3:bv64,
  >        bvor(bvand(sign_extend(63, extract(32,31, R0_18:bv64)),
  >          0xffffffff00000000:bv64), bvand(R0_18:bv64, 0xffffffff:bv64))));
  77,79c76
  <      (var var1_4196328_bv64_4:bv64 := var1_4196328_bv64_3:bv64,
  <       var var1_4196336_bv64_4:bv64 := var1_4196336_bv64_3:bv64);
  <      guard eq(var1_4196336_bv64_4:bv64, bvadd(var1_4196328_bv64_4:bv64, 0x1:bv64));
  ---
  >      guard eq(var1_4196336_bv64_3:bv64, bvadd(var1_4196328_bv64_3:bv64, 0x1:bv64));
  84,92c81,82
  <    block %Sqrt_return [
  <      (var R0_out_1:bv64 := var1_4196348_bv64_3:bv64,
  <       var R1_out_1:bv64 := var1_4196336_bv64_4:bv64);
  <      goto (%Return);
  <    ];
  <    block %Return [
  <      (var R0_out:bv64 := R0_out_1:bv64, var R1_out:bv64 := R1_out_1:bv64);
  <      return;
  <    ]
  ---
  >    block %Sqrt_return [ goto (%Return); ];
  >    block %Return [ return; ]
  (! wc -l ssa.il)
  93 ssa.il
  (! wc -l pe.il)
  83 pe.il


CNTLM: md4sum / complex example

  $ cat << EOF | bincaml script -
  > (load-il ../../examples/cntlm-output.il)
  > (run-transforms intra-dead-store-elim ssa)
  > (dump-il ssa.il)
  > (run-transforms equiv-partial-eval )
  > (dump-il pe.il)
  > EOF
  (load-il ../../examples/cntlm-output.il)
  (run-transforms intra-dead-store-elim ssa)
  bincaml: [WARNING] Invariants not satisfied during 'intra-dead-store-elim'. Needs [NoPhis] but only have [].
  (dump-il ssa.il)
  (run-transforms equiv-partial-eval)
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  bincaml: [WARNING] improper rewrite type: attempt to rewrite true into true
  (dump-il pe.il)

  $ cat ssa.il | grep 'proc.*md5_process' -A 250 > ssa2.il
  $ cat pe.il | grep 'proc.*md5_process' -A 250 > pc2.il
  $ wc -l ssa2.il
  2022 ssa2.il
  $ wc -l pc2.il
  1936 pc2.il
  $ diff pc2.il ssa2.il
  21c21,42
  <    block %inputs [ goto (%md5_process_block_entry); ];
  ---
  >    block %inputs [
  >      (var BTypeNext_1:bv2 := BTypeNext_in:bv2, var CF_1:bv1 := CF_in:bv1,
  >       var NF_1:bv1 := NF_in:bv1, var R0_1:bv64 := R0_in:bv64,
  >       var R1_1:bv64 := R1_in:bv64, var R10_1:bv64 := R10_in:bv64,
  >       var R11_1:bv64 := R11_in:bv64, var R12_1:bv64 := R12_in:bv64,
  >       var R13_1:bv64 := R13_in:bv64, var R14_1:bv64 := R14_in:bv64,
  >       var R15_1:bv64 := R15_in:bv64, var R16_1:bv64 := R16_in:bv64,
  >       var R17_1:bv64 := R17_in:bv64, var R18_1:bv64 := R18_in:bv64,
  >       var R19_1:bv64 := R19_in:bv64, var R2_1:bv64 := R2_in:bv64,
  >       var R20_1:bv64 := R20_in:bv64, var R21_1:bv64 := R21_in:bv64,
  >       var R22_1:bv64 := R22_in:bv64, var R23_1:bv64 := R23_in:bv64,
  >       var R24_1:bv64 := R24_in:bv64, var R25_1:bv64 := R25_in:bv64,
  >       var R26_1:bv64 := R26_in:bv64, var R27_1:bv64 := R27_in:bv64,
  >       var R28_1:bv64 := R28_in:bv64, var R29_1:bv64 := R29_in:bv64,
  >       var R3_1:bv64 := R3_in:bv64, var R30_1:bv64 := R30_in:bv64,
  >       var R31_1:bv64 := R31_in:bv64, var R4_1:bv64 := R4_in:bv64,
  >       var R5_1:bv64 := R5_in:bv64, var R6_1:bv64 := R6_in:bv64,
  >       var R7_1:bv64 := R7_in:bv64, var R8_1:bv64 := R8_in:bv64,
  >       var R9_1:bv64 := R9_in:bv64, var VF_1:bv1 := VF_in:bv1,
  >       var ZF_1:bv1 := ZF_in:bv1, var __BranchTaken_1:bv1 := __BranchTaken_in:bv1);
  >      goto (%md5_process_block_entry);
  >    ];
  24,28c45,50
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_in:bv64,
  <       0xffffffffffffff90:bv64) R29_in:bv64 64 { .comment = "op: 0xa9b97bfd" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_in:bv64,
  <       0xffffffffffffff98:bv64) R30_in:bv64 64 { .comment = "op: 0xa9b97bfd" };
  <      var R31_2:bv64 := bvadd(R31_in:bv64, 0xffffffffffffff90:bv64) { .comment = "op: 0xa9b97bfd" };
  ---
  >      var var1_4262752_bv64_1:bv64 := R31_1:bv64 { .comment = "op: 0xa9b97bfd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_1:bv64,
  >       0xffffffffffffff90:bv64) R29_1:bv64 64 { .comment = "op: 0xa9b97bfd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_1:bv64,
  >        0xffffffffffffff90:bv64), 0x8:bv64) R30_1:bv64 64 { .comment = "op: 0xa9b97bfd" };
  >      var R31_2:bv64 := bvadd(var1_4262752_bv64_1:bv64, 0xffffffffffffff90:bv64) { .comment = "op: 0xa9b97bfd" };
  30,41c52,69
  <      var R31_2:bv64 := bvadd(R31_in:bv64, 0xffffffffffffff90:bv64) { .comment = "op: 0x910003fd" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x40:bv64) R25_in:bv64 64 { .comment = "op: 0xa9046bf9" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x48:bv64) R26_in:bv64 64 { .comment = "op: 0xa9046bf9" };
  <      var R26_2:bv64 := bvand(R1_in:bv64, 0xfffffffffffffffc:bv64) { .comment = "op: 0x927ef43a" };
  <      var R26_2:bv64 := bvand(R1_in:bv64, 0xfffffffffffffffc:bv64) { .comment = "op: 0x8b1a001a" };
  <      var R26_3:bv64 := bvadd(R0_in:bv64,
  <       bvand(R1_in:bv64, 0xfffffffffffffffc:bv64)) { .comment = "op: 0x8b1a001a" };
  <      var var2_4262776_bv32_1:bv32 := load le $mem:(bv64->bv8) R2_in:bv64 32 { .comment = "op: 0x29401c59" };
  <      var var3_4262776_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R2_in:bv64,
  <       0x4:bv64) 32 { .comment = "op: 0x29401c59" };
  ---
  >      var var2_4262756_bv64_1:bv64 := R2_1:bv64 { .comment = "op: 0xaa0203eb" };
  >      var R11_2:bv64 := bvor(var1_4262756_bv64_1:bv64,
  >       bvshl(var2_4262756_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa0203eb" };
  >      var R29_2:bv64 := bvadd(R31_2:bv64, 0x0:bv64) { .comment = "op: 0x910003fd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x40:bv64) R25_1:bv64 64 { .comment = "op: 0xa9046bf9" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x40:bv64), 0x8:bv64) R26_1:bv64 64 { .comment = "op: 0xa9046bf9" };
  >      var var1_4262768_bv64_1:bv64 := R1_1:bv64 { .comment = "op: 0x927ef43a" };
  >      var R26_2:bv64 := bvand(var1_4262768_bv64_1:bv64, 0xfffffffffffffffc:bv64) { .comment = "op: 0x927ef43a" };
  >      var var1_4262772_bv64_1:bv64 := R0_1:bv64 { .comment = "op: 0x8b1a001a" };
  >      var var2_4262772_bv64_1:bv64 := R26_2:bv64 { .comment = "op: 0x8b1a001a" };
  >      var R26_3:bv64 := bvadd(var1_4262772_bv64_1:bv64,
  >       bvshl(var2_4262772_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b1a001a" };
  >      var var1_4262776_bv64_1:bv64 := R2_1:bv64 { .comment = "op: 0x29401c59" };
  >      var var2_4262776_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4262776_bv64_1:bv64,
  >       0x0:bv64) 32 { .comment = "op: 0x29401c59" };
  >      var var3_4262776_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(bvadd(var1_4262776_bv64_1:bv64,
  >        0x0:bv64), 0x4:bv64) 32 { .comment = "op: 0x29401c59" };
  44c72,73
  <      var var2_4262780_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R2_in:bv64,
  ---
  >      var var1_4262780_bv64_1:bv64 := R2_1:bv64 { .comment = "op: 0x29412448" };
  >      var var2_4262780_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4262780_bv64_1:bv64,
  46,47c75,76
  <      var var3_4262780_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R2_in:bv64,
  <       0xc:bv64) 32 { .comment = "op: 0x29412448" };
  ---
  >      var var3_4262780_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(bvadd(var1_4262780_bv64_1:bv64,
  >        0x8:bv64), 0x4:bv64) 32 { .comment = "op: 0x29412448" };
  50c79,80
  <      var var2_4262784_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R2_in:bv64,
  ---
  >      var var1_4262784_bv64_1:bv64 := R2_1:bv64 { .comment = "op: 0xb9401042" };
  >      var var2_4262784_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4262784_bv64_1:bv64,
  54c84
  <      var var2_4262788_bv32_1:bv32 := extract(32,0, R1_in:bv64) { .comment = "op: 0xb010042" };
  ---
  >      var var2_4262788_bv32_1:bv32 := extract(32,0, R1_1:bv64) { .comment = "op: 0xb010042" };
  56,57c86,88
  <      bvadd(var1_4262788_bv32_1:bv32, var2_4262788_bv32_1:bv32)) { .comment = "op: 0xb010042" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R2_in:bv64, 0x10:bv64) extract(32,0, R2_3:bv64) 32 { .comment = "op: 0xb9001162" };
  ---
  >      bvadd(var1_4262788_bv32_1:bv32,
  >       bvshl(var2_4262788_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb010042" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R11_2:bv64, 0x10:bv64) extract(32,0, R2_3:bv64) 32 { .comment = "op: 0xb9001162" };
  59,61c90,94
  <         bvsub(R1_in:bv64, zero_extend(32, extract(32,0, R2_3:bv64)))),
  <         bvsub(sign_extend(64, R1_in:bv64),
  <          sign_extend(64, zero_extend(32, extract(32,0, R2_3:bv64))))))) { .comment = "op: 0xeb22403f" };
  ---
  >         bvadd(bvadd(R1_1:bv64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))),
  >          0x1:bv64)),
  >         bvadd(bvadd(sign_extend(64, R1_1:bv64),
  >           sign_extend(64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64))))),
  >          0x1:bv128)))) { .comment = "op: 0xeb22403f" };
  63,65c96,99
  <         bvsub(R1_in:bv64, zero_extend(32, extract(32,0, R2_3:bv64)))),
  <         bvadd(zero_extend(64, R1_in:bv64),
  <          zero_extend(64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))),
  ---
  >         bvadd(bvadd(R1_1:bv64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))),
  >          0x1:bv64)),
  >         bvadd(bvadd(zero_extend(64, R1_1:bv64),
  >           zero_extend(64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64))))),
  67,70c101,104
  <      var ZF_2:bv1 := booltobv1(eq(bvsub(R1_in:bv64,
  <         zero_extend(32, extract(32,0, R2_3:bv64))), 0x0:bv64)) { .comment = "op: 0xeb22403f" };
  <      var NF_2:bv1 := extract(64,63, bvsub(R1_in:bv64,
  <       zero_extend(32, extract(32,0, R2_3:bv64)))) { .comment = "op: 0xeb22403f" };
  ---
  >      var ZF_2:bv1 := booltobv1(eq(bvadd(bvadd(R1_1:bv64,
  >          bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))), 0x1:bv64), 0x0:bv64)) { .comment = "op: 0xeb22403f" };
  >      var NF_2:bv1 := extract(64,63, bvadd(bvadd(R1_1:bv64,
  >        bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))), 0x1:bv64)) { .comment = "op: 0xeb22403f" };
  74,82c108,110
  <      (var CF_4:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvsub(R1_in:bv64, zero_extend(32, extract(32,0, R2_3:bv64)))),
  <          bvadd(zero_extend(64, R1_in:bv64),
  <           zero_extend(64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))),
  <           0x1:bv128)))),
  <       var ZF_4:bv1 := booltobv1(eq(bvsub(R1_in:bv64,
  <          zero_extend(32, extract(32,0, R2_3:bv64))), 0x0:bv64)));
  <      guard booland(boolnot(eq(CF_4:bv1, 0x1:bv1)), boolnot(eq(ZF_4:bv1, 0x0:bv1)));
  <      var __BranchTaken_2:bv1 := 0x1:bv1;
  ---
  >      (var CF_4:bv1 := CF_2:bv1, var ZF_4:bv1 := ZF_2:bv1);
  >      guard boolnot(booland(eq(CF_4:bv1, 0x1:bv1), eq(ZF_4:bv1, 0x0:bv1)));
  >      var __BranchTaken_2:bv1 := booltobv1(true);
  86,100c114,117
  <      (var CF_2:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvsub(R1_in:bv64, zero_extend(32, extract(32,0, R2_3:bv64)))),
  <          bvadd(zero_extend(64, R1_in:bv64),
  <           zero_extend(64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))),
  <           0x1:bv128)))),
  <       var ZF_2:bv1 := booltobv1(eq(bvsub(R1_in:bv64,
  <          zero_extend(32, extract(32,0, R2_3:bv64))), 0x0:bv64)));
  <      guard booland(eq(bvnot(booltobv1(eq(zero_extend(64,
  <           bvsub(R1_in:bv64, zero_extend(32, extract(32,0, R2_3:bv64)))),
  <           bvadd(zero_extend(64, R1_in:bv64),
  <            zero_extend(64, bvnot(zero_extend(32, extract(32,0, R2_3:bv64)))),
  <            0x1:bv128)))), 0x1:bv1),
  <       eq(booltobv1(eq(bvsub(R1_in:bv64, zero_extend(32, extract(32,0, R2_3:bv64))),
  <          0x0:bv64)), 0x0:bv1));
  <      var var2_4262804_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R2_in:bv64,
  ---
  >      (var CF_3:bv1 := CF_2:bv1, var ZF_3:bv1 := ZF_2:bv1);
  >      guard boolnot(boolnot(booland(eq(CF_3:bv1, 0x1:bv1), eq(ZF_3:bv1, 0x0:bv1))));
  >      var var1_4262804_bv64_1:bv64 := R11_2:bv64 { .comment = "op: 0xb9401561" };
  >      var var2_4262804_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4262804_bv64_1:bv64,
  105c122
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R2_in:bv64, 0x14:bv64) extract(32,0, R1_3:bv64) 32 { .comment = "op: 0xb9001561" };
  ---
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R11_2:bv64, 0x14:bv64) extract(32,0, R1_3:bv64) 32 { .comment = "op: 0xb9001561" };
  124,125c141,145
  <         bvsub(R0_in:bv64, R26_3:bv64)),
  <         bvsub(sign_extend(64, R0_in:bv64), sign_extend(64, R26_3:bv64))))) { .comment = "op: 0xeb1a001f" };
  ---
  >         bvadd(bvadd(R0_1:bv64, bvnot(bvshl(R26_3:bv64, zero_extend(52, 0x0:bv12)))),
  >          0x1:bv64)),
  >         bvadd(bvadd(sign_extend(64, R0_1:bv64),
  >           sign_extend(64, bvnot(bvshl(R26_3:bv64, zero_extend(52, 0x0:bv12))))),
  >          0x1:bv128)))) { .comment = "op: 0xeb1a001f" };
  127,128c147,150
  <         bvsub(R0_in:bv64, R26_3:bv64)),
  <         bvadd(zero_extend(64, R0_in:bv64), zero_extend(64, bvnot(R26_3:bv64)),
  ---
  >         bvadd(bvadd(R0_1:bv64, bvnot(bvshl(R26_3:bv64, zero_extend(52, 0x0:bv12)))),
  >          0x1:bv64)),
  >         bvadd(bvadd(zero_extend(64, R0_1:bv64),
  >           zero_extend(64, bvnot(bvshl(R26_3:bv64, zero_extend(52, 0x0:bv12))))),
  130,131c152,155
  <      var ZF_6:bv1 := booltobv1(eq(bvsub(R0_in:bv64, R26_3:bv64), 0x0:bv64)) { .comment = "op: 0xeb1a001f" };
  <      var NF_3:bv1 := extract(64,63, bvsub(R0_in:bv64, R26_3:bv64)) { .comment = "op: 0xeb1a001f" };
  ---
  >      var ZF_6:bv1 := booltobv1(eq(bvadd(bvadd(R0_1:bv64,
  >          bvnot(bvshl(R26_3:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64), 0x0:bv64)) { .comment = "op: 0xeb1a001f" };
  >      var NF_3:bv1 := extract(64,63, bvadd(bvadd(R0_1:bv64,
  >        bvnot(bvshl(R26_3:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64)) { .comment = "op: 0xeb1a001f" };
  135,138c159
  <      var CF_12:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <         bvsub(R0_in:bv64, R26_3:bv64)),
  <         bvadd(zero_extend(64, R0_in:bv64), zero_extend(64, bvnot(R26_3:bv64)),
  <          0x1:bv128))));
  ---
  >      var CF_12:bv1 := CF_6:bv1;
  140c161
  <      var __BranchTaken_6:bv1 := 0x1:bv1;
  ---
  >      var __BranchTaken_6:bv1 := booltobv1(true);
  144,169c165,179
  <      var CF_6:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <         bvsub(R0_in:bv64, R26_3:bv64)),
  <         bvadd(zero_extend(64, R0_in:bv64), zero_extend(64, bvnot(R26_3:bv64)),
  <          0x1:bv128))));
  <      guard boolnot(eq(bvnot(booltobv1(eq(zero_extend(64,
  <           bvsub(R0_in:bv64, R26_3:bv64)),
  <           bvadd(zero_extend(64, R0_in:bv64), zero_extend(64, bvnot(R26_3:bv64)),
  <            0x1:bv128)))), 0x1:bv1));
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x10:bv64) R19_in:bv64 64 { .comment = "op: 0xa90153f3" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x18:bv64) R20_in:bv64 64 { .comment = "op: 0xa90153f3" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x20:bv64) R21_in:bv64 64 { .comment = "op: 0xa9025bf5" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x28:bv64) R22_in:bv64 64 { .comment = "op: 0xa9025bf5" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x30:bv64) R23_in:bv64 64 { .comment = "op: 0xa90363f7" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x38:bv64) R24_in:bv64 64 { .comment = "op: 0xa90363f7" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x50:bv64) R27_in:bv64 64 { .comment = "op: 0xa90573fb" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x58:bv64) R28_in:bv64 64 { .comment = "op: 0xa90573fb" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x68:bv64) R2_in:bv64 64 { .comment = "op: 0xf90037eb" };
  ---
  >      var CF_7:bv1 := CF_6:bv1;
  >      guard boolnot(eq(CF_7:bv1, 0x1:bv1));
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x10:bv64) R19_1:bv64 64 { .comment = "op: 0xa90153f3" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x10:bv64), 0x8:bv64) R20_1:bv64 64 { .comment = "op: 0xa90153f3" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x20:bv64) R21_1:bv64 64 { .comment = "op: 0xa9025bf5" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x20:bv64), 0x8:bv64) R22_1:bv64 64 { .comment = "op: 0xa9025bf5" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x30:bv64) R23_1:bv64 64 { .comment = "op: 0xa90363f7" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x30:bv64), 0x8:bv64) R24_1:bv64 64 { .comment = "op: 0xa90363f7" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x50:bv64) R27_1:bv64 64 { .comment = "op: 0xa90573fb" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x50:bv64), 0x8:bv64) R28_1:bv64 64 { .comment = "op: 0xa90573fb" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x68:bv64) R11_2:bv64 64 { .comment = "op: 0xf90037eb" };
  247,249c257,261
  <      var var2_4262848_bv32_1:bv32 := load le $mem:(bv64->bv8) R0_2:bv64 32 { .comment = "op: 0x29404818" };
  <      var var3_4262848_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R0_2:bv64,
  <       0x4:bv64) 32 { .comment = "op: 0x29404818" };
  ---
  >      var var1_4262848_bv64_1:bv64 := R0_2:bv64 { .comment = "op: 0x29404818" };
  >      var var2_4262848_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4262848_bv64_1:bv64,
  >       0x0:bv64) 32 { .comment = "op: 0x29404818" };
  >      var var3_4262848_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(bvadd(var1_4262848_bv64_1:bv64,
  >        0x0:bv64), 0x4:bv64) 32 { .comment = "op: 0x29404818" };
  255c267,268
  <      bvxor(var1_4262852_bv32_1:bv32, var2_4262852_bv32_1:bv32)) { .comment = "op: 0x4a090105" };
  ---
  >      bvxor(var1_4262852_bv32_1:bv32,
  >       bvshl(var2_4262852_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x4a090105" };
  259c272,273
  <      bvand(var1_4262856_bv32_1:bv32, var2_4262856_bv32_1:bv32)) { .comment = "op: 0xa0700a5" };
  ---
  >      bvand(var1_4262856_bv32_1:bv32,
  >       bvshl(var2_4262856_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xa0700a5" };
  264,266c278,282
  <      bvxor(var1_4262864_bv32_1:bv32, var2_4262864_bv32_1:bv32)) { .comment = "op: 0x4a0900a5" };
  <      var var1_4262868_bv32_1:bv32 := 0xa478:bv32 { .comment = "op: 0x72baed41" };
  <      var R1_7:bv64 := 0xd76aa478:bv64 { .comment = "op: 0x72baed41" };
  ---
  >      bvxor(var1_4262864_bv32_1:bv32,
  >       bvshl(var2_4262864_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x4a0900a5" };
  >      var var1_4262868_bv32_1:bv32 := extract(32,0, R1_6:bv64) { .comment = "op: 0x72baed41" };
  >      var R1_7:bv64 := zero_extend(32,
  >      bvor(bvand(var1_4262868_bv32_1:bv32, 0xffff:bv32), 0xd76a0000:bv32)) { .comment = "op: 0x72baed41" };
  270c286,287
  <      bvadd(var1_4262872_bv32_1:bv32, var2_4262872_bv32_1:bv32)) { .comment = "op: 0xb1800a5" };
  ---
  >      bvadd(var1_4262872_bv32_1:bv32,
  >       bvshl(var2_4262872_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb1800a5" };
  272c289
  <      var var2_4262876_bv32_1:bv32 := 0xd76aa478:bv32 { .comment = "op: 0xb010321" };
  ---
  >      var var2_4262876_bv32_1:bv32 := extract(32,0, R1_7:bv64) { .comment = "op: 0xb010321" };
  274c291,292
  <      bvadd(var1_4262876_bv32_1:bv32, 0xd76aa478:bv32)) { .comment = "op: 0xb010321" };
  ---
  >      bvadd(var1_4262876_bv32_1:bv32,
  >       bvshl(var2_4262876_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb010321" };
  278c296,297
  <      bvadd(var1_4262880_bv32_1:bv32, var2_4262880_bv32_1:bv32)) { .comment = "op: 0xb0100a5" };
  ---
  >      bvadd(var1_4262880_bv32_1:bv32,
  >       bvshl(var2_4262880_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb0100a5" };
  282c301,302
  <      bvxor(var1_4262884_bv32_1:bv32, var2_4262884_bv32_1:bv32)) { .comment = "op: 0x4a0800f4" };
  ---
  >      bvxor(var1_4262884_bv32_1:bv32,
  >       bvshl(var2_4262884_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x4a0800f4" };
  285,286c305,307
  <      var var1_4262896_bv32_1:bv32 := 0xb756:bv32 { .comment = "op: 0x72bd18e1" };
  <      var R1_10:bv64 := 0xe8c7b756:bv64 { .comment = "op: 0x72bd18e1" };
  ---
  >      var var1_4262896_bv32_1:bv32 := extract(32,0, R1_9:bv64) { .comment = "op: 0x72bd18e1" };
  >      var R1_10:bv64 := zero_extend(32,
  >      bvor(bvand(var1_4262896_bv32_1:bv32, 0xffff:bv32), 0xe8c70000:bv32)) { .comment = "op: 0x72bd18e1" };
  290,291c311,312
  <      extract(32,0, bvlshr(bvconcat(var1_4262900_bv32_1:bv32,
  <        var2_4262900_bv32_1:bv32), 0x19:bv64))) { .comment = "op: 0x138564a5" };
  ---
  >      extract(32,0, extract(32,0, bvlshr(bvconcat(var1_4262900_bv32_1:bv32,
  >        var2_4262900_bv32_1:bv32), zero_extend(52, 0x19:bv12))))) { .comment = "op: 0x138564a5" };
  295c316,317
  <      bvadd(var1_4262904_bv32_1:bv32, var2_4262904_bv32_1:bv32)) { .comment = "op: 0xb0700a5" };
  ---
  >      bvadd(var1_4262904_bv32_1:bv32,
  >       bvshl(var2_4262904_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb0700a5" };
  297c319
  <      var var2_4262908_bv32_1:bv32 := 0xe8c7b756:bv32 { .comment = "op: 0xb010121" };
  ---
  >      var var2_4262908_bv32_1:bv32 := extract(32,0, R1_10:bv64) { .comment = "op: 0xb010121" };
  299c321,322
  <      bvadd(var1_4262908_bv32_1:bv32, 0xe8c7b756:bv32)) { .comment = "op: 0xb010121" };
  ---
  >      bvadd(var1_4262908_bv32_1:bv32,
  >       bvshl(var2_4262908_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb010121" };
  303c326,327
  <      bvand(var1_4262912_bv32_1:bv32, var2_4262912_bv32_1:bv32)) { .comment = "op: 0xa050294" };
  ---
  >      bvand(var1_4262912_bv32_1:bv32,
  >       bvshl(var2_4262912_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xa050294" };
  307c331,332
  <      bvxor(var1_4262916_bv32_1:bv32, var2_4262916_bv32_1:bv32)) { .comment = "op: 0x4a0700ae" };
  ---
  >      bvxor(var1_4262916_bv32_1:bv32,
  >       bvshl(var2_4262916_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x4a0700ae" };
  311,313c336,340
  <      bvxor(var1_4262920_bv32_1:bv32, var2_4262920_bv32_1:bv32)) { .comment = "op: 0x4a080294" };
  <      var var1_4262924_bv32_1:bv32 := 0x70db:bv32 { .comment = "op: 0x72a48402" };
  <      var R2_6:bv64 := 0x242070db:bv64 { .comment = "op: 0x72a48402" };
  ---
  >      bvxor(var1_4262920_bv32_1:bv32,
  >       bvshl(var2_4262920_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x4a080294" };
  >      var var1_4262924_bv32_1:bv32 := extract(32,0, R2_5:bv64) { .comment = "op: 0x72a48402" };
  >      var R2_6:bv64 := zero_extend(32,
  >      bvor(bvand(var1_4262924_bv32_1:bv32, 0xffff:bv32), 0x24200000:bv32)) { .comment = "op: 0x72a48402" };
  317c344,345
  <      bvadd(var1_4262928_bv32_1:bv32, var2_4262928_bv32_1:bv32)) { .comment = "op: 0xb120294" };
  ---
  >      bvadd(var1_4262928_bv32_1:bv32,
  >       bvshl(var2_4262928_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb120294" };
  319c347
  <      var var2_4262932_bv32_1:bv32 := 0x242070db:bv32 { .comment = "op: 0xb020102" };
  ---
  >      var var2_4262932_bv32_1:bv32 := extract(32,0, R2_6:bv64) { .comment = "op: 0xb020102" };
  321c349,350
  <      bvadd(var1_4262932_bv32_1:bv32, 0x242070db:bv32)) { .comment = "op: 0xb020102" };
  ---
  >      bvadd(var1_4262932_bv32_1:bv32,
  >       bvshl(var2_4262932_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb020102" };
  325c354,355
  <      bvadd(var1_4262936_bv32_1:bv32, var2_4262936_bv32_1:bv32)) { .comment = "op: 0xb010294" };
  ---
  >      bvadd(var1_4262936_bv32_1:bv32,
  >       bvshl(var2_4262936_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb010294" };
  327c357,358
  <      var var2_4262944_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R0_2:bv64,
  ---
  >      var var1_4262944_bv64_1:bv64 := R0_2:bv64 { .comment = "op: 0x29414c0b" };
  >      var var2_4262944_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4262944_bv64_1:bv64,
  329,330c360,361
  <      var var3_4262944_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R0_2:bv64,
  <       0xc:bv64) 32 { .comment = "op: 0x29414c0b" };
  ---
  >      var var3_4262944_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(bvadd(var1_4262944_bv64_1:bv64,
  >        0x8:bv64), 0x4:bv64) 32 { .comment = "op: 0x29414c0b" };
  336,337c367,368
  <      extract(32,0, bvlshr(bvconcat(var1_4262948_bv32_1:bv32,
  <        var2_4262948_bv32_1:bv32), 0x14:bv64))) { .comment = "op: 0x13945294" };
  ---
  >      extract(32,0, extract(32,0, bvlshr(bvconcat(var1_4262948_bv32_1:bv32,
  >        var2_4262948_bv32_1:bv32), zero_extend(52, 0x14:bv12))))) { .comment = "op: 0x13945294" };
  341,343c372,376
  <      bvadd(var1_4262952_bv32_1:bv32, var2_4262952_bv32_1:bv32)) { .comment = "op: 0xb1400b4" };
  <      var var1_4262956_bv32_1:bv32 := 0xceee:bv32 { .comment = "op: 0x72b837a3" };
  <      var R3_4:bv64 := 0xc1bdceee:bv64 { .comment = "op: 0x72b837a3" };
  ---
  >      bvadd(var1_4262952_bv32_1:bv32,
  >       bvshl(var2_4262952_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb1400b4" };
  >      var var1_4262956_bv32_1:bv32 := extract(32,0, R3_3:bv64) { .comment = "op: 0x72b837a3" };
  >      var R3_4:bv64 := zero_extend(32,
  >      bvor(bvand(var1_4262956_bv32_1:bv32, 0xffff:bv32), 0xc1bd0000:bv32)) { .comment = "op: 0x72b837a3" };
  347c380,381
  <      bvand(var1_4262960_bv32_1:bv32, var2_4262960_bv32_1:bv32)) { .comment = "op: 0xa1401ce" };
  ---
  >      bvand(var1_4262960_bv32_1:bv32,
  >       bvshl(var2_4262960_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xa1401ce" };
  351c385,386
  <      bvxor(var1_4262964_bv32_1:bv32, var2_4262964_bv32_1:bv32)) { .comment = "op: 0x4a1400a4" };
  ---
  >      bvxor(var1_4262964_bv32_1:bv32,
  >       bvshl(var2_4262964_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x4a1400a4" };
  355c390,391
  <      bvxor(var1_4262968_bv32_1:bv32, var2_4262968_bv32_1:bv32)) { .comment = "op: 0x4a0701ce" };
  ---
  >      bvxor(var1_4262968_bv32_1:bv32,
  >       bvshl(var2_4262968_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x4a0701ce" };
  357c393
  <      var var2_4262972_bv32_1:bv32 := 0xc1bdceee:bv32 { .comment = "op: 0xb0300e6" };
  ---
  >      var var2_4262972_bv32_1:bv32 := extract(32,0, R3_4:bv64) { .comment = "op: 0xb0300e6" };
  359c395,396
  <      bvadd(var1_4262972_bv32_1:bv32, 0xc1bdceee:bv32)) { .comment = "op: 0xb0300e6" };
  ---
  >      bvadd(var1_4262972_bv32_1:bv32,
  >       bvshl(var2_4262972_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb0300e6" };
  363c400,401
  <      bvadd(var1_4262976_bv32_1:bv32, var2_4262976_bv32_1:bv32)) { .comment = "op: 0xb0b01ce" };
  ---
  >      bvadd(var1_4262976_bv32_1:bv32,
  >       bvshl(var2_4262976_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb0b01ce" };
  368,382c406
  <      bvadd(var1_4262984_bv32_1:bv32, var2_4262984_bv32_1:bv32)) { .comment = "op: 0xb0201ce" };
  <      var var1_4262988_bv32_1:bv32 := 0xfaf:bv32 { .comment = "op: 0x72beaf81" };
  <      var R1_13:bv64 := 0xf57c0faf:bv64 { .comment = "op: 0x72beaf81" };
  <      var var2_4262992_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R0_2:bv64,
  <       0x10:bv64) 32 { .comment = "op: 0x2942540d" };
  <      var var3_4262992_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R0_2:bv64,
  <       0x14:bv64) 32 { .comment = "op: 0x2942540d" };
  <      var R13_3:bv64 := zero_extend(32, var2_4262992_bv32_1:bv32) { .comment = "op: 0x2942540d" };
  <      var R21_3:bv64 := zero_extend(32, var3_4262992_bv32_1:bv32) { .comment = "op: 0x2942540d" };
  <      var var1_4262996_bv32_1:bv32 := extract(32,0, R14_7:bv64) { .comment = "op: 0x138e3dce" };
  <      var var2_4262996_bv32_1:bv32 := extract(32,0, R14_7:bv64) { .comment = "op: 0x138e3dce" };
  <      var R14_8:bv64 := zero_extend(32,
  <      extract(32,0, bvlshr(bvconcat(var1_4262996_bv32_1:bv32,
  <        var2_4262996_bv32_1:bv32), 0xf:bv64))) { .comment = "op: 0x138e3dce" };
  <      var var1_4263000_bv32_1:bv32 := extract(32,0, R20_9:bv64) { .comment = "op: 0xb0e028e" };
  ---
  >      bvadd(var1_4262984_bv32_1:bv32,
  387,397c411,413
  <      (var CF_9:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvsub(R26_3:bv64, R0_3:bv64)),
  <          bvadd(zero_extend(64, R26_3:bv64), zero_extend(64, bvnot(R0_3:bv64)),
  <           0x1:bv128)))),
  <       var ZF_8:bv1 := booltobv1(eq(bvsub(R26_3:bv64, R0_3:bv64), 0x0:bv64)));
  <      guard booland(eq(bvnot(booltobv1(eq(zero_extend(64,
  <           bvsub(R26_3:bv64, R0_3:bv64)),
  <           bvadd(zero_extend(64, R26_3:bv64), zero_extend(64, bvnot(R0_3:bv64)),
  <            0x1:bv128)))), 0x1:bv1),
  <       eq(booltobv1(eq(bvsub(R26_3:bv64, R0_3:bv64), 0x0:bv64)), 0x0:bv1));
  <      var __BranchTaken_5:bv1 := 0x1:bv1;
  ---
  >      (var CF_11:bv1 := CF_9:bv1, var ZF_10:bv1 := ZF_8:bv1);
  >      guard booland(eq(CF_11:bv1, 0x1:bv1), eq(ZF_10:bv1, 0x0:bv1));
  >      var __BranchTaken_5:bv1 := booltobv1(true);
  401,424c417,445
  <      (var CF_10:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvsub(R26_3:bv64, R0_3:bv64)),
  <          bvadd(zero_extend(64, R26_3:bv64), zero_extend(64, bvnot(R0_3:bv64)),
  <           0x1:bv128)))),
  <       var ZF_9:bv1 := booltobv1(eq(bvsub(R26_3:bv64, R0_3:bv64), 0x0:bv64)));
  <      guard booland(boolnot(eq(CF_10:bv1, 0x1:bv1)), boolnot(eq(ZF_9:bv1, 0x0:bv1)));
  <      var var1_4265324_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x10:bv64) 64 { .comment = "op: 0xa94153f3" };
  <      var var2_4265324_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x18:bv64) 64 { .comment = "op: 0xa94153f3" };
  <      var var1_4265328_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x20:bv64) 64 { .comment = "op: 0xa9425bf5" };
  <      var var2_4265328_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x28:bv64) 64 { .comment = "op: 0xa9425bf5" };
  <      var var1_4265332_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x30:bv64) 64 { .comment = "op: 0xa94363f7" };
  <      var var2_4265332_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x38:bv64) 64 { .comment = "op: 0xa94363f7" };
  <      var var1_4265336_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x50:bv64) 64 { .comment = "op: 0xa94573fb" };
  <      var var2_4265336_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x58:bv64) 64 { .comment = "op: 0xa94573fb" };
  <      var var1_4265340_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x68:bv64) 64 { .comment = "op: 0xf94037eb" };
  ---
  >      (var CF_10:bv1 := CF_9:bv1, var ZF_9:bv1 := ZF_8:bv1);
  >      guard boolnot(booland(eq(CF_10:bv1, 0x1:bv1), eq(ZF_9:bv1, 0x0:bv1)));
  >      var var1_4265324_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_2:bv64,
  >       0x10:bv64) 64 { .comment = "op: 0xa94153f3" };
  >      var var2_4265324_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x10:bv64), 0x8:bv64) 64 { .comment = "op: 0xa94153f3" };
  >      var R19_8:bv64 := var1_4265324_bv64_1:bv64 { .comment = "op: 0xa94153f3" };
  >      var R20_19:bv64 := var2_4265324_bv64_1:bv64 { .comment = "op: 0xa94153f3" };
  >      var var1_4265328_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_2:bv64,
  >       0x20:bv64) 64 { .comment = "op: 0xa9425bf5" };
  >      var var2_4265328_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x20:bv64), 0x8:bv64) 64 { .comment = "op: 0xa9425bf5" };
  >      var R21_8:bv64 := var1_4265328_bv64_1:bv64 { .comment = "op: 0xa9425bf5" };
  >      var R22_18:bv64 := var2_4265328_bv64_1:bv64 { .comment = "op: 0xa9425bf5" };
  >      var var1_4265332_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_2:bv64,
  >       0x30:bv64) 64 { .comment = "op: 0xa94363f7" };
  >      var var2_4265332_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x30:bv64), 0x8:bv64) 64 { .comment = "op: 0xa94363f7" };
  >      var R23_6:bv64 := var1_4265332_bv64_1:bv64 { .comment = "op: 0xa94363f7" };
  >      var R24_10:bv64 := var2_4265332_bv64_1:bv64 { .comment = "op: 0xa94363f7" };
  >      var var1_4265336_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_2:bv64,
  >       0x50:bv64) 64 { .comment = "op: 0xa94573fb" };
  >      var var2_4265336_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x50:bv64), 0x8:bv64) 64 { .comment = "op: 0xa94573fb" };
  >      var R27_56:bv64 := var1_4265336_bv64_1:bv64 { .comment = "op: 0xa94573fb" };
  >      var R28_54:bv64 := var2_4265336_bv64_1:bv64 { .comment = "op: 0xa94573fb" };
  >      var var1_4265340_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_2:bv64,
  >       0x68:bv64) 64 { .comment = "op: 0xf94037eb" };
  >      var R11_5:bv64 := var1_4265340_bv64_1:bv64 { .comment = "op: 0xf94037eb" };
  502,503c523,525
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) R11_6:bv64 extract(32,0, R25_5:bv64) 32 { .comment = "op: 0x29001d79" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R11_6:bv64, 0x4:bv64) extract(32,0, R7_6:bv64) 32 { .comment = "op: 0x29001d79" };
  ---
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R11_6:bv64, 0x0:bv64) extract(32,0, R25_5:bv64) 32 { .comment = "op: 0x29001d79" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(bvadd(R11_6:bv64,
  >        0x0:bv64), 0x4:bv64) extract(32,0, R7_6:bv64) 32 { .comment = "op: 0x29001d79" };
  505,514c527,540
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R11_6:bv64, 0xc:bv64) extract(32,0, R9_5:bv64) 32 { .comment = "op: 0x29012568" };
  <      var var1_4265352_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x40:bv64) 64 { .comment = "op: 0xa9446bf9" };
  <      var var2_4265352_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x48:bv64) 64 { .comment = "op: 0xa9446bf9" };
  <      var var1_4265356_bv64_1:bv64 := bvadd(R31_in:bv64, 0xffffffffffffff90:bv64) { .comment = "op: 0xa8c77bfd" };
  <      var var2_4265356_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_in:bv64,
  <       0xffffffffffffff90:bv64) 64 { .comment = "op: 0xa8c77bfd" };
  <      var var3_4265356_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffff90:bv64), 0x8:bv64) 64 { .comment = "op: 0xa8c77bfd" };
  ---
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(bvadd(R11_6:bv64,
  >        0x8:bv64), 0x4:bv64) extract(32,0, R9_5:bv64) 32 { .comment = "op: 0x29012568" };
  >      var var1_4265352_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_2:bv64,
  >       0x40:bv64) 64 { .comment = "op: 0xa9446bf9" };
  >      var var2_4265352_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x40:bv64), 0x8:bv64) 64 { .comment = "op: 0xa9446bf9" };
  >      var R25_6:bv64 := var1_4265352_bv64_1:bv64 { .comment = "op: 0xa9446bf9" };
  >      var R26_4:bv64 := var2_4265352_bv64_1:bv64 { .comment = "op: 0xa9446bf9" };
  >      var var1_4265356_bv64_1:bv64 := R31_2:bv64 { .comment = "op: 0xa8c77bfd" };
  >      var var2_4265356_bv64_1:bv64 := load le $stack:(bv64->bv8) R31_2:bv64 64 { .comment = "op: 0xa8c77bfd" };
  >      var var3_4265356_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_2:bv64,
  >       0x8:bv64) 64 { .comment = "op: 0xa8c77bfd" };
  >      var R29_3:bv64 := var2_4265356_bv64_1:bv64 { .comment = "op: 0xa8c77bfd" };
  >      var R30_53:bv64 := var3_4265356_bv64_1:bv64 { .comment = "op: 0xa8c77bfd" };
  517c543
  <      var __BranchTaken_8:bv1 := 0x1:bv1 { .comment = "op: 0xd65f03c0" };
  ---
  >      var __BranchTaken_8:bv1 := booltobv1(true) { .comment = "op: 0xd65f03c0" };
  522,524c548,567
  <      (var BTypeNext_out_1:bv2 := 0x0:bv2,
  <       var R31_3:bv64 := bvadd(var1_4265356_bv64_1:bv64, 0x70:bv64),
  <       var __BranchTaken_out_1:bv1 := 0x1:bv1);
  ---
  >      (var BTypeNext_out_1:bv2 := BTypeNext_2:bv2, var CF_out_1:bv1 := CF_13:bv1,
  >       var NF_out_1:bv1 := NF_6:bv1, var R0_out_1:bv64 := R0_4:bv64,
  >       var R1_out_1:bv64 := R1_92:bv64, var R10_out_1:bv64 := R10_7:bv64,
  >       var R11_out_1:bv64 := R11_6:bv64, var R12_out_1:bv64 := R12_8:bv64,
  >       var R13_out_1:bv64 := R13_6:bv64, var R14_out_1:bv64 := R14_14:bv64,
  >       var R15_out_1:bv64 := R15_4:bv64, var R16_out_1:bv64 := R16_16:bv64,
  >       var R17_out_1:bv64 := R17_8:bv64, var R18_out_1:bv64 := R18_8:bv64,
  >       var R19_out_1:bv64 := R19_9:bv64, var R2_out_1:bv64 := R2_70:bv64,
  >       var R20_out_1:bv64 := R20_20:bv64, var R21_out_1:bv64 := R21_9:bv64,
  >       var R22_out_1:bv64 := R22_19:bv64, var R23_out_1:bv64 := R23_7:bv64,
  >       var R24_out_1:bv64 := R24_11:bv64, var R25_out_1:bv64 := R25_6:bv64,
  >       var R26_out_1:bv64 := R26_4:bv64, var R27_out_1:bv64 := R27_57:bv64,
  >       var R28_out_1:bv64 := R28_55:bv64, var R29_out_1:bv64 := R29_3:bv64,
  >       var R3_out_1:bv64 := R3_57:bv64, var R30_out_1:bv64 := R30_53:bv64,
  >       var R31_out_1:bv64 := R31_3:bv64, var R4_out_1:bv64 := R4_90:bv64,
  >       var R5_out_1:bv64 := R5_71:bv64, var R6_out_1:bv64 := R6_10:bv64,
  >       var R7_out_1:bv64 := R7_6:bv64, var R8_out_1:bv64 := R8_5:bv64,
  >       var R9_out_1:bv64 := R9_5:bv64, var VF_out_1:bv1 := VF_6:bv1,
  >       var ZF_out_1:bv1 := ZF_11:bv1,
  >       var __BranchTaken_out_1:bv1 := __BranchTaken_8:bv1);
  528,530c571,590
  <      (var BTypeNext_out:bv2 := 0x0:bv2,
  <       var R31_out:bv64 := bvadd(var1_4265356_bv64_1:bv64, 0x70:bv64),
  <       var __BranchTaken_out:bv1 := 0x1:bv1);
  ---
  >      (var BTypeNext_out:bv2 := BTypeNext_out_1:bv2, var CF_out:bv1 := CF_out_1:bv1,
  >       var NF_out:bv1 := NF_out_1:bv1, var R0_out:bv64 := R0_out_1:bv64,
  >       var R10_out:bv64 := R10_out_1:bv64, var R11_out:bv64 := R11_out_1:bv64,
  >       var R12_out:bv64 := R12_out_1:bv64, var R13_out:bv64 := R13_out_1:bv64,
  >       var R14_out:bv64 := R14_out_1:bv64, var R15_out:bv64 := R15_out_1:bv64,
  >       var R16_out:bv64 := R16_out_1:bv64, var R17_out:bv64 := R17_out_1:bv64,
  >       var R18_out:bv64 := R18_out_1:bv64, var R19_out:bv64 := R19_out_1:bv64,
  >       var R1_out:bv64 := R1_out_1:bv64, var R20_out:bv64 := R20_out_1:bv64,
  >       var R21_out:bv64 := R21_out_1:bv64, var R22_out:bv64 := R22_out_1:bv64,
  >       var R23_out:bv64 := R23_out_1:bv64, var R24_out:bv64 := R24_out_1:bv64,
  >       var R25_out:bv64 := R25_out_1:bv64, var R26_out:bv64 := R26_out_1:bv64,
  >       var R27_out:bv64 := R27_out_1:bv64, var R28_out:bv64 := R28_out_1:bv64,
  >       var R29_out:bv64 := R29_out_1:bv64, var R2_out:bv64 := R2_out_1:bv64,
  >       var R30_out:bv64 := R30_out_1:bv64, var R31_out:bv64 := R31_out_1:bv64,
  >       var R3_out:bv64 := R3_out_1:bv64, var R4_out:bv64 := R4_out_1:bv64,
  >       var R5_out:bv64 := R5_out_1:bv64, var R6_out:bv64 := R6_out_1:bv64,
  >       var R7_out:bv64 := R7_out_1:bv64, var R8_out:bv64 := R8_out_1:bv64,
  >       var R9_out:bv64 := R9_out_1:bv64, var VF_out:bv1 := VF_out_1:bv1,
  >       var ZF_out:bv1 := ZF_out_1:bv1,
  >       var __BranchTaken_out:bv1 := __BranchTaken_out_1:bv1);
  556c616,641
  <    block %inputs [ goto (%md5_process_bytes_entry); ];
  ---
  >    block %inputs [
  >      (var BTypeNext_1:bv2 := BTypeNext_in:bv2, var CF_1:bv1 := CF_in:bv1,
  >       var NF_1:bv1 := NF_in:bv1, var R0_1:bv64 := R0_in:bv64,
  >       var R1_1:bv64 := R1_in:bv64, var R10_1:bv64 := R10_in:bv64,
  >       var R11_1:bv64 := R11_in:bv64, var R12_1:bv64 := R12_in:bv64,
  >       var R13_1:bv64 := R13_in:bv64, var R14_1:bv64 := R14_in:bv64,
  >       var R15_1:bv64 := R15_in:bv64, var R16_1:bv64 := R16_in:bv64,
  >       var R17_1:bv64 := R17_in:bv64, var R18_1:bv64 := R18_in:bv64,
  >       var R19_1:bv64 := R19_in:bv64, var R2_1:bv64 := R2_in:bv64,
  >       var R20_1:bv64 := R20_in:bv64, var R21_1:bv64 := R21_in:bv64,
  >       var R22_1:bv64 := R22_in:bv64, var R23_1:bv64 := R23_in:bv64,
  >       var R24_1:bv64 := R24_in:bv64, var R25_1:bv64 := R25_in:bv64,
  >       var R26_1:bv64 := R26_in:bv64, var R27_1:bv64 := R27_in:bv64,
  >       var R28_1:bv64 := R28_in:bv64, var R29_1:bv64 := R29_in:bv64,
  >       var R3_1:bv64 := R3_in:bv64, var R30_1:bv64 := R30_in:bv64,
  >       var R31_1:bv64 := R31_in:bv64, var R4_1:bv64 := R4_in:bv64,
  >       var R5_1:bv64 := R5_in:bv64, var R6_1:bv64 := R6_in:bv64,
  >       var R7_1:bv64 := R7_in:bv64, var R8_1:bv64 := R8_in:bv64,
  >       var R9_1:bv64 := R9_in:bv64, var VF_1:bv1 := VF_in:bv1,
  >       var Z25_1:bv128 := Z25_in:bv128, var Z26_1:bv128 := Z26_in:bv128,
  >       var Z27_1:bv128 := Z27_in:bv128, var Z28_1:bv128 := Z28_in:bv128,
  >       var Z29_1:bv128 := Z29_in:bv128, var Z30_1:bv128 := Z30_in:bv128,
  >       var Z31_1:bv128 := Z31_in:bv128, var ZF_1:bv1 := ZF_in:bv1,
  >       var __BranchTaken_1:bv1 := __BranchTaken_in:bv1);
  >      goto (%md5_process_bytes_entry);
  >    ];
  559,568c644,653
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_in:bv64,
  <       0xffffffffffffffb0:bv64) R29_in:bv64 64 { .comment = "op: 0xa9bb7bfd" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_in:bv64,
  <       0xffffffffffffffb8:bv64) R30_in:bv64 64 { .comment = "op: 0xa9bb7bfd" };
  <      var R31_2:bv64 := bvadd(R31_in:bv64, 0xffffffffffffffb0:bv64) { .comment = "op: 0xa9bb7bfd" };
  <      var R31_2:bv64 := bvadd(R31_in:bv64, 0xffffffffffffffb0:bv64) { .comment = "op: 0x910003fd" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffb0:bv64), 0x10:bv64) R19_in:bv64 64 { .comment = "op: 0xa90153f3" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffb0:bv64), 0x18:bv64) R20_in:bv64 64 { .comment = "op: 0xa90153f3" };
  ---
  >      var var1_4265676_bv64_1:bv64 := R31_1:bv64 { .comment = "op: 0xa9bb7bfd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_1:bv64,
  >       0xffffffffffffffb0:bv64) R29_1:bv64 64 { .comment = "op: 0xa9bb7bfd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_1:bv64,
  >        0xffffffffffffffb0:bv64), 0x8:bv64) R30_1:bv64 64 { .comment = "op: 0xa9bb7bfd" };
  >      var R31_2:bv64 := bvadd(var1_4265676_bv64_1:bv64, 0xffffffffffffffb0:bv64) { .comment = "op: 0xa9bb7bfd" };
  >      var R29_2:bv64 := bvadd(R31_2:bv64, 0x0:bv64) { .comment = "op: 0x910003fd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x10:bv64) R19_1:bv64 64 { .comment = "op: 0xa90153f3" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x10:bv64), 0x8:bv64) R20_1:bv64 64 { .comment = "op: 0xa90153f3" };
  570,573c655,660
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffb0:bv64), 0x20:bv64) R21_in:bv64 64 { .comment = "op: 0xa9025bf5" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffb0:bv64), 0x28:bv64) R22_in:bv64 64 { .comment = "op: 0xa9025bf5" };
  ---
  >      var var2_4265688_bv64_1:bv64 := R0_1:bv64 { .comment = "op: 0xaa0003f3" };
  >      var R19_2:bv64 := bvor(var1_4265688_bv64_1:bv64,
  >       bvshl(var2_4265688_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa0003f3" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x20:bv64) R21_1:bv64 64 { .comment = "op: 0xa9025bf5" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x20:bv64), 0x8:bv64) R22_1:bv64 64 { .comment = "op: 0xa9025bf5" };
  574a662,664
  >      var var2_4265696_bv64_1:bv64 := R2_1:bv64 { .comment = "op: 0xaa0203f5" };
  >      var R21_2:bv64 := bvor(var1_4265696_bv64_1:bv64,
  >       bvshl(var2_4265696_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa0203f5" };
  576c666,670
  <      var var2_4265704_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R2_in:bv64,
  ---
  >      var var2_4265700_bv64_1:bv64 := R1_1:bv64 { .comment = "op: 0xaa0103f6" };
  >      var R22_2:bv64 := bvor(var1_4265700_bv64_1:bv64,
  >       bvshl(var2_4265700_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa0103f6" };
  >      var var1_4265704_bv64_1:bv64 := R2_1:bv64 { .comment = "op: 0xb9401840" };
  >      var var2_4265704_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4265704_bv64_1:bv64,
  582c676
  <      var R0_4:bv64 := zero_extend(32, var2_4265704_bv32_1:bv32);
  ---
  >      var R0_4:bv64 := R0_2:bv64;
  584,588c678,681
  <      var __BranchTaken_2:bv1 := 0x1:bv1;
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffb0:bv64), 0x30:bv64) R23_in:bv64 64 { .comment = "op: 0xa90363f7" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffb0:bv64), 0x38:bv64) R24_in:bv64 64 { .comment = "op: 0xa90363f7" };
  ---
  >      var __BranchTaken_2:bv1 := booltobv1(true);
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x30:bv64) R23_1:bv64 64 { .comment = "op: 0xa90363f7" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_2:bv64,
  >        0x30:bv64), 0x8:bv64) R24_1:bv64 64 { .comment = "op: 0xa90363f7" };
  591c684,686
  <      var R23_2:bv64 := zero_extend(32, var2_4265948_bv32_1:bv32) { .comment = "op: 0x2a0003f7" };
  ---
  >      var R23_2:bv64 := zero_extend(32,
  >      bvor(var1_4265948_bv32_1:bv32,
  >       bvshl(var2_4265948_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0x2a0003f7" };
  593,597c688,694
  <      var var1_4265956_bv64_1:bv64 := 0x80:bv64 { .comment = "op: 0xcb170318" };
  <      var R23_2:bv64 := zero_extend(32, var2_4265948_bv32_1:bv32) { .comment = "op: 0xcb170318" };
  <      var R24_3:bv64 := bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)),
  <       0x81:bv64) { .comment = "op: 0xcb170318" };
  <      var R20_2:bv64 := bvadd(R2_in:bv64, 0x1c:bv64) { .comment = "op: 0x91007054" };
  ---
  >      var var1_4265956_bv64_1:bv64 := R24_2:bv64 { .comment = "op: 0xcb170318" };
  >      var var2_4265956_bv64_1:bv64 := R23_2:bv64 { .comment = "op: 0xcb170318" };
  >      var R24_3:bv64 := bvadd(bvadd(var1_4265956_bv64_1:bv64,
  >        bvnot(bvshl(var2_4265956_bv64_1:bv64, zero_extend(52, 0x0:bv12)))),
  >       0x1:bv64) { .comment = "op: 0xcb170318" };
  >      var var2_4265960_bv64_1:bv64 := R2_1:bv64 { .comment = "op: 0x91007054" };
  >      var R20_2:bv64 := bvadd(var2_4265960_bv64_1:bv64, 0x1c:bv64) { .comment = "op: 0x91007054" };
  599,603c696,700
  <         bvsub(bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64),
  <          R1_in:bv64)),
  <         bvsub(sign_extend(64,
  <          bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64)),
  <          sign_extend(64, R1_in:bv64))))) { .comment = "op: 0xeb01031f" };
  ---
  >         bvadd(bvadd(R24_3:bv64, bvnot(bvshl(R1_1:bv64, zero_extend(52, 0x0:bv12)))),
  >          0x1:bv64)),
  >         bvadd(bvadd(sign_extend(64, R24_3:bv64),
  >           sign_extend(64, bvnot(bvshl(R1_1:bv64, zero_extend(52, 0x0:bv12))))),
  >          0x1:bv128)))) { .comment = "op: 0xeb01031f" };
  605,618c702,716
  <         bvsub(bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64),
  <          R1_in:bv64)),
  <         bvadd(zero_extend(64,
  <          bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64)),
  <          zero_extend(64, bvnot(R1_in:bv64)), 0x1:bv128)))) { .comment = "op: 0xeb01031f" };
  <      var ZF_2:bv1 := booltobv1(eq(bvsub(bvadd(bvnot(zero_extend(32,
  <           var2_4265948_bv32_1:bv32)), 0x81:bv64), R1_in:bv64), 0x0:bv64)) { .comment = "op: 0xeb01031f" };
  <      var NF_2:bv1 := extract(64,63, bvsub(bvadd(bvnot(zero_extend(32,
  <         var2_4265948_bv32_1:bv32)), 0x81:bv64), R1_in:bv64)) { .comment = "op: 0xeb01031f" };
  <      var R20_2:bv64 := bvadd(R2_in:bv64, 0x1c:bv64) { .comment = "op: 0x8b170280" };
  <      var var2_4265968_bv64_1:bv64 := zero_extend(32, var2_4265948_bv32_1:bv32) { .comment = "op: 0x8b170280" };
  <      var R0_5:bv64 := bvadd(bvadd(R2_in:bv64, 0x1c:bv64), var2_4265968_bv64_1:bv64) { .comment = "op: 0x8b170280" };
  <      var R24_3:bv64 := bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)),
  <       0x81:bv64) { .comment = "op: 0x9a819318" };
  ---
  >         bvadd(bvadd(R24_3:bv64, bvnot(bvshl(R1_1:bv64, zero_extend(52, 0x0:bv12)))),
  >          0x1:bv64)),
  >         bvadd(bvadd(zero_extend(64, R24_3:bv64),
  >           zero_extend(64, bvnot(bvshl(R1_1:bv64, zero_extend(52, 0x0:bv12))))),
  >          0x1:bv128)))) { .comment = "op: 0xeb01031f" };
  >      var ZF_2:bv1 := booltobv1(eq(bvadd(bvadd(R24_3:bv64,
  >          bvnot(bvshl(R1_1:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64), 0x0:bv64)) { .comment = "op: 0xeb01031f" };
  >      var NF_2:bv1 := extract(64,63, bvadd(bvadd(R24_3:bv64,
  >        bvnot(bvshl(R1_1:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64)) { .comment = "op: 0xeb01031f" };
  >      var var1_4265968_bv64_1:bv64 := R20_2:bv64 { .comment = "op: 0x8b170280" };
  >      var var2_4265968_bv64_1:bv64 := R23_2:bv64 { .comment = "op: 0x8b170280" };
  >      var R0_5:bv64 := bvadd(var1_4265968_bv64_1:bv64,
  >       bvshl(var2_4265968_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b170280" };
  >      var var1_4265972_bv64_1:bv64 := R24_3:bv64 { .comment = "op: 0x9a819318" };
  >      var var2_4265972_bv64_1:bv64 := R1_1:bv64 { .comment = "op: 0x9a819318" };
  626,636c724,726
  <      (var CF_4:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvsub(bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64),
  <           R1_in:bv64)),
  <          bvadd(zero_extend(64,
  <           bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64)),
  <           zero_extend(64, bvnot(R1_in:bv64)), 0x1:bv128)))),
  <       var ZF_4:bv1 := booltobv1(eq(bvsub(bvadd(bvnot(zero_extend(32,
  <            var2_4265948_bv32_1:bv32)), 0x81:bv64), R1_in:bv64), 0x0:bv64)));
  <      guard booland(boolnot(eq(CF_4:bv1, 0x1:bv1)), boolnot(eq(ZF_4:bv1, 0x0:bv1)));
  <      var R24_5:bv64 := bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)),
  <       0x81:bv64);
  ---
  >      (var CF_4:bv1 := CF_2:bv1, var ZF_4:bv1 := ZF_2:bv1);
  >      guard boolnot(booland(eq(CF_4:bv1, 0x1:bv1), eq(ZF_4:bv1, 0x0:bv1)));
  >      var R24_5:bv64 := var1_4265972_bv64_1:bv64;
  640,655c730,732
  <      (var CF_2:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvsub(bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64),
  <           R1_in:bv64)),
  <          bvadd(zero_extend(64,
  <           bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64)),
  <           zero_extend(64, bvnot(R1_in:bv64)), 0x1:bv128)))),
  <       var ZF_2:bv1 := booltobv1(eq(bvsub(bvadd(bvnot(zero_extend(32,
  <            var2_4265948_bv32_1:bv32)), 0x81:bv64), R1_in:bv64), 0x0:bv64)));
  <      guard booland(eq(bvnot(booltobv1(eq(zero_extend(64,
  <           bvsub(bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64),
  <            R1_in:bv64)),
  <           bvadd(zero_extend(64,
  <            bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)), 0x81:bv64)),
  <            zero_extend(64, bvnot(R1_in:bv64)), 0x1:bv128)))), 0x1:bv1),
  <       eq(booltobv1(eq(bvsub(bvadd(bvnot(zero_extend(32, var2_4265948_bv32_1:bv32)),
  <            0x81:bv64), R1_in:bv64), 0x0:bv64)), 0x0:bv1));
  ---
  >      (var CF_3:bv1 := CF_2:bv1, var ZF_3:bv1 := ZF_2:bv1);
  >      guard boolnot(boolnot(booland(eq(CF_3:bv1, 0x1:bv1), eq(ZF_3:bv1, 0x0:bv1))));
  >      var R24_4:bv64 := var2_4265972_bv64_1:bv64;
  666a744,746
  >      var var2_4265976_bv64_1:bv64 := R19_2:bv64 { .comment = "op: 0xaa1303e1" };
  >      var R1_2:bv64 := bvor(var1_4265976_bv64_1:bv64,
  >       bvshl(var2_4265976_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1303e1" };
  668,669c748,751
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffb0:bv64), 0x40:bv64) R25_in:bv64 64 { .comment = "op: 0xf90023f9" };
  ---
  >      var var2_4265980_bv64_1:bv64 := R24_6:bv64 { .comment = "op: 0xaa1803e2" };
  >      var R2_2:bv64 := bvor(var1_4265980_bv64_1:bv64,
  >       bvshl(var2_4265980_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1803e2" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_2:bv64, 0x40:bv64) R25_1:bv64 64 { .comment = "op: 0xf90023f9" };
  671c753
  <      var __BranchTaken_3:bv1 := 0x1:bv1 { .comment = "op: 0x97ffc237" };
  ---
  >      var __BranchTaken_3:bv1 := booltobv1(true) { .comment = "op: 0x97ffc237" };
  675c757
  <      var R30_begin_FUN_4020e0_4202720_20:bv64 := 0x411808:bv64;
  ---
  >      var R30_begin_FUN_4020e0_4202720_20:bv64 := R30_2:bv64;
  677,680c759,764
  <      var var1_4202724_bv64_21:bv64 := 0x430000:bv64 { .comment = "op: 0xf9400211" };
  <      var var2_4202724_bv64_22:bv64 := load le $mem:(bv64->bv8) 0x430000:bv64 64 { .comment = "op: 0xf9400211" };
  <      var var2_4202728_bv64_24:bv64 := 0x430000:bv64 { .comment = "op: 0x91000210" };
  <      var R16_3:bv64 := 0x430000:bv64 { .comment = "op: 0x91000210" };
  ---
  >      var var1_4202724_bv64_21:bv64 := R16_2:bv64 { .comment = "op: 0xf9400211" };
  >      var var2_4202724_bv64_22:bv64 := load le $mem:(bv64->bv8) bvadd(var1_4202724_bv64_21:bv64,
  >       0x0:bv64) 64 { .comment = "op: 0xf9400211" };
  >      var R17_2:bv64 := var2_4202724_bv64_22:bv64 { .comment = "op: 0xf9400211" };
  >      var var2_4202728_bv64_24:bv64 := R16_2:bv64 { .comment = "op: 0x91000210" };
  >      var R16_3:bv64 := bvadd(var2_4202728_bv64_24:bv64, 0x0:bv64) { .comment = "op: 0x91000210" };
  682,685c766,769
  <      var __BranchTaken_4:bv1 := 0x1:bv1 { .comment = "op: 0xd61f0220" };
  <      (var R30_begin_FUN_4020e0_4202720_21:bv64 := 0x411808:bv64,
  <       var R30_3:bv64 := 0x411808:bv64) { .comment = "R30 = R30_in" };
  <      assert true { .comment = "R30 = R30_in" };
  ---
  >      var __BranchTaken_4:bv1 := booltobv1(true) { .comment = "op: 0xd61f0220" };
  >      (var R30_begin_FUN_4020e0_4202720_21:bv64 := R30_begin_FUN_4020e0_4202720_20:bv64,
  >       var R30_3:bv64 := R30_2:bv64) { .comment = "R30 = R30_in" };
  >      assert eq(R30_3:bv64, R30_begin_FUN_4020e0_4202720_21:bv64) { .comment = "R30 = R30_in" };
  701,716c785,797
  <         var __BranchTaken_5:bv1=__BranchTaken_out) := call @memcpy(BTypeNext_in=0x1:bv2,
  <         CF_in=CF_5:bv1, NF_in=NF_2:bv1, R0_in=R0_5:bv64, R10_in=R10_in:bv64,
  <         R11_in=R11_in:bv64, R12_in=R12_in:bv64, R13_in=R13_in:bv64,
  <         R14_in=R14_in:bv64, R15_in=R15_in:bv64, R16_in=0x430000:bv64,
  <         R17_in=var2_4202724_bv64_22:bv64, R18_in=R18_in:bv64, R19_in=R0_in:bv64,
  <         R1_in=R0_in:bv64, R20_in=bvadd(R2_in:bv64, 0x1c:bv64), R21_in=R2_in:bv64,
  <         R22_in=R1_in:bv64, R23_in=zero_extend(32, var2_4265948_bv32_1:bv32),
  <         R24_in=R24_6:bv64, R25_in=R25_in:bv64, R26_in=R26_in:bv64,
  <         R27_in=R27_in:bv64, R28_in=R28_in:bv64,
  <         R29_in=bvadd(R31_in:bv64, 0xffffffffffffffb0:bv64), R2_in=R24_6:bv64,
  <         R30_in=0x411808:bv64, R31_in=bvadd(R31_in:bv64, 0xffffffffffffffb0:bv64),
  <         R3_in=R3_in:bv64, R4_in=R4_in:bv64, R5_in=R5_in:bv64, R6_in=R6_in:bv64,
  <         R7_in=R7_in:bv64, R8_in=R8_in:bv64, R9_in=R9_in:bv64, VF_in=VF_2:bv1,
  <         Z25_in=Z25_in:bv128, Z26_in=Z26_in:bv128, Z27_in=Z27_in:bv128,
  <         Z28_in=Z28_in:bv128, Z29_in=Z29_in:bv128, Z30_in=Z30_in:bv128,
  <         Z31_in=Z31_in:bv128, ZF_in=ZF_5:bv1, __BranchTaken_in=0x1:bv1);
  ---
  >         var __BranchTaken_5:bv1=__BranchTaken_out) := call @memcpy(BTypeNext_in=BTypeNext_2:bv2,
  >         CF_in=CF_5:bv1, NF_in=NF_2:bv1, R0_in=R0_5:bv64, R10_in=R10_1:bv64,
  >         R11_in=R11_1:bv64, R12_in=R12_1:bv64, R13_in=R13_1:bv64, R14_in=R14_1:bv64,
  >         R15_in=R15_1:bv64, R16_in=R16_3:bv64, R17_in=R17_2:bv64, R18_in=R18_1:bv64,
  >         R19_in=R19_2:bv64, R1_in=R1_2:bv64, R20_in=R20_2:bv64, R21_in=R21_2:bv64,
  >         R22_in=R22_2:bv64, R23_in=R23_2:bv64, R24_in=R24_6:bv64, R25_in=R25_1:bv64,
  >         R26_in=R26_1:bv64, R27_in=R27_1:bv64, R28_in=R28_1:bv64, R29_in=R29_2:bv64,
  >         R2_in=R2_2:bv64, R30_in=R30_3:bv64, R31_in=R31_2:bv64, R3_in=R3_1:bv64,
  >         R4_in=R4_1:bv64, R5_in=R5_1:bv64, R6_in=R6_1:bv64, R7_in=R7_1:bv64,
  >         R8_in=R8_1:bv64, R9_in=R9_1:bv64, VF_in=VF_2:bv1, Z25_in=Z25_1:bv128,
  >         Z26_in=Z26_1:bv128, Z27_in=Z27_1:bv128, Z28_in=Z28_1:bv128,
  >         Z29_in=Z29_1:bv128, Z30_in=Z30_1:bv128, Z31_in=Z31_1:bv128, ZF_in=ZF_5:bv1,
  >         __BranchTaken_in=__BranchTaken_4:bv1);
  723c804,805
  <      var var2_4265992_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R21_3:bv64,
  ---
  >      var var1_4265992_bv64_1:bv64 := R21_3:bv64 { .comment = "op: 0xb9401ab9" };
  >      var var2_4265992_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4265992_bv64_1:bv64,
  729,731c811,813
  <      bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)) { .comment = "op: 0xb180339" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R21_3:bv64, 0x18:bv64) extract(32,0, zero_extend(32,
  <      bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))) 32 { .comment = "op: 0xb9001ab9" };
  ---
  >      bvadd(var1_4265996_bv32_1:bv32,
  >       bvshl(var2_4265996_bv32_1:bv32, zero_extend(20, 0x0:bv12)))) { .comment = "op: 0xb180339" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R21_3:bv64, 0x18:bv64) extract(32,0, R25_4:bv64) 32 { .comment = "op: 0xb9001ab9" };
  733,739c815,817
  <         bvadd(extract(32,0, zero_extend(32,
  <          bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <          0xffffffc0:bv32)),
  <         bvadd(sign_extend(32,
  <          extract(32,0, zero_extend(32,
  <          bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)))),
  <          0xffffffffffffffc0:bv64)))) { .comment = "op: 0x7101033f" };
  ---
  >         bvadd(bvadd(extract(32,0, R25_4:bv64), 0xffffffbf:bv32), 0x1:bv32)),
  >         bvadd(bvadd(sign_extend(32, extract(32,0, R25_4:bv64)),
  >           0xffffffffffffffbf:bv64), 0x1:bv64)))) { .comment = "op: 0x7101033f" };
  741,752c819,825
  <         bvadd(extract(32,0, zero_extend(32,
  <          bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <          0xffffffc0:bv32)),
  <         bvadd(zero_extend(32,
  <          extract(32,0, zero_extend(32,
  <          bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)))),
  <          0xffffffc0:bv64)))) { .comment = "op: 0x7101033f" };
  <      var ZF_7:bv1 := booltobv1(eq(bvadd(extract(32,0, zero_extend(32,
  <         bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <         0xffffffc0:bv32), 0x0:bv32)) { .comment = "op: 0x7101033f" };
  <      var NF_4:bv1 := extract(32,31, bvadd(extract(32,0, zero_extend(32,
  <       bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))), 0xffffffc0:bv32)) { .comment = "op: 0x7101033f" };
  ---
  >         bvadd(bvadd(extract(32,0, R25_4:bv64), 0xffffffbf:bv32), 0x1:bv32)),
  >         bvadd(bvadd(zero_extend(32, extract(32,0, R25_4:bv64)), 0xffffffbf:bv64),
  >          0x1:bv64)))) { .comment = "op: 0x7101033f" };
  >      var ZF_7:bv1 := booltobv1(eq(bvadd(bvadd(extract(32,0, R25_4:bv64),
  >          0xffffffbf:bv32), 0x1:bv32), 0x0:bv32)) { .comment = "op: 0x7101033f" };
  >      var NF_4:bv1 := extract(32,31, bvadd(bvadd(extract(32,0, R25_4:bv64),
  >        0xffffffbf:bv32), 0x1:bv32)) { .comment = "op: 0x7101033f" };
  756,766c829
  <      (var CF_9:bv1 := bvnot(booltobv1(eq(zero_extend(32,
  <          bvadd(extract(32,0, zero_extend(32,
  <           bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <           0xffffffc0:bv32)),
  <          bvadd(zero_extend(32,
  <           extract(32,0, zero_extend(32,
  <           bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)))),
  <           0xffffffc0:bv64)))),
  <       var ZF_9:bv1 := booltobv1(eq(bvadd(extract(32,0, zero_extend(32,
  <          bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <          0xffffffc0:bv32), 0x0:bv32)));
  ---
  >      (var CF_9:bv1 := CF_7:bv1, var ZF_9:bv1 := ZF_7:bv1);
  768c831
  <      var __BranchTaken_6:bv1 := 0x1:bv1;
  ---
  >      var __BranchTaken_6:bv1 := booltobv1(true);
  770,773c833,837
  <      var R25_4:bv64 := zero_extend(32,
  <      bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)) { .comment = "op: 0x927a6721" };
  <      var R1_4:bv64 := bvand(zero_extend(32,
  <       bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)), 0xffffffc0:bv64) { .comment = "op: 0x927a6721" };
  ---
  >      var var2_4266116_bv64_1:bv64 := R21_3:bv64 { .comment = "op: 0xaa1503e2" };
  >      var R2_4:bv64 := bvor(var1_4266116_bv64_1:bv64,
  >       bvshl(var2_4266116_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1503e2" };
  >      var var1_4266120_bv64_1:bv64 := R25_4:bv64 { .comment = "op: 0x927a6721" };
  >      var R1_4:bv64 := bvand(var1_4266120_bv64_1:bv64, 0xffffffc0:bv64) { .comment = "op: 0x927a6721" };
  774a839,841
  >      var var2_4266124_bv64_1:bv64 := R20_3:bv64 { .comment = "op: 0xaa1403e0" };
  >      var R0_7:bv64 := bvor(var1_4266124_bv64_1:bv64,
  >       bvshl(var2_4266124_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1403e0" };
  776c843
  <      var __BranchTaken_7:bv1 := 0x1:bv1 { .comment = "op: 0x97fffcb4" };
  ---
  >      var __BranchTaken_7:bv1 := booltobv1(true) { .comment = "op: 0x97fffcb4" };
  790c857
  <         CF_in=CF_9:bv1, NF_in=NF_4:bv1, R0_in=R20_3:bv64, R10_in=R10_2:bv64,
  ---
  >         CF_in=CF_9:bv1, NF_in=NF_4:bv1, R0_in=R0_7:bv64, R10_in=R10_2:bv64,
  794,796c861
  <         R22_in=R22_3:bv64, R23_in=R23_3:bv64, R24_in=R24_7:bv64,
  <         R25_in=zero_extend(32,
  <         bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)),
  ---
  >         R22_in=R22_3:bv64, R23_in=R23_3:bv64, R24_in=R24_7:bv64, R25_in=R25_4:bv64,
  798c863
  <         R2_in=R21_3:bv64, R30_in=0x411894:bv64, R31_in=R31_3:bv64, R3_in=R3_2:bv64,
  ---
  >         R2_in=R2_4:bv64, R30_in=R30_5:bv64, R31_in=R31_3:bv64, R3_in=R3_2:bv64,
  801c866
  <         __BranchTaken_in=0x1:bv1);
  ---
  >         __BranchTaken_in=__BranchTaken_7:bv1);
  810c875,878
  <      var R0_9:bv64 := bvadd(R23_4:bv64, R24_8:bv64) { .comment = "op: 0x8b1802e0" };
  ---
  >      var var1_4266132_bv64_1:bv64 := R23_4:bv64 { .comment = "op: 0x8b1802e0" };
  >      var var2_4266132_bv64_1:bv64 := R24_8:bv64 { .comment = "op: 0x8b1802e0" };
  >      var R0_9:bv64 := bvadd(var1_4266132_bv64_1:bv64,
  >       bvshl(var2_4266132_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b1802e0" };
  813,819c881,887
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R21_4:bv64, 0x18:bv64) extract(32,0, zero_extend(32,
  <      bvand(var1_4266136_bv32_1:bv32, 0x3f:bv32))) 32 { .comment = "op: 0xb9001aa2" };
  <      var R0_9:bv64 := bvadd(R23_4:bv64, R24_8:bv64) { .comment = "op: 0x927ae401" };
  <      var R1_6:bv64 := bvand(bvadd(R23_4:bv64, R24_8:bv64), 0xffffffffffffffc0:bv64) { .comment = "op: 0x927ae401" };
  <      var R1_6:bv64 := bvand(bvadd(R23_4:bv64, R24_8:bv64), 0xffffffffffffffc0:bv64) { .comment = "op: 0x8b010281" };
  <      var R1_7:bv64 := bvadd(R20_4:bv64,
  <       bvand(bvadd(R23_4:bv64, R24_8:bv64), 0xffffffffffffffc0:bv64)) { .comment = "op: 0x8b010281" };
  ---
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R21_4:bv64, 0x18:bv64) extract(32,0, R2_6:bv64) 32 { .comment = "op: 0xb9001aa2" };
  >      var var1_4266144_bv64_1:bv64 := R0_9:bv64 { .comment = "op: 0x927ae401" };
  >      var R1_6:bv64 := bvand(var1_4266144_bv64_1:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0x927ae401" };
  >      var var1_4266148_bv64_1:bv64 := R20_4:bv64 { .comment = "op: 0x8b010281" };
  >      var var2_4266148_bv64_1:bv64 := R1_6:bv64 { .comment = "op: 0x8b010281" };
  >      var R1_7:bv64 := bvadd(var1_4266148_bv64_1:bv64,
  >       bvshl(var2_4266148_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b010281" };
  821,823c889,893
  <      var R2_6:bv64 := zero_extend(32, bvand(var1_4266136_bv32_1:bv32, 0x3f:bv32)) { .comment = "op: 0x92401442" };
  <      var R2_7:bv64 := bvand(zero_extend(32,
  <       bvand(var1_4266136_bv32_1:bv32, 0x3f:bv32)), 0x3f:bv64) { .comment = "op: 0x92401442" };
  ---
  >      var var2_4266152_bv64_1:bv64 := R20_4:bv64 { .comment = "op: 0xaa1403e0" };
  >      var R0_10:bv64 := bvor(var1_4266152_bv64_1:bv64,
  >       bvshl(var2_4266152_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1403e0" };
  >      var var1_4266156_bv64_1:bv64 := R2_6:bv64 { .comment = "op: 0x92401442" };
  >      var R2_7:bv64 := bvand(var1_4266156_bv64_1:bv64, 0x3f:bv64) { .comment = "op: 0x92401442" };
  825c895
  <      var __BranchTaken_9:bv1 := 0x1:bv1 { .comment = "op: 0x97ffc20c" };
  ---
  >      var __BranchTaken_9:bv1 := booltobv1(true) { .comment = "op: 0x97ffc20c" };
  829c899
  <      var R30_begin_FUN_4020e0_4202720_22:bv64 := 0x4118b4:bv64;
  ---
  >      var R30_begin_FUN_4020e0_4202720_22:bv64 := R30_7:bv64;
  831,834c901,906
  <      var var1_4202724_bv64_22:bv64 := 0x430000:bv64 { .comment = "op: 0xf9400211" };
  <      var var2_4202724_bv64_23:bv64 := load le $mem:(bv64->bv8) 0x430000:bv64 64 { .comment = "op: 0xf9400211" };
  <      var var2_4202728_bv64_25:bv64 := 0x430000:bv64 { .comment = "op: 0x91000210" };
  <      var R16_7:bv64 := 0x430000:bv64 { .comment = "op: 0x91000210" };
  ---
  >      var var1_4202724_bv64_22:bv64 := R16_6:bv64 { .comment = "op: 0xf9400211" };
  >      var var2_4202724_bv64_23:bv64 := load le $mem:(bv64->bv8) bvadd(var1_4202724_bv64_22:bv64,
  >       0x0:bv64) 64 { .comment = "op: 0xf9400211" };
  >      var R17_5:bv64 := var2_4202724_bv64_23:bv64 { .comment = "op: 0xf9400211" };
  >      var var2_4202728_bv64_25:bv64 := R16_6:bv64 { .comment = "op: 0x91000210" };
  >      var R16_7:bv64 := bvadd(var2_4202728_bv64_25:bv64, 0x0:bv64) { .comment = "op: 0x91000210" };
  836,839c908,911
  <      var __BranchTaken_10:bv1 := 0x1:bv1 { .comment = "op: 0xd61f0220" };
  <      (var R30_begin_FUN_4020e0_4202720_23:bv64 := 0x4118b4:bv64,
  <       var R30_8:bv64 := 0x4118b4:bv64) { .comment = "R30 = R30_in" };
  <      assert true { .comment = "R30 = R30_in" };
  ---
  >      var __BranchTaken_10:bv1 := booltobv1(true) { .comment = "op: 0xd61f0220" };
  >      (var R30_begin_FUN_4020e0_4202720_23:bv64 := R30_begin_FUN_4020e0_4202720_22:bv64,
  >       var R30_8:bv64 := R30_7:bv64) { .comment = "R30 = R30_in" };
  >      assert eq(R30_8:bv64, R30_begin_FUN_4020e0_4202720_23:bv64) { .comment = "R30 = R30_in" };
  855,856c927,928
  <         var __BranchTaken_11:bv1=__BranchTaken_out) := call @memcpy(BTypeNext_in=0x1:bv2,
  <         CF_in=CF_10:bv1, NF_in=NF_5:bv1, R0_in=R20_4:bv64, R10_in=R10_3:bv64,
  ---
  >         var __BranchTaken_11:bv1=__BranchTaken_out) := call @memcpy(BTypeNext_in=BTypeNext_5:bv2,
  >         CF_in=CF_10:bv1, NF_in=NF_5:bv1, R0_in=R0_10:bv64, R10_in=R10_3:bv64,
  858,867c930,939
  <         R15_in=R15_3:bv64, R16_in=0x430000:bv64, R17_in=var2_4202724_bv64_23:bv64,
  <         R18_in=R18_3:bv64, R19_in=R19_4:bv64, R1_in=R1_7:bv64, R20_in=R20_4:bv64,
  <         R21_in=R21_4:bv64, R22_in=R22_4:bv64, R23_in=R23_4:bv64, R24_in=R24_8:bv64,
  <         R25_in=R25_5:bv64, R26_in=R26_3:bv64, R27_in=R27_3:bv64, R28_in=R28_3:bv64,
  <         R29_in=R29_4:bv64, R2_in=R2_7:bv64, R30_in=0x4118b4:bv64,
  <         R31_in=R31_4:bv64, R3_in=R3_3:bv64, R4_in=R4_3:bv64, R5_in=R5_3:bv64,
  <         R6_in=R6_3:bv64, R7_in=R7_3:bv64, R8_in=R8_3:bv64, R9_in=R9_3:bv64,
  <         VF_in=VF_5:bv1, Z25_in=Z25_2:bv128, Z26_in=Z26_2:bv128, Z27_in=Z27_2:bv128,
  <         Z28_in=Z28_2:bv128, Z29_in=Z29_2:bv128, Z30_in=Z30_2:bv128,
  <         Z31_in=Z31_2:bv128, ZF_in=ZF_10:bv1, __BranchTaken_in=0x1:bv1);
  ---
  >         R15_in=R15_3:bv64, R16_in=R16_7:bv64, R17_in=R17_5:bv64, R18_in=R18_3:bv64,
  >         R19_in=R19_4:bv64, R1_in=R1_7:bv64, R20_in=R20_4:bv64, R21_in=R21_4:bv64,
  >         R22_in=R22_4:bv64, R23_in=R23_4:bv64, R24_in=R24_8:bv64, R25_in=R25_5:bv64,
  >         R26_in=R26_3:bv64, R27_in=R27_3:bv64, R28_in=R28_3:bv64, R29_in=R29_4:bv64,
  >         R2_in=R2_7:bv64, R30_in=R30_8:bv64, R31_in=R31_4:bv64, R3_in=R3_3:bv64,
  >         R4_in=R4_3:bv64, R5_in=R5_3:bv64, R6_in=R6_3:bv64, R7_in=R7_3:bv64,
  >         R8_in=R8_3:bv64, R9_in=R9_3:bv64, VF_in=VF_5:bv1, Z25_in=Z25_2:bv128,
  >         Z26_in=Z26_2:bv128, Z27_in=Z27_2:bv128, Z28_in=Z28_2:bv128,
  >         Z29_in=Z29_2:bv128, Z30_in=Z30_2:bv128, Z31_in=Z31_2:bv128,
  >         ZF_in=ZF_10:bv1, __BranchTaken_in=__BranchTaken_10:bv1);
  876c948
  <      var __BranchTaken_12:bv1 := 0x1:bv1 { .comment = "op: 0x17ffffda" };
  ---
  >      var __BranchTaken_12:bv1 := booltobv1(true) { .comment = "op: 0x17ffffda" };
  880,901c952,953
  <      (var CF_7:bv1 := bvnot(booltobv1(eq(zero_extend(32,
  <          bvadd(extract(32,0, zero_extend(32,
  <           bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <           0xffffffc0:bv32)),
  <          bvadd(zero_extend(32,
  <           extract(32,0, zero_extend(32,
  <           bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)))),
  <           0xffffffc0:bv64)))),
  <       var ZF_7:bv1 := booltobv1(eq(bvadd(extract(32,0, zero_extend(32,
  <          bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <          0xffffffc0:bv32), 0x0:bv32)));
  <      guard booland(boolnot(eq(bvnot(booltobv1(eq(zero_extend(32,
  <            bvadd(extract(32,0, zero_extend(32,
  <             bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <             0xffffffc0:bv32)),
  <            bvadd(zero_extend(32,
  <             extract(32,0, zero_extend(32,
  <             bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32)))),
  <             0xffffffc0:bv64)))), 0x1:bv1)),
  <       boolnot(eq(booltobv1(eq(bvadd(extract(32,0, zero_extend(32,
  <            bvadd(var1_4265996_bv32_1:bv32, var2_4265996_bv32_1:bv32))),
  <            0xffffffc0:bv32), 0x0:bv32)), 0x0:bv1)));
  ---
  >      (var CF_8:bv1 := CF_7:bv1, var ZF_8:bv1 := ZF_7:bv1);
  >      guard boolnot(booland(eq(CF_8:bv1, 0x1:bv1), eq(ZF_8:bv1, 0x0:bv1)));
  999,1000c1051,1060
  <      var R19_7:bv64 := bvadd(R19_6:bv64, R24_10:bv64) { .comment = "op: 0x8b180273" };
  <      var R22_7:bv64 := bvsub(R22_6:bv64, R24_10:bv64) { .comment = "op: 0xcb1802d6" };
  ---
  >      var R25_8:bv64 := var1_4266012_bv64_1:bv64 { .comment = "op: 0xf94023f9" };
  >      var var1_4266016_bv64_1:bv64 := R19_6:bv64 { .comment = "op: 0x8b180273" };
  >      var var2_4266016_bv64_1:bv64 := R24_10:bv64 { .comment = "op: 0x8b180273" };
  >      var R19_7:bv64 := bvadd(var1_4266016_bv64_1:bv64,
  >       bvshl(var2_4266016_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b180273" };
  >      var var1_4266020_bv64_1:bv64 := R22_6:bv64 { .comment = "op: 0xcb1802d6" };
  >      var var2_4266020_bv64_1:bv64 := R24_10:bv64 { .comment = "op: 0xcb1802d6" };
  >      var R22_7:bv64 := bvadd(bvadd(var1_4266020_bv64_1:bv64,
  >        bvnot(bvshl(var2_4266020_bv64_1:bv64, zero_extend(52, 0x0:bv12)))),
  >       0x1:bv64) { .comment = "op: 0xcb1802d6" };
  1003c1063,1076
  <      var var2_4266024_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_6:bv64,
  ---
  >      var var2_4266024_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_6:bv64,
  >        0x30:bv64), 0x8:bv64) 64 { .comment = "op: 0xa94363f7" };
  >      var R23_7:bv64 := var1_4266024_bv64_1:bv64 { .comment = "op: 0xa94363f7" };
  >      var R24_11:bv64 := var2_4266024_bv64_1:bv64 { .comment = "op: 0xa94363f7" };
  >      var __BranchTaken_14:bv1 := booltobv1(true) { .comment = "op: 0x17ffffb1" };
  >      goto (%md5_process_bytes_65);
  >    ];
  >    block %md5_process_bytes_91 [
  >      var R0_3:bv64 := R0_2:bv64;
  >      guard boolnot(boolnot(eq(extract(32,0, R0_3:bv64), 0x0:bv32)));
  >      goto (%md5_process_bytes_65);
  >    ];
  >    block %md5_process_bytes_65 { .address = 4265712;
  >        .originalLabel = "wXj2SrhxQK6zfZJMLwNmLA==" } (
  1008,1015c1081,1083
  <      (var CF_23:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvadd(R22_8:bv64, 0xffffffffffffffc1:bv64)),
  <          bvadd(zero_extend(64, R22_8:bv64), 0xffffffffffffffc1:bv128)))),
  <       var ZF_29:bv1 := booltobv1(eq(bvadd(R22_8:bv64, 0xffffffffffffffc1:bv64),
  <         0x0:bv64)));
  <      guard booland(boolnot(eq(CF_23:bv1, 0x1:bv1)),
  <       boolnot(eq(ZF_29:bv1, 0x0:bv1)));
  <      var __BranchTaken_25:bv1 := 0x1:bv1;
  ---
  >      (var CF_23:bv1 := CF_14:bv1, var ZF_29:bv1 := ZF_14:bv1);
  >      guard boolnot(booland(eq(CF_23:bv1, 0x1:bv1), eq(ZF_29:bv1, 0x0:bv1)));
  >      var __BranchTaken_25:bv1 := booltobv1(true);
  1019,1028c1087,1088
  <      (var CF_14:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvadd(R22_8:bv64, 0xffffffffffffffc1:bv64)),
  <          bvadd(zero_extend(64, R22_8:bv64), 0xffffffffffffffc1:bv128)))),
  <       var ZF_14:bv1 := booltobv1(eq(bvadd(R22_8:bv64, 0xffffffffffffffc1:bv64),
  <         0x0:bv64)));
  <      guard booland(eq(bvnot(booltobv1(eq(zero_extend(64,
  <           bvadd(R22_8:bv64, 0xffffffffffffffc1:bv64)),
  <           bvadd(zero_extend(64, R22_8:bv64), 0xffffffffffffffc1:bv128)))), 0x1:bv1),
  <       eq(booltobv1(eq(bvadd(R22_8:bv64, 0xffffffffffffffc1:bv64), 0x0:bv64)),
  <        0x0:bv1));
  ---
  >      (var CF_16:bv1 := CF_14:bv1, var ZF_16:bv1 := ZF_14:bv1);
  >      guard boolnot(boolnot(booland(eq(CF_16:bv1, 0x1:bv1), eq(ZF_16:bv1, 0x0:bv1))));
  1030a1091,1093
  >      var var2_4265724_bv64_1:bv64 := R19_8:bv64 { .comment = "op: 0xaa1303f9" };
  >      var R25_11:bv64 := bvor(var1_4265724_bv64_1:bv64,
  >       bvshl(var2_4265724_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1303f9" };
  1042c1105
  <      var ZF_27:bv1 := booltobv1(eq(bvand(R19_8:bv64, 0x3:bv64), 0x0:bv64));
  ---
  >      var ZF_27:bv1 := ZF_17:bv1;
  1044,1045c1107,1109
  <      var __BranchTaken_22:bv1 := 0x1:bv1;
  <      var R20_13:bv64 := bvand(R22_8:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0x927ae6d4" };
  ---
  >      var __BranchTaken_22:bv1 := booltobv1(true);
  >      var var1_4265892_bv64_1:bv64 := R22_8:bv64 { .comment = "op: 0x927ae6d4" };
  >      var R20_13:bv64 := bvand(var1_4265892_bv64_1:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0x927ae6d4" };
  1046a1111,1113
  >      var var2_4265896_bv64_1:bv64 := R19_8:bv64 { .comment = "op: 0xaa1303e0" };
  >      var R0_19:bv64 := bvor(var1_4265896_bv64_1:bv64,
  >       bvshl(var2_4265896_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1303e0" };
  1047a1115,1117
  >      var var2_4265900_bv64_1:bv64 := R21_7:bv64 { .comment = "op: 0xaa1503e2" };
  >      var R2_15:bv64 := bvor(var1_4265900_bv64_1:bv64,
  >       bvshl(var2_4265900_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1503e2" };
  1049,1050c1119,1121
  <      var R20_13:bv64 := bvand(R22_8:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0xaa1403e1" };
  <      var R1_16:bv64 := bvand(R22_8:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0xaa1403e1" };
  ---
  >      var var2_4265904_bv64_1:bv64 := R20_13:bv64 { .comment = "op: 0xaa1403e1" };
  >      var R1_16:bv64 := bvor(var1_4265904_bv64_1:bv64,
  >       bvshl(var2_4265904_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1403e1" };
  1052c1123
  <      var __BranchTaken_23:bv1 := 0x1:bv1 { .comment = "op: 0x97fffceb" };
  ---
  >      var __BranchTaken_23:bv1 := booltobv1(true) { .comment = "op: 0x97fffceb" };
  1067c1138
  <         CF_in=0x0:bv1, NF_in=NF_11:bv1, R0_in=R19_8:bv64, R10_in=R10_6:bv64,
  ---
  >         CF_in=CF_17:bv1, NF_in=NF_11:bv1, R0_in=R0_19:bv64, R10_in=R10_6:bv64,
  1070,1077c1141,1148
  <         R18_in=R18_6:bv64, R19_in=R19_8:bv64, R1_in=R1_16:bv64,
  <         R20_in=bvand(R22_8:bv64, 0xffffffffffffffc0:bv64), R21_in=R21_7:bv64,
  <         R22_in=R22_8:bv64, R23_in=R23_8:bv64, R24_in=R24_12:bv64,
  <         R25_in=R19_8:bv64, R26_in=R26_6:bv64, R27_in=R27_6:bv64, R28_in=R28_6:bv64,
  <         R29_in=R29_7:bv64, R2_in=R21_7:bv64, R30_in=0x4117b8:bv64,
  <         R31_in=R31_7:bv64, R3_in=R3_6:bv64, R4_in=R4_6:bv64, R5_in=R5_6:bv64,
  <         R6_in=R6_6:bv64, R7_in=R7_6:bv64, R8_in=R8_6:bv64, R9_in=R9_6:bv64,
  <         VF_in=0x0:bv1, ZF_in=ZF_27:bv1, __BranchTaken_in=0x1:bv1);
  ---
  >         R18_in=R18_6:bv64, R19_in=R19_8:bv64, R1_in=R1_16:bv64, R20_in=R20_13:bv64,
  >         R21_in=R21_7:bv64, R22_in=R22_8:bv64, R23_in=R23_8:bv64,
  >         R24_in=R24_12:bv64, R25_in=R25_11:bv64, R26_in=R26_6:bv64,
  >         R27_in=R27_6:bv64, R28_in=R28_6:bv64, R29_in=R29_7:bv64, R2_in=R2_15:bv64,
  >         R30_in=R30_16:bv64, R31_in=R31_7:bv64, R3_in=R3_6:bv64, R4_in=R4_6:bv64,
  >         R5_in=R5_6:bv64, R6_in=R6_6:bv64, R7_in=R7_6:bv64, R8_in=R8_6:bv64,
  >         R9_in=R9_6:bv64, VF_in=VF_11:bv1, ZF_in=ZF_27:bv1,
  >         __BranchTaken_in=__BranchTaken_23:bv1);
  1086c1157,1160
  <      var R19_15:bv64 := bvadd(R19_14:bv64, R20_14:bv64) { .comment = "op: 0x8b140273" };
  ---
  >      var var1_4265912_bv64_1:bv64 := R19_14:bv64 { .comment = "op: 0x8b140273" };
  >      var var2_4265912_bv64_1:bv64 := R20_14:bv64 { .comment = "op: 0x8b140273" };
  >      var R19_15:bv64 := bvadd(var1_4265912_bv64_1:bv64,
  >       bvshl(var2_4265912_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b140273" };
  1089c1163,1165
  <      var R22_16:bv64 := bvand(R22_15:bv64, 0x3f:bv64) { .comment = "op: 0x924016d6" };
  ---
  >      var R25_18:bv64 := var1_4265916_bv64_1:bv64 { .comment = "op: 0xf94023f9" };
  >      var var1_4265920_bv64_1:bv64 := R22_15:bv64 { .comment = "op: 0x924016d6" };
  >      var R22_16:bv64 := bvand(var1_4265920_bv64_1:bv64, 0x3f:bv64) { .comment = "op: 0x924016d6" };
  1093,1095c1169,1170
  <      var ZF_17:bv1 := booltobv1(eq(bvand(R19_8:bv64, 0x3:bv64), 0x0:bv64));
  <      guard boolnot(eq(booltobv1(eq(bvand(R19_8:bv64, 0x3:bv64), 0x0:bv64)),
  <        0x1:bv1));
  ---
  >      var ZF_18:bv1 := ZF_17:bv1;
  >      guard boolnot(eq(ZF_18:bv1, 0x1:bv1));
  1097,1099c1172,1174
  <         bvadd(R22_8:bv64, 0xffffffffffffffc0:bv64)),
  <         bvadd(sign_extend(64, R22_8:bv64),
  <          0xffffffffffffffffffffffffffffffc0:bv128)))) { .comment = "op: 0xf10102df" };
  ---
  >         bvadd(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64), 0x1:bv64)),
  >         bvadd(bvadd(sign_extend(64, R22_8:bv64),
  >           0xffffffffffffffffffffffffffffffbf:bv128), 0x1:bv128)))) { .comment = "op: 0xf10102df" };
  1101,1105c1176,1182
  <         bvadd(R22_8:bv64, 0xffffffffffffffc0:bv64)),
  <         bvadd(zero_extend(64, R22_8:bv64), 0xffffffffffffffc0:bv128)))) { .comment = "op: 0xf10102df" };
  <      var ZF_19:bv1 := booltobv1(eq(bvadd(R22_8:bv64, 0xffffffffffffffc0:bv64),
  <        0x0:bv64)) { .comment = "op: 0xf10102df" };
  <      var NF_12:bv1 := extract(64,63, bvadd(R22_8:bv64, 0xffffffffffffffc0:bv64)) { .comment = "op: 0xf10102df" };
  ---
  >         bvadd(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64), 0x1:bv64)),
  >         bvadd(bvadd(zero_extend(64, R22_8:bv64), 0xffffffffffffffbf:bv128),
  >          0x1:bv128)))) { .comment = "op: 0xf10102df" };
  >      var ZF_19:bv1 := booltobv1(eq(bvadd(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64),
  >         0x1:bv64), 0x0:bv64)) { .comment = "op: 0xf10102df" };
  >      var NF_12:bv1 := extract(64,63, bvadd(bvadd(R22_8:bv64,
  >        0xffffffffffffffbf:bv64), 0x1:bv64)) { .comment = "op: 0xf10102df" };
  1113,1114c1190
  <      var ZF_26:bv1 := booltobv1(eq(bvadd(R22_8:bv64, 0xffffffffffffffc0:bv64),
  <        0x0:bv64));
  ---
  >      var ZF_26:bv1 := ZF_19:bv1;
  1116,1117c1192,1194
  <      var __BranchTaken_21:bv1 := 0x1:bv1;
  <      var var2_4266032_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(R21_7:bv64,
  ---
  >      var __BranchTaken_21:bv1 := booltobv1(true);
  >      var var1_4266032_bv64_1:bv64 := R21_7:bv64 { .comment = "op: 0xb9401aa0" };
  >      var var2_4266032_bv32_1:bv32 := load le $mem:(bv64->bv8) bvadd(var1_4266032_bv64_1:bv64,
  1120,1127c1197,1208
  <      var R20_12:bv64 := bvadd(R21_7:bv64, 0x1c:bv64) { .comment = "op: 0x910072b4" };
  <      var var1_4266040_bv128_1:bv128 := load le $mem:(bv64->bv8) R19_8:bv64 128 { .comment = "op: 0xad407a7c" };
  <      var var2_4266040_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(R19_8:bv64,
  <       0x10:bv64) 128 { .comment = "op: 0xad407a7c" };
  <      var R20_12:bv64 := bvadd(R21_7:bv64, 0x1c:bv64) { .comment = "op: 0x8b000281" };
  <      var R0_18:bv64 := zero_extend(32, var2_4266032_bv32_1:bv32) { .comment = "op: 0x8b000281" };
  <      var R1_15:bv64 := bvadd(bvadd(R21_7:bv64, 0x1c:bv64),
  <       zero_extend(32, var2_4266032_bv32_1:bv32)) { .comment = "op: 0x8b000281" };
  ---
  >      var var2_4266036_bv64_1:bv64 := R21_7:bv64 { .comment = "op: 0x910072b4" };
  >      var R20_12:bv64 := bvadd(var2_4266036_bv64_1:bv64, 0x1c:bv64) { .comment = "op: 0x910072b4" };
  >      var var1_4266040_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(R19_8:bv64,
  >       0x0:bv64) 128 { .comment = "op: 0xad407a7c" };
  >      var var2_4266040_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(bvadd(R19_8:bv64,
  >        0x0:bv64), 0x10:bv64) 128 { .comment = "op: 0xad407a7c" };
  >      var Z28_9:bv128 := var1_4266040_bv128_1:bv128 { .comment = "op: 0xad407a7c" };
  >      var Z30_9:bv128 := var2_4266040_bv128_1:bv128 { .comment = "op: 0xad407a7c" };
  >      var var1_4266044_bv64_1:bv64 := R20_12:bv64 { .comment = "op: 0x8b000281" };
  >      var var2_4266044_bv64_1:bv64 := R0_18:bv64 { .comment = "op: 0x8b000281" };
  >      var R1_15:bv64 := bvadd(var1_4266044_bv64_1:bv64,
  >       bvshl(var2_4266044_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b000281" };
  1130,1132c1211,1215
  <      var var2_4266048_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(R19_8:bv64,
  <       0x30:bv64) 128 { .comment = "op: 0xad417e7d" };
  <      var var2_4266052_bv64_1:bv64 := zero_extend(32, var2_4266032_bv32_1:bv32) { .comment = "op: 0x91010016" };
  ---
  >      var var2_4266048_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(bvadd(R19_8:bv64,
  >        0x20:bv64), 0x10:bv64) 128 { .comment = "op: 0xad417e7d" };
  >      var Z29_9:bv128 := var1_4266048_bv128_1:bv128 { .comment = "op: 0xad417e7d" };
  >      var Z31_9:bv128 := var2_4266048_bv128_1:bv128 { .comment = "op: 0xad417e7d" };
  >      var var2_4266052_bv64_1:bv64 := R0_18:bv64 { .comment = "op: 0x91010016" };
  1134,1138c1217,1221
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(bvadd(R21_7:bv64,
  <        0x1c:bv64), zero_extend(32, var2_4266032_bv32_1:bv32)) var1_4266040_bv128_1:bv128 128 { .comment = "op: 0x3ca06a9c" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R1_15:bv64, 0x10:bv64) var2_4266040_bv128_1:bv128 128 { .comment = "op: 0xad00f43e" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R1_15:bv64, 0x20:bv64) var1_4266048_bv128_1:bv128 128 { .comment = "op: 0xad00f43e" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R1_15:bv64, 0x30:bv64) var2_4266048_bv128_1:bv128 128 { .comment = "op: 0x3d800c3f" };
  ---
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R20_12:bv64, R0_18:bv64) Z28_9:bv128 128 { .comment = "op: 0x3ca06a9c" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R1_15:bv64, 0x10:bv64) Z30_9:bv128 128 { .comment = "op: 0xad00f43e" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(bvadd(R1_15:bv64,
  >        0x10:bv64), 0x10:bv64) Z29_9:bv128 128 { .comment = "op: 0xad00f43e" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R1_15:bv64, 0x30:bv64) Z31_9:bv128 128 { .comment = "op: 0x3d800c3f" };
  1140a1224
  >      var R25_16:bv64 := var1_4266068_bv64_1:bv64 { .comment = "op: 0xf94023f9" };
  1148,1151c1232,1233
  <      var ZF_19:bv1 := booltobv1(eq(bvadd(R22_8:bv64, 0xffffffffffffffc0:bv64),
  <        0x0:bv64));
  <      guard boolnot(eq(booltobv1(eq(bvadd(R22_8:bv64, 0xffffffffffffffc0:bv64),
  <          0x0:bv64)), 0x1:bv1));
  ---
  >      var ZF_20:bv1 := ZF_19:bv1;
  >      guard boolnot(eq(ZF_20:bv1, 0x1:bv1));
  1153,1176c1235,1253
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_7:bv64, 0x38:bv64) R24_12:bv64 64 { .comment = "op: 0xa90363f7" };
  <      var R24_14:bv64 := bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64) { .comment = "op: 0xd10106d8" };
  <      var R20_9:bv64 := bvadd(R21_7:bv64, 0x1c:bv64) { .comment = "op: 0x910072b4" };
  <      var R24_14:bv64 := bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64) { .comment = "op: 0xd346ff18" };
  <      var R24_15:bv64 := bvand(bvor(bvlshr(bvadd(R22_8:bv64,
  <          0xffffffffffffffbf:bv64), 0x6:bv64),
  <        bvshl(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64), 0x3a:bv64)),
  <       0x3ffffffffffffff:bv64) { .comment = "op: 0xd346ff18" };
  <      var R24_15:bv64 := bvand(bvor(bvlshr(bvadd(R22_8:bv64,
  <          0xffffffffffffffbf:bv64), 0x6:bv64),
  <        bvshl(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64), 0x3a:bv64)),
  <       0x3ffffffffffffff:bv64) { .comment = "op: 0x91000717" };
  <      var R23_10:bv64 := bvadd(bvand(bvor(bvlshr(bvadd(R22_8:bv64,
  <           0xffffffffffffffbf:bv64), 0x6:bv64),
  <         bvshl(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64), 0x3a:bv64)),
  <        0x3ffffffffffffff:bv64), 0x1:bv64) { .comment = "op: 0x91000717" };
  <      var R23_10:bv64 := bvadd(bvand(bvor(bvlshr(bvadd(R22_8:bv64,
  <           0xffffffffffffffbf:bv64), 0x6:bv64),
  <         bvshl(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64), 0x3a:bv64)),
  <        0x3ffffffffffffff:bv64), 0x1:bv64) { .comment = "op: 0x8b171a77" };
  <      var R23_11:bv64 := bvadd(R19_8:bv64,
  <       bvshl(bvadd(bvand(bvor(bvlshr(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64),
  <            0x6:bv64), bvshl(bvadd(R22_8:bv64, 0xffffffffffffffbf:bv64), 0x3a:bv64)),
  <          0x3ffffffffffffff:bv64), 0x1:bv64), 0x6:bv64)) { .comment = "op: 0x8b171a77" };
  ---
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_7:bv64,
  >        0x30:bv64), 0x8:bv64) R24_12:bv64 64 { .comment = "op: 0xa90363f7" };
  >      var var2_4265748_bv64_1:bv64 := R22_8:bv64 { .comment = "op: 0xd10106d8" };
  >      var R24_14:bv64 := bvadd(bvadd(var2_4265748_bv64_1:bv64,
  >        0xffffffffffffffbe:bv64), 0x1:bv64) { .comment = "op: 0xd10106d8" };
  >      var var2_4265752_bv64_1:bv64 := R21_7:bv64 { .comment = "op: 0x910072b4" };
  >      var R20_9:bv64 := bvadd(var2_4265752_bv64_1:bv64, 0x1c:bv64) { .comment = "op: 0x910072b4" };
  >      var var1_4265756_bv64_1:bv64 := R24_14:bv64 { .comment = "op: 0xd346ff18" };
  >      var R24_15:bv64 := bvor(bvand(0x0:bv64, 0xfc00000000000000:bv64),
  >       bvand(bvor(bvand(0x0:bv64, 0x0:bv64),
  >         bvand(bvor(bvlshr(var1_4265756_bv64_1:bv64, zero_extend(52, 0x6:bv12)),
  >           bvshl(var1_4265756_bv64_1:bv64, zero_extend(48, 0x3a:bv16))),
  >          0xffffffffffffffff:bv64)), 0x3ffffffffffffff:bv64)) { .comment = "op: 0xd346ff18" };
  >      var var2_4265760_bv64_1:bv64 := R24_15:bv64 { .comment = "op: 0x91000717" };
  >      var R23_10:bv64 := bvadd(var2_4265760_bv64_1:bv64, 0x1:bv64) { .comment = "op: 0x91000717" };
  >      var var1_4265764_bv64_1:bv64 := R19_8:bv64 { .comment = "op: 0x8b171a77" };
  >      var var2_4265764_bv64_1:bv64 := R23_10:bv64 { .comment = "op: 0x8b171a77" };
  >      var R23_11:bv64 := bvadd(var1_4265764_bv64_1:bv64,
  >       bvshl(var2_4265764_bv64_1:bv64, zero_extend(52, 0x6:bv12))) { .comment = "op: 0x8b171a77" };
  1270,1272c1347,1352
  <      var var1_4265768_bv128_1:bv128 := load le $mem:(bv64->bv8) R19_10:bv64 128 { .comment = "op: 0xad40727d" };
  <      var var2_4265768_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(R19_10:bv64,
  <       0x10:bv64) 128 { .comment = "op: 0xad40727d" };
  ---
  >      var var1_4265768_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(R19_10:bv64,
  >       0x0:bv64) 128 { .comment = "op: 0xad40727d" };
  >      var var2_4265768_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(bvadd(R19_10:bv64,
  >        0x0:bv64), 0x10:bv64) 128 { .comment = "op: 0xad40727d" };
  >      var Z29_8:bv128 := var1_4265768_bv128_1:bv128 { .comment = "op: 0xad40727d" };
  >      var Z28_8:bv128 := var2_4265768_bv128_1:bv128 { .comment = "op: 0xad40727d" };
  1273a1354,1356
  >      var var2_4265772_bv64_1:bv64 := R21_9:bv64 { .comment = "op: 0xaa1503e2" };
  >      var R2_13:bv64 := bvor(var1_4265772_bv64_1:bv64,
  >       bvshl(var2_4265772_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1503e2" };
  1276,1277c1359,1362
  <      var var2_4265776_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(R19_10:bv64,
  <       0x30:bv64) 128 { .comment = "op: 0xad417a7f" };
  ---
  >      var var2_4265776_bv128_1:bv128 := load le $mem:(bv64->bv8) bvadd(bvadd(R19_10:bv64,
  >        0x20:bv64), 0x10:bv64) 128 { .comment = "op: 0xad417a7f" };
  >      var Z31_8:bv128 := var1_4265776_bv128_1:bv128 { .comment = "op: 0xad417a7f" };
  >      var Z30_8:bv128 := var2_4265776_bv128_1:bv128 { .comment = "op: 0xad417a7f" };
  1278a1364,1366
  >      var var2_4265780_bv64_1:bv64 := R20_10:bv64 { .comment = "op: 0xaa1403e0" };
  >      var R0_16:bv64 := bvor(var1_4265780_bv64_1:bv64,
  >       bvshl(var2_4265780_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0xaa1403e0" };
  1280,1284c1368,1375
  <      var R19_11:bv64 := bvadd(R19_10:bv64, 0x40:bv64) { .comment = "op: 0x91010273" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) R20_10:bv64 var1_4265768_bv128_1:bv128 128 { .comment = "op: 0xad00729d" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R20_10:bv64, 0x10:bv64) var2_4265768_bv128_1:bv128 128 { .comment = "op: 0xad00729d" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R20_10:bv64, 0x20:bv64) var1_4265776_bv128_1:bv128 128 { .comment = "op: 0xad017a9f" };
  <      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R20_10:bv64, 0x30:bv64) var2_4265776_bv128_1:bv128 128 { .comment = "op: 0xad017a9f" };
  ---
  >      var var2_4265788_bv64_1:bv64 := R19_10:bv64 { .comment = "op: 0x91010273" };
  >      var R19_11:bv64 := bvadd(var2_4265788_bv64_1:bv64, 0x40:bv64) { .comment = "op: 0x91010273" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R20_10:bv64, 0x0:bv64) Z29_8:bv128 128 { .comment = "op: 0xad00729d" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(bvadd(R20_10:bv64,
  >        0x0:bv64), 0x10:bv64) Z28_8:bv128 128 { .comment = "op: 0xad00729d" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(R20_10:bv64, 0x20:bv64) Z31_8:bv128 128 { .comment = "op: 0xad017a9f" };
  >      $mem:(bv64->bv8) := store le $mem:(bv64->bv8) bvadd(bvadd(R20_10:bv64,
  >        0x20:bv64), 0x10:bv64) Z30_8:bv128 128 { .comment = "op: 0xad017a9f" };
  1286c1377
  <      var __BranchTaken_18:bv1 := 0x1:bv1 { .comment = "op: 0x97fffd06" };
  ---
  >      var __BranchTaken_18:bv1 := booltobv1(true) { .comment = "op: 0x97fffd06" };
  1301c1392
  <         CF_in=CF_19:bv1, NF_in=NF_13:bv1, R0_in=R20_10:bv64, R10_in=R10_8:bv64,
  ---
  >         CF_in=CF_19:bv1, NF_in=NF_13:bv1, R0_in=R0_16:bv64, R10_in=R10_8:bv64,
  1304,1311c1395,1402
  <         R18_in=R18_8:bv64, R19_in=R19_11:bv64, R1_in=0x40:bv64, R20_in=R20_10:bv64,
  <         R21_in=R21_9:bv64, R22_in=R22_10:bv64, R23_in=R23_12:bv64,
  <         R24_in=R24_16:bv64, R25_in=R25_12:bv64, R26_in=R26_8:bv64,
  <         R27_in=R27_8:bv64, R28_in=R28_8:bv64, R29_in=R29_9:bv64, R2_in=R21_9:bv64,
  <         R30_in=0x41174c:bv64, R31_in=R31_9:bv64, R3_in=R3_8:bv64, R4_in=R4_8:bv64,
  <         R5_in=R5_8:bv64, R6_in=R6_8:bv64, R7_in=R7_8:bv64, R8_in=R8_8:bv64,
  <         R9_in=R9_8:bv64, VF_in=VF_13:bv1, ZF_in=ZF_21:bv1,
  <         __BranchTaken_in=0x1:bv1);
  ---
  >         R18_in=R18_8:bv64, R19_in=R19_11:bv64, R1_in=R1_13:bv64,
  >         R20_in=R20_10:bv64, R21_in=R21_9:bv64, R22_in=R22_10:bv64,
  >         R23_in=R23_12:bv64, R24_in=R24_16:bv64, R25_in=R25_12:bv64,
  >         R26_in=R26_8:bv64, R27_in=R27_8:bv64, R28_in=R28_8:bv64, R29_in=R29_9:bv64,
  >         R2_in=R2_13:bv64, R30_in=R30_14:bv64, R31_in=R31_9:bv64, R3_in=R3_8:bv64,
  >         R4_in=R4_8:bv64, R5_in=R5_8:bv64, R6_in=R6_8:bv64, R7_in=R7_8:bv64,
  >         R8_in=R8_8:bv64, R9_in=R9_8:bv64, VF_in=VF_13:bv1, ZF_in=ZF_21:bv1,
  >         __BranchTaken_in=__BranchTaken_18:bv1);
  1317,1318c1408,1412
  <         bvsub(R19_12:bv64, R23_13:bv64)),
  <         bvsub(sign_extend(64, R19_12:bv64), sign_extend(64, R23_13:bv64))))) { .comment = "op: 0xeb17027f" };
  ---
  >         bvadd(bvadd(R19_12:bv64,
  >           bvnot(bvshl(R23_13:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64)),
  >         bvadd(bvadd(sign_extend(64, R19_12:bv64),
  >           sign_extend(64, bvnot(bvshl(R23_13:bv64, zero_extend(52, 0x0:bv12))))),
  >          0x1:bv128)))) { .comment = "op: 0xeb17027f" };
  1320,1321c1414,1417
  <         bvsub(R19_12:bv64, R23_13:bv64)),
  <         bvadd(zero_extend(64, R19_12:bv64), zero_extend(64, bvnot(R23_13:bv64)),
  ---
  >         bvadd(bvadd(R19_12:bv64,
  >           bvnot(bvshl(R23_13:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64)),
  >         bvadd(bvadd(zero_extend(64, R19_12:bv64),
  >           zero_extend(64, bvnot(bvshl(R23_13:bv64, zero_extend(52, 0x0:bv12))))),
  1323,1324c1419,1423
  <      var ZF_23:bv1 := booltobv1(eq(bvsub(R19_12:bv64, R23_13:bv64), 0x0:bv64)) { .comment = "op: 0xeb17027f" };
  <      var NF_15:bv1 := extract(64,63, bvsub(R19_12:bv64, R23_13:bv64)) { .comment = "op: 0xeb17027f" };
  ---
  >      var ZF_23:bv1 := booltobv1(eq(bvadd(bvadd(R19_12:bv64,
  >          bvnot(bvshl(R23_13:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64),
  >        0x0:bv64)) { .comment = "op: 0xeb17027f" };
  >      var NF_15:bv1 := extract(64,63, bvadd(bvadd(R19_12:bv64,
  >        bvnot(bvshl(R23_13:bv64, zero_extend(52, 0x0:bv12)))), 0x1:bv64)) { .comment = "op: 0xeb17027f" };
  1328,1331c1427,1429
  <      var ZF_23:bv1 := booltobv1(eq(bvsub(R19_12:bv64, R23_13:bv64), 0x0:bv64));
  <      guard boolnot(eq(booltobv1(eq(bvsub(R19_12:bv64, R23_13:bv64), 0x0:bv64)),
  <        0x1:bv1));
  <      var __BranchTaken_20:bv1 := 0x1:bv1;
  ---
  >      var ZF_25:bv1 := ZF_23:bv1;
  >      guard boolnot(eq(ZF_25:bv1, 0x1:bv1));
  >      var __BranchTaken_20:bv1 := booltobv1(true);
  1335,1336c1433,1434
  <      var ZF_24:bv1 := booltobv1(eq(bvsub(R19_12:bv64, R23_13:bv64), 0x0:bv64));
  <      guard eq(ZF_24:bv1, 0x1:bv1);
  ---
  >      var ZF_24:bv1 := ZF_23:bv1;
  >      guard boolnot(boolnot(eq(ZF_24:bv1, 0x1:bv1)));
  1338,1344c1436,1449
  <      var R24_18:bv64 := bvadd(bvnot(bvshl(R24_17:bv64, 0x6:bv64)), 0x1:bv64) { .comment = "op: 0xcb181bf8" };
  <      var R25_14:bv64 := bvadd(R25_13:bv64, 0x40:bv64) { .comment = "op: 0x91010339" };
  <      var R22_12:bv64 := bvadd(R22_11:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0xd10102d6" };
  <      var R25_14:bv64 := bvadd(R25_13:bv64, 0x40:bv64) { .comment = "op: 0xcb180333" };
  <      var R24_18:bv64 := bvadd(bvnot(bvshl(R24_17:bv64, 0x6:bv64)), 0x1:bv64) { .comment = "op: 0xcb180333" };
  <      var R19_13:bv64 := bvsub(bvadd(R25_13:bv64, 0x40:bv64),
  <       bvadd(bvnot(bvshl(R24_17:bv64, 0x6:bv64)), 0x1:bv64)) { .comment = "op: 0xcb180333" };
  ---
  >      var var2_4265812_bv64_1:bv64 := R24_17:bv64 { .comment = "op: 0xcb181bf8" };
  >      var R24_18:bv64 := bvadd(bvadd(var1_4265812_bv64_1:bv64,
  >        bvnot(bvshl(var2_4265812_bv64_1:bv64, zero_extend(52, 0x6:bv12)))),
  >       0x1:bv64) { .comment = "op: 0xcb181bf8" };
  >      var var2_4265816_bv64_1:bv64 := R25_13:bv64 { .comment = "op: 0x91010339" };
  >      var R25_14:bv64 := bvadd(var2_4265816_bv64_1:bv64, 0x40:bv64) { .comment = "op: 0x91010339" };
  >      var var2_4265820_bv64_1:bv64 := R22_11:bv64 { .comment = "op: 0xd10102d6" };
  >      var R22_12:bv64 := bvadd(bvadd(var2_4265820_bv64_1:bv64,
  >        0xffffffffffffffbf:bv64), 0x1:bv64) { .comment = "op: 0xd10102d6" };
  >      var var1_4265824_bv64_1:bv64 := R25_14:bv64 { .comment = "op: 0xcb180333" };
  >      var var2_4265824_bv64_1:bv64 := R24_18:bv64 { .comment = "op: 0xcb180333" };
  >      var R19_13:bv64 := bvadd(bvadd(var1_4265824_bv64_1:bv64,
  >        bvnot(bvshl(var2_4265824_bv64_1:bv64, zero_extend(52, 0x0:bv12)))),
  >       0x1:bv64) { .comment = "op: 0xcb180333" };
  1347,1351c1452,1456
  <      var R22_12:bv64 := bvadd(R22_11:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0x8b1802d6" };
  <      var var2_4265832_bv64_1:bv64 := bvadd(bvnot(bvshl(R24_17:bv64, 0x6:bv64)),
  <       0x1:bv64) { .comment = "op: 0x8b1802d6" };
  <      var R22_13:bv64 := bvadd(bvadd(R22_11:bv64, 0xffffffffffffffc0:bv64),
  <       var2_4265832_bv64_1:bv64) { .comment = "op: 0x8b1802d6" };
  ---
  >      var R25_15:bv64 := var1_4265828_bv64_1:bv64 { .comment = "op: 0xf94023f9" };
  >      var var1_4265832_bv64_1:bv64 := R22_12:bv64 { .comment = "op: 0x8b1802d6" };
  >      var var2_4265832_bv64_1:bv64 := R24_18:bv64 { .comment = "op: 0x8b1802d6" };
  >      var R22_13:bv64 := bvadd(var1_4265832_bv64_1:bv64,
  >       bvshl(var2_4265832_bv64_1:bv64, zero_extend(52, 0x0:bv12))) { .comment = "op: 0x8b1802d6" };
  1453,1454c1558,1561
  <      var var2_4265876_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_19:bv64,
  <       0x18:bv64) 64 { .comment = "op: 0xa94153f3" };
  ---
  >      var var2_4265876_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_19:bv64,
  >        0x10:bv64), 0x8:bv64) 64 { .comment = "op: 0xa94153f3" };
  >      var R19_24:bv64 := var1_4265876_bv64_1:bv64 { .comment = "op: 0xa94153f3" };
  >      var R20_24:bv64 := var2_4265876_bv64_1:bv64 { .comment = "op: 0xa94153f3" };
  1457,1458c1564,1568
  <      var var2_4265880_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_19:bv64,
  <       0x28:bv64) 64 { .comment = "op: 0xa9425bf5" };
  ---
  >      var var2_4265880_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_19:bv64,
  >        0x20:bv64), 0x8:bv64) 64 { .comment = "op: 0xa9425bf5" };
  >      var R21_20:bv64 := var1_4265880_bv64_1:bv64 { .comment = "op: 0xa9425bf5" };
  >      var R22_29:bv64 := var2_4265880_bv64_1:bv64 { .comment = "op: 0xa9425bf5" };
  >      var var1_4265884_bv64_1:bv64 := R31_19:bv64 { .comment = "op: 0xa8c57bfd" };
  1462c1572,1574
  <      var R31_20:bv64 := bvadd(R31_19:bv64, 0x50:bv64) { .comment = "op: 0xa8c57bfd" };
  ---
  >      var R29_20:bv64 := var2_4265884_bv64_1:bv64 { .comment = "op: 0xa8c57bfd" };
  >      var R30_31:bv64 := var3_4265884_bv64_1:bv64 { .comment = "op: 0xa8c57bfd" };
  >      var R31_20:bv64 := bvadd(var1_4265884_bv64_1:bv64, 0x50:bv64) { .comment = "op: 0xa8c57bfd" };
  1464c1576
  <      var __BranchTaken_43:bv1 := 0x1:bv1 { .comment = "op: 0xd65f03c0" };
  ---
  >      var __BranchTaken_43:bv1 := booltobv1(true) { .comment = "op: 0xd65f03c0" };
  1561,1575c1673,1674
  <      var var1_4266076_bv64_1:bv64 := 0x0:bv64 { .comment = "op: 0xaa1403e0" };
  <      var R22_25:bv64 := bvadd(R22_24:bv64, 0xffffffffffffffc0:bv64) { .comment = "op: 0xd10102d6" };
  <      var R1_23:bv64 := 0x40:bv64 { .comment = "op: 0xd2800801" };
  <      var R30_25:bv64 := 0x41186c:bv64 { .comment = "op: 0x97fffcbe" };
  <      var __BranchTaken_36:bv1 := 0x1:bv1 { .comment = "op: 0x97fffcbe" };
  <      (var BTypeNext_19:bv2=BTypeNext_out, var CF_31:bv1=CF_out,
  <         var NF_22:bv1=NF_out, var R0_27:bv64=R0_out, var R10_15:bv64=R10_out,
  <         var R11_15:bv64=R11_out, var R12_15:bv64=R12_out, var R13_15:bv64=R13_out,
  <         var R14_15:bv64=R14_out, var R15_15:bv64=R15_out, var R16_21:bv64=R16_out,
  <         var R17_18:bv64=R17_out, var R18_15:bv64=R18_out, var R19_21:bv64=R19_out,
  <         var R1_24:bv64=R1_out, var R20_21:bv64=R20_out, var R21_17:bv64=R21_out,
  <         var R22_26:bv64=R22_out, var R23_21:bv64=R23_out, var R24_25:bv64=R24_out,
  <         var R25_23:bv64=R25_out, var R26_15:bv64=R26_out, var R27_15:bv64=R27_out,
  <         var R28_15:bv64=R28_out, var R29_17:bv64=R29_out, var R2_23:bv64=R2_out,
  <         var R30_26:bv64=R30_out, var R31_17:bv64=R31_out, var R3_15:bv64=R3_out,
  ---
  >      var var2_4266072_bv64_1:bv64 := R21_16:bv64 { .comment = "op: 0xaa1503e2" };
  >      var R2_22:bv64 := bvor(var1_4266072_bv64_1:bv64,
  1580,1584c1679
  <      (var CF_29:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvadd(R22_23:bv64, 0xffffffffffffffc1:bv64)),
  <          bvadd(zero_extend(64, R22_23:bv64), 0xffffffffffffffc1:bv128)))),
  <       var ZF_35:bv1 := booltobv1(eq(bvadd(R22_23:bv64, 0xffffffffffffffc1:bv64),
  <         0x0:bv64)));
  ---
  >      (var CF_29:bv1 := CF_27:bv1, var ZF_35:bv1 := ZF_33:bv1);
  1586c1681
  <      var __BranchTaken_34:bv1 := 0x1:bv1;
  ---
  >      var __BranchTaken_34:bv1 := booltobv1(true);
  1590,1600c1685,1686
  <      (var CF_27:bv1 := bvnot(booltobv1(eq(zero_extend(64,
  <          bvadd(R22_23:bv64, 0xffffffffffffffc1:bv64)),
  <          bvadd(zero_extend(64, R22_23:bv64), 0xffffffffffffffc1:bv128)))),
  <       var ZF_33:bv1 := booltobv1(eq(bvadd(R22_23:bv64, 0xffffffffffffffc1:bv64),
  <         0x0:bv64)));
  <      guard booland(boolnot(eq(bvnot(booltobv1(eq(zero_extend(64,
  <            bvadd(R22_23:bv64, 0xffffffffffffffc1:bv64)),
  <            bvadd(zero_extend(64, R22_23:bv64), 0xffffffffffffffc1:bv128)))),
  <         0x1:bv1)),
  <       boolnot(eq(booltobv1(eq(bvadd(R22_23:bv64, 0xffffffffffffffc1:bv64),
  <           0x0:bv64)), 0x0:bv1)));
  ---
  >      (var CF_28:bv1 := CF_27:bv1, var ZF_34:bv1 := ZF_33:bv1);
  >      guard boolnot(booland(eq(CF_28:bv1, 0x1:bv1), eq(ZF_34:bv1, 0x0:bv1)));
  1688,1690c1774,1778
  <      guard boolnot(eq(R22_17:bv64, 0x0:bv64));
  <      var __BranchTaken_28:bv1 := 0x1:bv1;
  <      var R20_17:bv64 := bvadd(R21_12:bv64, 0x1c:bv64) { .comment = "op: 0x910072b4" };
  ---
  >      var R22_20:bv64 := R22_17:bv64;
  >      guard boolnot(eq(R22_20:bv64, 0x0:bv64));
  >      var __BranchTaken_28:bv1 := booltobv1(true);
  >      var var2_4266168_bv64_1:bv64 := R21_12:bv64 { .comment = "op: 0x910072b4" };
  >      var R20_17:bv64 := bvadd(var2_4266168_bv64_1:bv64, 0x1c:bv64) { .comment = "op: 0x910072b4" };
  1693,1695c1781,1783
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_12:bv64,
  <       0x38:bv64) R24_20:bv64 64 { .comment = "op: 0xa90363f7" };
  <      var __BranchTaken_29:bv1 := 0x1:bv1 { .comment = "op: 0x17ffffab" };
  ---
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_12:bv64,
  >        0x30:bv64), 0x8:bv64) R24_20:bv64 64 { .comment = "op: 0xa90363f7" };
  >      var __BranchTaken_29:bv1 := booltobv1(true) { .comment = "op: 0x17ffffab" };
  1703c1791,1792
  <      guard eq(R22_17:bv64, 0x0:bv64);
  ---
  >      var R22_18:bv64 := R22_17:bv64;
  >      guard boolnot(boolnot(eq(R22_18:bv64, 0x0:bv64)));
  1706,1707c1795,1798
  <      var var2_4265928_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_12:bv64,
  <       0x18:bv64) 64 { .comment = "op: 0xa94153f3" };
  ---
  >      var var2_4265928_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_12:bv64,
  >        0x10:bv64), 0x8:bv64) 64 { .comment = "op: 0xa94153f3" };
  >      var R19_17:bv64 := var1_4265928_bv64_1:bv64 { .comment = "op: 0xa94153f3" };
  >      var R20_16:bv64 := var2_4265928_bv64_1:bv64 { .comment = "op: 0xa94153f3" };
  1710,1711c1801,1805
  <      var var2_4265932_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(R31_12:bv64,
  <       0x28:bv64) 64 { .comment = "op: 0xa9425bf5" };
  ---
  >      var var2_4265932_bv64_1:bv64 := load le $stack:(bv64->bv8) bvadd(bvadd(R31_12:bv64,
  >        0x20:bv64), 0x8:bv64) 64 { .comment = "op: 0xa9425bf5" };
  >      var R21_13:bv64 := var1_4265932_bv64_1:bv64 { .comment = "op: 0xa9425bf5" };
  >      var R22_19:bv64 := var2_4265932_bv64_1:bv64 { .comment = "op: 0xa9425bf5" };
  >      var var1_4265936_bv64_1:bv64 := R31_12:bv64 { .comment = "op: 0xa8c57bfd" };
  1715c1809,1811
  <      var R31_13:bv64 := bvadd(R31_12:bv64, 0x50:bv64) { .comment = "op: 0xa8c57bfd" };
  ---
  >      var R29_13:bv64 := var2_4265936_bv64_1:bv64 { .comment = "op: 0xa8c57bfd" };
  >      var R30_19:bv64 := var3_4265936_bv64_1:bv64 { .comment = "op: 0xa8c57bfd" };
  >      var R31_13:bv64 := bvadd(var1_4265936_bv64_1:bv64, 0x50:bv64) { .comment = "op: 0xa8c57bfd" };
  1717c1813
  <      var __BranchTaken_27:bv1 := 0x1:bv1 { .comment = "op: 0xd65f03c0" };
  ---
  >      var __BranchTaken_27:bv1 := booltobv1(true) { .comment = "op: 0xd65f03c0" };
  1816,1817c1912,1963
  <    block %returns [ goto (%Return); ];
  <    block %Return [ return; ]
  ---
  >    block %returns [
  >      (var BTypeNext_out_1:bv2 := BTypeNext_9:bv2, var CF_out_1:bv1 := CF_15:bv1,
  >       var NF_out_1:bv1 := NF_10:bv1, var R0_out_1:bv64 := R0_14:bv64,
  >       var R1_out_1:bv64 := R1_11:bv64, var R10_out_1:bv64 := R10_7:bv64,
  >       var R11_out_1:bv64 := R11_7:bv64, var R12_out_1:bv64 := R12_7:bv64,
  >       var R13_out_1:bv64 := R13_7:bv64, var R14_out_1:bv64 := R14_7:bv64,
  >       var R15_out_1:bv64 := R15_7:bv64, var R16_out_1:bv64 := R16_11:bv64,
  >       var R17_out_1:bv64 := R17_9:bv64, var R18_out_1:bv64 := R18_7:bv64,
  >       var R19_out_1:bv64 := R19_9:bv64, var R2_out_1:bv64 := R2_11:bv64,
  >       var R20_out_1:bv64 := R20_8:bv64, var R21_out_1:bv64 := R21_8:bv64,
  >       var R22_out_1:bv64 := R22_9:bv64, var R23_out_1:bv64 := R23_9:bv64,
  >       var R24_out_1:bv64 := R24_13:bv64, var R25_out_1:bv64 := R25_10:bv64,
  >       var R26_out_1:bv64 := R26_7:bv64, var R27_out_1:bv64 := R27_7:bv64,
  >       var R28_out_1:bv64 := R28_7:bv64, var R29_out_1:bv64 := R29_8:bv64,
  >       var R3_out_1:bv64 := R3_7:bv64, var R30_out_1:bv64 := R30_12:bv64,
  >       var R31_out_1:bv64 := R31_8:bv64, var R4_out_1:bv64 := R4_7:bv64,
  >       var R5_out_1:bv64 := R5_7:bv64, var R6_out_1:bv64 := R6_7:bv64,
  >       var R7_out_1:bv64 := R7_7:bv64, var R8_out_1:bv64 := R8_7:bv64,
  >       var R9_out_1:bv64 := R9_7:bv64, var VF_out_1:bv1 := VF_10:bv1,
  >       var Z25_out_1:bv128 := Z25_6:bv128, var Z26_out_1:bv128 := Z26_6:bv128,
  >       var Z27_out_1:bv128 := Z27_6:bv128, var Z28_out_1:bv128 := Z28_6:bv128,
  >       var Z29_out_1:bv128 := Z29_6:bv128, var Z30_out_1:bv128 := Z30_6:bv128,
  >       var Z31_out_1:bv128 := Z31_6:bv128, var ZF_out_1:bv1 := ZF_15:bv1,
  >       var __BranchTaken_out_1:bv1 := __BranchTaken_16:bv1);
  >      goto (%Return);
  >    ];
  >    block %Return [
  >      (var BTypeNext_out:bv2 := BTypeNext_out_1:bv2, var CF_out:bv1 := CF_out_1:bv1,
  >       var NF_out:bv1 := NF_out_1:bv1, var R0_out:bv64 := R0_out_1:bv64,
  >       var R10_out:bv64 := R10_out_1:bv64, var R11_out:bv64 := R11_out_1:bv64,
  >       var R12_out:bv64 := R12_out_1:bv64, var R13_out:bv64 := R13_out_1:bv64,
  >       var R14_out:bv64 := R14_out_1:bv64, var R15_out:bv64 := R15_out_1:bv64,
  >       var R16_out:bv64 := R16_out_1:bv64, var R17_out:bv64 := R17_out_1:bv64,
  >       var R18_out:bv64 := R18_out_1:bv64, var R19_out:bv64 := R19_out_1:bv64,
  >       var R1_out:bv64 := R1_out_1:bv64, var R20_out:bv64 := R20_out_1:bv64,
  >       var R21_out:bv64 := R21_out_1:bv64, var R22_out:bv64 := R22_out_1:bv64,
  >       var R23_out:bv64 := R23_out_1:bv64, var R24_out:bv64 := R24_out_1:bv64,
  >       var R25_out:bv64 := R25_out_1:bv64, var R26_out:bv64 := R26_out_1:bv64,
  >       var R27_out:bv64 := R27_out_1:bv64, var R28_out:bv64 := R28_out_1:bv64,
  >       var R29_out:bv64 := R29_out_1:bv64, var R2_out:bv64 := R2_out_1:bv64,
  >       var R30_out:bv64 := R30_out_1:bv64, var R31_out:bv64 := R31_out_1:bv64,
  >       var R3_out:bv64 := R3_out_1:bv64, var R4_out:bv64 := R4_out_1:bv64,
  >       var R5_out:bv64 := R5_out_1:bv64, var R6_out:bv64 := R6_out_1:bv64,
  >       var R7_out:bv64 := R7_out_1:bv64, var R8_out:bv64 := R8_out_1:bv64,
  >       var R9_out:bv64 := R9_out_1:bv64, var VF_out:bv1 := VF_out_1:bv1,
  >       var Z25_out:bv128 := Z25_out_1:bv128, var Z26_out:bv128 := Z26_out_1:bv128,
  >       var Z27_out:bv128 := Z27_out_1:bv128, var Z28_out:bv128 := Z28_out_1:bv128,
  >       var Z29_out:bv128 := Z29_out_1:bv128, var Z30_out:bv128 := Z30_out_1:bv128,
  >       var Z31_out:bv128 := Z31_out_1:bv128, var ZF_out:bv1 := ZF_out_1:bv1,
  >       var __BranchTaken_out:bv1 := __BranchTaken_out_1:bv1);
  >      return;
  >    ]
  1841c1987,2012
  <    block %inputs [ goto (%md5_finish_ctx_entry); ];
  ---
  >    block %inputs [
  >      (var BTypeNext_1:bv2 := BTypeNext_in:bv2, var CF_1:bv1 := CF_in:bv1,
  >       var NF_1:bv1 := NF_in:bv1, var R0_1:bv64 := R0_in:bv64,
  >       var R1_1:bv64 := R1_in:bv64, var R10_1:bv64 := R10_in:bv64,
  >       var R11_1:bv64 := R11_in:bv64, var R12_1:bv64 := R12_in:bv64,
  >       var R13_1:bv64 := R13_in:bv64, var R14_1:bv64 := R14_in:bv64,
  >       var R15_1:bv64 := R15_in:bv64, var R16_1:bv64 := R16_in:bv64,
  >       var R17_1:bv64 := R17_in:bv64, var R18_1:bv64 := R18_in:bv64,
  >       var R19_1:bv64 := R19_in:bv64, var R2_1:bv64 := R2_in:bv64,
  >       var R20_1:bv64 := R20_in:bv64, var R21_1:bv64 := R21_in:bv64,
  >       var R22_1:bv64 := R22_in:bv64, var R23_1:bv64 := R23_in:bv64,
  >       var R24_1:bv64 := R24_in:bv64, var R25_1:bv64 := R25_in:bv64,
  >       var R26_1:bv64 := R26_in:bv64, var R27_1:bv64 := R27_in:bv64,
  >       var R28_1:bv64 := R28_in:bv64, var R29_1:bv64 := R29_in:bv64,
  >       var R3_1:bv64 := R3_in:bv64, var R30_1:bv64 := R30_in:bv64,
  >       var R31_1:bv64 := R31_in:bv64, var R4_1:bv64 := R4_in:bv64,
  >       var R5_1:bv64 := R5_in:bv64, var R6_1:bv64 := R6_in:bv64,
  >       var R7_1:bv64 := R7_in:bv64, var R8_1:bv64 := R8_in:bv64,
  >       var R9_1:bv64 := R9_in:bv64, var VF_1:bv1 := VF_in:bv1,
  >       var Z25_1:bv128 := Z25_in:bv128, var Z26_1:bv128 := Z26_in:bv128,
  >       var Z27_1:bv128 := Z27_in:bv128, var Z28_1:bv128 := Z28_in:bv128,
  >       var Z29_1:bv128 := Z29_in:bv128, var Z30_1:bv128 := Z30_in:bv128,
  >       var Z31_1:bv128 := Z31_in:bv128, var ZF_1:bv1 := ZF_in:bv1,
  >       var __BranchTaken_1:bv1 := __BranchTaken_in:bv1);
  >      goto (%md5_finish_ctx_entry);
  >    ];
  1844,1936c2015,2022
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_in:bv64,
  <       0xffffffffffffffd0:bv64) R29_in:bv64 64 { .comment = "op: 0xa9bd7bfd" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_in:bv64,
  <       0xffffffffffffffd8:bv64) R30_in:bv64 64 { .comment = "op: 0xa9bd7bfd" };
  <      var R31_2:bv64 := bvadd(R31_in:bv64, 0xffffffffffffffd0:bv64) { .comment = "op: 0xa9bd7bfd" };
  <      var R31_2:bv64 := bvadd(R31_in:bv64, 0xffffffffffffffd0:bv64) { .comment = "op: 0x910003fd" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffd0:bv64), 0x10:bv64) R19_in:bv64 64 { .comment = "op: 0xa90153f3" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffd0:bv64), 0x18:bv64) R20_in:bv64 64 { .comment = "op: 0xa90153f3" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffd0:bv64), 0x20:bv64) R21_in:bv64 64 { .comment = "op: 0xa9025bf5" };
  <      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_in:bv64,
  <        0xffffffffffffffd0:bv64), 0x28:bv64) R22_in:bv64 64 { .comment = "op: 0xa9025bf5" };
  <      goto (%md5_finish_ctx_39,%md5_finish_ctx_5);
  <    ];
  <    block %md5_finish_ctx_5 [
  <      guard eq(R0_in:bv64, 0x0:bv64);
  <      var __BranchTaken_18:bv1 := 0x1:bv1;
  <      var R3_13:bv64 := 0x415000:bv64 { .comment = "op: 0x90000023" };
  <      var var2_4265644_bv64_1:bv64 := 0x415000:bv64 { .comment = "op: 0x9135c063" };
  <      var R3_14:bv64 := 0x415d70:bv64 { .comment = "op: 0x9135c063" };
  <      var R1_20:bv64 := 0x415000:bv64 { .comment = "op: 0x90000021" };
  <      var R0_15:bv64 := 0x415000:bv64 { .comment = "op: 0x90000020" };
  <      var var2_4265656_bv64_1:bv64 := 0x415d70:bv64 { .comment = "op: 0x912be063" };
  <      var R3_15:bv64 := 0x416868:bv64 { .comment = "op: 0x912be063" };
  <      var var2_4265660_bv64_1:bv64 := 0x415000:bv64 { .comment = "op: 0x91190021" };
  <      var R1_21:bv64 := 0x415640:bv64 { .comment = "op: 0x91190021" };
  <      var var2_4265664_bv64_1:bv64 := 0x415000:bv64 { .comment = "op: 0x9119e000" };
  <      var R0_16:bv64 := 0x415678:bv64 { .comment = "op: 0x9119e000" };
  <      var R2_12:bv64 := 0x3a9:bv64 { .comment = "op: 0x52807522" };
  <      var R30_13:bv64 := 0x4116cc:bv64 { .comment = "op: 0x97ffc3ea" };
  <      var __BranchTaken_19:bv1 := 0x1:bv1 { .comment = "op: 0x97ffc3ea" };
  <      var R30_14:bv64 := 0x4116cc:bv64 { .comment = "R30 = R30_in" };
  <      assert eq(0x4116cc:bv64, R30_in:bv64) { .comment = "R30 = R30_in" };
  <      goto (%FUN_402670_entry_881);
  <    ];
  <    block %FUN_402670_entry_881 { .address = 4204144 } [
  <      var R30_begin_FUN_402670_4204144_16:bv64 := 0x4116cc:bv64;
  <      var R16_10:bv64 := 0x430000:bv64 { .comment = "op: 0xd0000170" };
  <      var var1_4204148_bv64_16:bv64 := 0x430000:bv64 { .comment = "op: 0xf9416611" };
  <      var var2_4204148_bv64_17:bv64 := load le $mem:(bv64->bv8) 0x4302c8:bv64 64 { .comment = "op: 0xf9416611" };
  <      var var2_4204152_bv64_19:bv64 := 0x430000:bv64 { .comment = "op: 0x910b2210" };
  <      var R16_11:bv64 := 0x4302c8:bv64 { .comment = "op: 0x910b2210" };
  <      var BTypeNext_9:bv2 := 0x1:bv2 { .comment = "op: 0xd61f0220" };
  <      var __BranchTaken_20:bv1 := 0x1:bv1 { .comment = "op: 0xd61f0220" };
  <      (var R30_begin_FUN_402670_4204144_17:bv64 := 0x4116cc:bv64,
  <       var R30_15:bv64 := 0x4116cc:bv64) { .comment = "R30 = R30_in" };
  <      assert true { .comment = "R30 = R30_in" };
  <      (var BTypeNext_10:bv2=BTypeNext_out, var CF_14:bv1=CF_out,
  <         var NF_8:bv1=NF_out, var R0_17:bv64=R0_out, var R10_6:bv64=R10_out,
  <         var R11_6:bv64=R11_out, var R12_6:bv64=R12_out, var R13_6:bv64=R13_out,
  <         var R14_6:bv64=R14_out, var R15_6:bv64=R15_out, var R16_12:bv64=R16_out,
  <         var R17_9:bv64=R17_out, var R18_6:bv64=R18_out, var R19_8:bv64=R19_out,
  <         var R1_22:bv64=R1_out, var R20_8:bv64=R20_out, var R21_10:bv64=R21_out,
  <         var R22_8:bv64=R22_out, var R23_6:bv64=R23_out, var R24_6:bv64=R24_out,
  <         var R25_6:bv64=R25_out, var R26_6:bv64=R26_out, var R27_6:bv64=R27_out,
  <         var R28_6:bv64=R28_out, var R29_8:bv64=R29_out, var R2_13:bv64=R2_out,
  <         var R30_16:bv64=R30_out, var R31_8:bv64=R31_out, var R3_16:bv64=R3_out,
  <         var R4_10:bv64=R4_out, var R5_10:bv64=R5_out, var R6_7:bv64=R6_out,
  <         var R7_6:bv64=R7_out, var R8_6:bv64=R8_out, var R9_6:bv64=R9_out,
  <         var VF_8:bv1=VF_out, var Z25_5:bv128=Z25_out, var Z26_5:bv128=Z26_out,
  <         var Z27_5:bv128=Z27_out, var Z28_5:bv128=Z28_out, var Z29_5:bv128=Z29_out,
  <         var Z30_5:bv128=Z30_out, var Z31_5:bv128=Z31_out, var ZF_11:bv1=ZF_out,
  <         var __BranchTaken_21:bv1=__BranchTaken_out) := call @__assert_fail(BTypeNext_in=0x1:bv2,
  <         CF_in=CF_in:bv1, NF_in=NF_in:bv1, R0_in=0x415678:bv64, R10_in=R10_in:bv64,
  <         R11_in=R11_in:bv64, R12_in=R12_in:bv64, R13_in=R13_in:bv64,
  <         R14_in=R14_in:bv64, R15_in=R15_in:bv64, R16_in=0x4302c8:bv64,
  <         R17_in=var2_4204148_bv64_17:bv64, R18_in=R18_in:bv64, R19_in=R19_in:bv64,
  <         R1_in=0x415640:bv64, R20_in=R20_in:bv64, R21_in=R21_in:bv64,
  <         R22_in=R22_in:bv64, R23_in=R23_in:bv64, R24_in=R24_in:bv64,
  <         R25_in=R25_in:bv64, R26_in=R26_in:bv64, R27_in=R27_in:bv64,
  <         R28_in=R28_in:bv64, R29_in=bvadd(R31_in:bv64, 0xffffffffffffffd0:bv64),
  <         R2_in=0x3a9:bv64, R30_in=0x4116cc:bv64,
  <         R31_in=bvadd(R31_in:bv64, 0xffffffffffffffd0:bv64), R3_in=0x416868:bv64,
  <         R4_in=R4_in:bv64, R5_in=R5_in:bv64, R6_in=R6_in:bv64, R7_in=R7_in:bv64,
  <         R8_in=R8_in:bv64, R9_in=R9_in:bv64, VF_in=VF_in:bv1, Z25_in=Z25_in:bv128,
  <         Z26_in=Z26_in:bv128, Z27_in=Z27_in:bv128, Z28_in=Z28_in:bv128,
  <         Z29_in=Z29_in:bv128, Z30_in=Z30_in:bv128, Z31_in=Z31_in:bv128,
  <         ZF_in=ZF_in:bv1, __BranchTaken_in=0x1:bv1);
  <      goto (%FUN_402670_basil_return_1_882);
  <    ];
  <    block %FUN_402670_basil_return_1_882 [ goto (%_inlineret_5); ];
  <    block %_inlineret_5 [ goto (%md5_finish_ctx_basil_return_1); ];
  <    block %md5_finish_ctx_39 [
  <      guard boolnot(eq(R0_in:bv64, 0x0:bv64));
  <      var var1_4265396_bv64_1:bv64 := 0x0:bv64 { .comment = "op: 0xaa0103f4" };
  <      goto (%md5_finish_ctx_37);
  <    ];
  <    block %md5_finish_ctx_37 { .address = 4265396;
  <        .originalLabel = "DOP2kandQpWYCON8wQxi0A==" } [
  <      goto (%md5_finish_ctx_35,%md5_finish_ctx_9);
  <    ];
  ---
  >      var R30_begin_md5_finish_ctx_4265377:bv64 := R30_1:bv64;
  >      var var1_4265376_bv64_1:bv64 := R31_1:bv64 { .comment = "op: 0xa9bd7bfd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(R31_1:bv64,
  >       0xffffffffffffffd0:bv64) R29_1:bv64 64 { .comment = "op: 0xa9bd7bfd" };
  >      $stack:(bv64->bv8) := store le $stack:(bv64->bv8) bvadd(bvadd(R31_1:bv64,
  >        0xffffffffffffffd0:bv64), 0x8:bv64) R30_1:bv64 64 { .comment = "op: 0xa9bd7bfd" };
  >      var R31_2:bv64 := bvadd(var1_4265376_bv64_1:bv64, 0xffffffffffffffd0:bv64) { .comment = "op: 0xa9bd7bfd" };
  >      var R29_2:bv64 := bvadd(R31_2:bv64, 0x0:bv64) { .comment = "op: 0x910003fd" };
  [1]
