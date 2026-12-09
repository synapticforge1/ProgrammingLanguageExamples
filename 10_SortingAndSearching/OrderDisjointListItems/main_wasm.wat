;; Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024..  data   2048.. string constants
  ;;   8192..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  ;; 15 test cases of 144 bytes at 1024: n_data, n_items, data ids[16], item ids[16]
  ;; token ids index the (ptr,len) table at 3296: the cat sat on mat A B C D E
  (data (i32.const 1024) "\06\00\00\00\02\00\00\00\00\00\00\00\01\00\00\00\02\00\00\00\03\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\04\00\00\00\01\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "the cat sat on the mat" / "mat cat"
  (data (i32.const 1168) "\06\00\00\00\02\00\00\00\00\00\00\00\01\00\00\00\02\00\00\00\03\00\00\00\00\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\01\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "the cat sat on the mat" / "cat mat"
  (data (i32.const 1312) "\09\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\07\00\00\00\05\00\00\00\07\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABCABCABC" / "CACA"
  (data (i32.const 1456) "\09\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\05\00\00\00\06\00\00\00\08\00\00\00\05\00\00\00\06\00\00\00\09\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\09\00\00\00\05\00\00\00\08\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABCABDABE" / "EADA"
  (data (i32.const 1600) "\02\00\00\00\01\00\00\00\05\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "AB" / "B"
  (data (i32.const 1744) "\02\00\00\00\02\00\00\00\05\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "AB" / "BA"
  (data (i32.const 1888) "\04\00\00\00\02\00\00\00\05\00\00\00\06\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABBA" / "BA"
  (data (i32.const 2032) "\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "" / ""
  (data (i32.const 2176) "\01\00\00\00\01\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "A" / "A"
  (data (i32.const 2320) "\02\00\00\00\00\00\00\00\05\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "AB" / ""
  (data (i32.const 2464) "\04\00\00\00\02\00\00\00\05\00\00\00\06\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\05\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABBA" / "AB"
  (data (i32.const 2608) "\04\00\00\00\02\00\00\00\05\00\00\00\06\00\00\00\05\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\05\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABAB" / "AB"
  (data (i32.const 2752) "\04\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\05\00\00\00\06\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\06\00\00\00\05\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABAB" / "BABA"
  (data (i32.const 2896) "\06\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\07\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\05\00\00\00\07\00\00\00\05\00\00\00\07\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABCCBA" / "ACAC"
  (data (i32.const 3040) "\06\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\07\00\00\00\06\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\07\00\00\00\05\00\00\00\07\00\00\00\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; "ABCCBA" / "CACA"
  (data (i32.const 3296) "\48\0d\00\00\03\00\00\00\4b\0d\00\00\03\00\00\00\4e\0d\00\00\03\00\00\00\51\0d\00\00\02\00\00\00\53\0d\00\00\03\00\00\00\56\0d\00\00\01\00\00\00\57\0d\00\00\01\00\00\00\58\0d\00\00\01\00\00\00\59\0d\00\00\01\00\00\00\5a\0d\00\00\01\00\00\00") ;; token (ptr,len) table
  (data (i32.const 3400) "\74\68\65") ;; "the"
  (data (i32.const 3403) "\63\61\74") ;; "cat"
  (data (i32.const 3406) "\73\61\74") ;; "sat"
  (data (i32.const 3409) "\6f\6e") ;; "on"
  (data (i32.const 3411) "\6d\61\74") ;; "mat"
  (data (i32.const 3414) "\41") ;; "A"
  (data (i32.const 3415) "\42") ;; "B"
  (data (i32.const 3416) "\43") ;; "C"
  (data (i32.const 3417) "\44") ;; "D"
  (data (i32.const 3418) "\45") ;; "E"
  (data (i32.const 3419) "\44\61\74\61\20\4d\3a\20\27") ;; "Data M: '"
  (data (i32.const 3428) "\20\4f\72\64\65\72\20\4e\3a\20") ;; " Order N: "
  (data (i32.const 3438) "\20\2d\3e\20\4d\27\20\27") ;; " -> M' '"
  (data (i32.const 3446) "\27\0a") ;; "'\n"
  (data (i32.const 3448) "\20") ;; " "
  (data (i32.const 3449) "\27") ;; "'"

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; print token list: base = address of id array, n = count
  (func $put_list (param $base i32) (param $n i32) (local $i i32) (local $t i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.gt_s (local.get $i) (i32.const 0)) (then (call $put_str (i32.const 3448) (i32.const 1))))
        (local.set $t (i32.add (i32.const 3296) (i32.shl (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))) (i32.const 3))))
        (call $put_str (i32.load (local.get $t)) (i32.load (i32.add (local.get $t) (i32.const 4))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $pad_to (param $start i32) (param $width i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (i32.sub (global.get $out) (local.get $start)) (local.get $width)))
        (call $putc (i32.const 32))
        (br $next))))

  ;; reorder the data ids (base d, count dn) using item ids (base it, count n)
  (func $order (param $d i32) (param $dn i32) (param $it i32) (param $n i32)
    (local $i i32) (local $j i32) (local $k i32) (local $v i32) (local $b i32)
    ;; clear used[] at 4096
    (loop $clr
      (i32.store (i32.add (i32.const 4096) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $clr (i32.lt_u (local.get $i) (i32.const 16))))
    (local.set $i (i32.const 0))
    (block $idone
      (loop $inext
        (br_if $idone (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $j (i32.const 0))
        (block $jdone
          (loop $jnext
            (br_if $jdone (i32.ge_u (local.get $j) (local.get $dn)))
            (if (i32.and
                  (i32.eqz (i32.load (i32.add (i32.const 4096) (i32.shl (local.get $j) (i32.const 2)))))
                  (i32.eq (i32.load (i32.add (local.get $d) (i32.shl (local.get $j) (i32.const 2))))
                          (i32.load (i32.add (local.get $it) (i32.shl (local.get $i) (i32.const 2))))))
              (then
                (i32.store (i32.add (i32.const 4096) (i32.shl (local.get $j) (i32.const 2))) (i32.const 1))
                (i32.store (i32.add (i32.const 4200) (i32.shl (local.get $k) (i32.const 2))) (local.get $j))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $jdone)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $jnext)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $inext)))
    ;; insertion sort idx[0..k) at 4200
    (local.set $i (i32.const 1))
    (block $sdone
      (loop $snext
        (br_if $sdone (i32.ge_u (local.get $i) (local.get $k)))
        (local.set $v (i32.load (i32.add (i32.const 4200) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $b (i32.sub (local.get $i) (i32.const 1)))
        (block $wdone
          (loop $wnext
            (br_if $wdone (i32.lt_s (local.get $b) (i32.const 0)))
            (br_if $wdone (i32.le_s (i32.load (i32.add (i32.const 4200) (i32.shl (local.get $b) (i32.const 2)))) (local.get $v)))
            (i32.store (i32.add (i32.const 4200) (i32.shl (i32.add (local.get $b) (i32.const 1)) (i32.const 2)))
                       (i32.load (i32.add (i32.const 4200) (i32.shl (local.get $b) (i32.const 2)))))
            (local.set $b (i32.sub (local.get $b) (i32.const 1)))
            (br $wnext)))
        (i32.store (i32.add (i32.const 4200) (i32.shl (i32.add (local.get $b) (i32.const 1)) (i32.const 2))) (local.get $v))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $snext)))
    ;; data[idx[i]] = items[i]
    (local.set $i (i32.const 0))
    (block $adone
      (loop $anext
        (br_if $adone (i32.ge_u (local.get $i) (local.get $k)))
        (i32.store
          (i32.add (local.get $d) (i32.shl (i32.load (i32.add (i32.const 4200) (i32.shl (local.get $i) (i32.const 2)))) (i32.const 2)))
          (i32.load (i32.add (local.get $it) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $anext))))

  (func (export "_start") (local $c i32) (local $rec i32) (local $dn i32) (local $n i32) (local $d i32) (local $it i32) (local $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $c) (i32.const 15)))
        (local.set $rec (i32.add (i32.const 1024) (i32.mul (local.get $c) (i32.const 144))))
        (local.set $dn (i32.load (local.get $rec)))
        (local.set $n (i32.load (i32.add (local.get $rec) (i32.const 4))))
        (local.set $d (i32.add (local.get $rec) (i32.const 8)))
        (local.set $it (i32.add (local.get $rec) (i32.const 72)))
        (call $put_str (i32.const 3419) (i32.const 9))
        (local.set $s (i32.sub (global.get $out) (i32.const 1)))
        (call $put_list (local.get $d) (local.get $dn))
        (call $put_str (i32.const 3449) (i32.const 1))
        (call $pad_to (local.get $s) (i32.const 24))
        (call $put_str (i32.const 3428) (i32.const 10))
        (call $put_str (i32.const 3449) (i32.const 1))
        (local.set $s (i32.sub (global.get $out) (i32.const 1)))
        (call $put_list (local.get $it) (local.get $n))
        (call $put_str (i32.const 3449) (i32.const 1))
        (call $pad_to (local.get $s) (i32.const 9))
        (call $order (local.get $d) (local.get $dn) (local.get $it) (local.get $n))
        (call $put_str (i32.const 3438) (i32.const 8))
        (call $put_list (local.get $d) (local.get $dn))
        (call $put_str (i32.const 3446) (i32.const 2))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br $next)))
    (call $flush)))
