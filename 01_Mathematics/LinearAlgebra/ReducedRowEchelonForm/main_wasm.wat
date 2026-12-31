;; Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The 3 x 4 matrix of f64 is at memory offset 0 (row-major). Every result is a whole number, so the printer writes the
;; integer part and ".0"; a negative zero (x == 0 and 1/x < 0) keeps its "-" as Python prints it.
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 1 2 -1 -4 / 2 3 -1 -11 / -2 0 -3 22
  (data (i32.const 0)
    "\00\00\00\00\00\00\f0\3f" "\00\00\00\00\00\00\00\40" "\00\00\00\00\00\00\f0\bf" "\00\00\00\00\00\00\10\c0"
    "\00\00\00\00\00\00\00\40" "\00\00\00\00\00\00\08\40" "\00\00\00\00\00\00\f0\bf" "\00\00\00\00\00\00\26\c0"
    "\00\00\00\00\00\00\00\c0" "\00\00\00\00\00\00\00\00" "\00\00\00\00\00\00\08\c0" "\00\00\00\00\00\00\36\40")
  (global $len (mut i32) (i32.const 0))

  (func $get (param $r i32) (param $c i32) (result f64)
    (f64.load (i32.shl (i32.add (i32.shl (local.get $r) (i32.const 2)) (local.get $c)) (i32.const 3))))
  (func $set (param $r i32) (param $c i32) (param $v f64)
    (f64.store (i32.shl (i32.add (i32.shl (local.get $r) (i32.const 2)) (local.get $c)) (i32.const 3)) (local.get $v)))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 256) (global.get $len)) (local.get $c))
    (global.set $len (i32.add (global.get $len) (i32.const 1))))

  (func $put_u (param $n i64)
    (if (i64.ge_u (local.get $n) (i64.const 10))
      (then (call $put_u (i64.div_u (local.get $n) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))

  (func $put_f (param $x f64)
    (if (i32.or (f64.lt (local.get $x) (f64.const 0))
                (i32.and (f64.eq (local.get $x) (f64.const 0))
                         (f64.lt (f64.div (f64.const 1) (local.get $x)) (f64.const 0))))
      (then (call $putc (i32.const 45))))
    (call $put_u (i64.trunc_f64_u (f64.abs (local.get $x))))
    (call $putc (i32.const 46))
    (call $putc (i32.const 48)))

  (func $rref
    (local $r i32) (local $i i32) (local $lead i32) (local $j i32) (local $k i32) (local $lv f64) (local $t f64)
    (block $done
      (loop $rows
        (br_if $done (i32.ge_u (local.get $r) (i32.const 3)))
        (br_if $done (i32.ge_u (local.get $lead) (i32.const 4)))
        (local.set $i (local.get $r))
        (block $found
          (loop $find
            (br_if $found (f64.ne (call $get (local.get $i) (local.get $lead)) (f64.const 0)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (if (i32.eq (local.get $i) (i32.const 3))
              (then
                (local.set $i (local.get $r))
                (local.set $lead (i32.add (local.get $lead) (i32.const 1)))
                (br_if $done (i32.eq (local.get $lead) (i32.const 4)))))
            (br $find)))
        ;; swap rows i and r
        (local.set $j (i32.const 0))
        (loop $sw
          (local.set $t (call $get (local.get $i) (local.get $j)))
          (call $set (local.get $i) (local.get $j) (call $get (local.get $r) (local.get $j)))
          (call $set (local.get $r) (local.get $j) (local.get $t))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br_if $sw (i32.lt_u (local.get $j) (i32.const 4))))
        ;; divide row r by the pivot
        (local.set $lv (call $get (local.get $r) (local.get $lead)))
        (local.set $j (i32.const 0))
        (loop $dv
          (call $set (local.get $r) (local.get $j) (f64.div (call $get (local.get $r) (local.get $j)) (local.get $lv)))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br_if $dv (i32.lt_u (local.get $j) (i32.const 4))))
        ;; subtract lv * row r from every other row
        (local.set $k (i32.const 0))
        (loop $ks
          (if (i32.ne (local.get $k) (local.get $r))
            (then
              (local.set $lv (call $get (local.get $k) (local.get $lead)))
              (local.set $j (i32.const 0))
              (loop $el
                (call $set (local.get $k) (local.get $j)
                  (f64.sub (call $get (local.get $k) (local.get $j))
                           (f64.mul (local.get $lv) (call $get (local.get $r) (local.get $j)))))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br_if $el (i32.lt_u (local.get $j) (i32.const 4))))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $ks (i32.lt_u (local.get $k) (i32.const 3))))
        (local.set $lead (i32.add (local.get $lead) (i32.const 1)))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $rows))))

  (func (export "_start")
    (local $r i32) (local $c i32)
    (call $rref)
    (loop $rows
      (call $putc (i32.const 91))
      (local.set $c (i32.const 0))
      (loop $cols
        (if (local.get $c)
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (call $put_f (call $get (local.get $r) (local.get $c)))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $cols (i32.lt_u (local.get $c) (i32.const 4))))
      (call $putc (i32.const 93))
      (call $putc (i32.const 10))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $rows (i32.lt_u (local.get $r) (i32.const 3))))
    (i32.store (i32.const 128) (i32.const 256))
    (i32.store (i32.const 132) (global.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 128) (i32.const 1) (i32.const 140)))))
