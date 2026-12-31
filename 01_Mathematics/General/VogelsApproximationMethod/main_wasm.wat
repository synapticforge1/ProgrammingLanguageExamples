;; Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (all tables are i32 values):
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024 supply (4)   1040 demand (5)   1072 costs (4 x 5, row by row)
  ;;   1160 row_done (4)  1184 col_done (5)  1216 results (4 x 5)
  ;;   2048 text: header line (22 bytes)   2100 "\nTotal Cost = " (14)   2120 "WXYZ"
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $supply i32 (i32.const 1024))
  (global $demand i32 (i32.const 1040))
  (global $costs i32 (i32.const 1072))
  (global $row_done i32 (i32.const 1160))
  (global $col_done i32 (i32.const 1184))
  (global $results i32 (i32.const 1216))

  ;; return slots: diff -> $d0 penalty, $d1 lowest cost, $d2 its position
  (global $d0 (mut i32) (i32.const 0))
  (global $d1 (mut i32) (i32.const 0))
  (global $d2 (mut i32) (i32.const 0))
  ;; max_penalty -> $m0 row, $m1 column, $m2 lowest cost, $m3 penalty
  (global $m0 (mut i32) (i32.const 0))
  (global $m1 (mut i32) (i32.const 0))
  (global $m2 (mut i32) (i32.const 0))
  (global $m3 (mut i32) (i32.const 0))
  ;; next_cell -> $c0 row, $c1 column
  (global $c0 (mut i32) (i32.const 0))
  (global $c1 (mut i32) (i32.const 0))

  ;; 50 60 50 50
  (data (i32.const 1024) "\32\00\00\00\3c\00\00\00\32\00\00\00\32\00\00\00")
  ;; 30 20 70 30 60
  (data (i32.const 1040) "\1e\00\00\00\14\00\00\00\46\00\00\00\1e\00\00\00\3c\00\00\00")
  ;; 16 16 13 22 17 / 14 14 13 19 15 / 19 19 20 23 50 / 50 12 50 15 11
  (data (i32.const 1072) "\10\00\00\00\10\00\00\00\0d\00\00\00\16\00\00\00\11\00\00\00\0e\00\00\00\0e\00\00\00\0d\00\00\00\13\00\00\00\0f\00\00\00"
    "\13\00\00\00\13\00\00\00\14\00\00\00\17\00\00\00\32\00\00\00\32\00\00\00\0c\00\00\00\32\00\00\00\0f\00\00\00\0b\00\00\00")
  (data (i32.const 2048) "    A   B   C   D   E\0a")
  (data (i32.const 2100) "\0aTotal Cost = ")
  (data (i32.const 2120) "WXYZ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (loop $again
      (if (i32.gt_s (local.get $n) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (local.set $n (i32.sub (local.get $n) (i32.const 1)))
          (br $again)))))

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

  ;; two spaces, then the value right-aligned in a field of 2 (values are below 100)
  (func $put_cell (param $v i32)
    (call $putc (i32.const 32))
    (call $putc (i32.const 32))
    (if (i32.lt_s (local.get $v) (i32.const 10))
      (then (call $putc (i32.const 32))))
    (call $put_int (local.get $v)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- table access ----
  (func $ld (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $st (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; cost of cell (row, column)
  (func $cost (param $r i32) (param $c i32) (result i32)
    (call $ld (global.get $costs) (i32.add (i32.mul (local.get $r) (i32.const 5)) (local.get $c))))

  ;; ---- the algorithm ----
  ;; penalty, lowest cost and position of the lowest cost for row or column j
  (func $diff (param $j i32) (param $len i32) (param $is_row i32)
    (local $i i32) (local $c i32) (local $done i32)
    (local $min1 i32) (local $min2 i32) (local $min_p i32)
    (local.set $min1 (i32.const 2147483647))
    (local.set $min2 (i32.const 2147483647))
    (local.set $min_p (i32.const -1))
    (block $end
      (loop $next
        (br_if $end (i32.ge_s (local.get $i) (local.get $len)))
        (if (local.get $is_row)
          (then (local.set $done (call $ld (global.get $col_done) (local.get $i))))
          (else (local.set $done (call $ld (global.get $row_done) (local.get $i)))))
        (if (i32.eqz (local.get $done))
          (then
            (if (local.get $is_row)
              (then (local.set $c (call $cost (local.get $j) (local.get $i))))
              (else (local.set $c (call $cost (local.get $i) (local.get $j)))))
            (if (i32.lt_s (local.get $c) (local.get $min1))
              (then
                (local.set $min2 (local.get $min1))
                (local.set $min1 (local.get $c))
                (local.set $min_p (local.get $i)))
              (else
                (if (i32.lt_s (local.get $c) (local.get $min2))
                  (then (local.set $min2 (local.get $c))))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (global.set $d0 (i32.sub (local.get $min2) (local.get $min1)))
    (global.set $d1 (local.get $min1))
    (global.set $d2 (local.get $min_p)))

  (func $max_penalty (param $len1 i32) (param $len2 i32) (param $is_row i32)
    (local $i i32) (local $done i32)
    (local $md i32) (local $pc i32) (local $pm i32) (local $mc i32)
    (local.set $md (i32.const -2147483648))
    (local.set $pc (i32.const -1))
    (local.set $pm (i32.const -1))
    (local.set $mc (i32.const -1))
    (block $end
      (loop $next
        (br_if $end (i32.ge_s (local.get $i) (local.get $len1)))
        (if (local.get $is_row)
          (then (local.set $done (call $ld (global.get $row_done) (local.get $i))))
          (else (local.set $done (call $ld (global.get $col_done) (local.get $i)))))
        (if (i32.eqz (local.get $done))
          (then
            (call $diff (local.get $i) (local.get $len2) (local.get $is_row))
            (if (i32.gt_s (global.get $d0) (local.get $md))
              (then
                (local.set $md (global.get $d0))   ;; max diff
                (local.set $pm (local.get $i))     ;; pos of max diff
                (local.set $mc (global.get $d1))   ;; min cost
                (local.set $pc (global.get $d2))))));; pos of min cost
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (local.get $is_row)
      (then (global.set $m0 (local.get $pm)) (global.set $m1 (local.get $pc)))
      (else (global.set $m0 (local.get $pc)) (global.set $m1 (local.get $pm))))
    (global.set $m2 (local.get $mc))
    (global.set $m3 (local.get $md)))

  (func $next_cell
    (local $a0 i32) (local $a1 i32) (local $a2 i32) (local $a3 i32)
    ;; res1: best row
    (call $max_penalty (i32.const 4) (i32.const 5) (i32.const 1))
    (local.set $a0 (global.get $m0))
    (local.set $a1 (global.get $m1))
    (local.set $a2 (global.get $m2))
    (local.set $a3 (global.get $m3))
    ;; res2: best column (left in $m0..$m3)
    (call $max_penalty (i32.const 5) (i32.const 4) (i32.const 0))
    (if (i32.eq (local.get $a3) (global.get $m3))
      (then
        (if (i32.lt_s (local.get $a2) (global.get $m2))
          (then (global.set $c0 (local.get $a0)) (global.set $c1 (local.get $a1)))
          (else (global.set $c0 (global.get $m0)) (global.set $c1 (global.get $m1)))))
      (else
        (if (i32.gt_s (local.get $a3) (global.get $m3))
          (then (global.set $c0 (global.get $m0)) (global.set $c1 (global.get $m1)))
          (else (global.set $c0 (local.get $a0)) (global.set $c1 (local.get $a1)))))))

  (func (export "_start")
    (local $i i32) (local $j i32) (local $r i32) (local $c i32) (local $q i32)
    (local $supply_left i32) (local $total_cost i32) (local $d i32) (local $s i32)
    (loop $sum
      (local.set $supply_left
        (i32.add (local.get $supply_left) (call $ld (global.get $supply) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $sum (i32.lt_s (local.get $i) (i32.const 4))))
    (block $done
      (loop $step
        (br_if $done (i32.le_s (local.get $supply_left) (i32.const 0)))
        (call $next_cell)
        (local.set $r (global.get $c0))
        (local.set $c (global.get $c1))
        (local.set $d (call $ld (global.get $demand) (local.get $c)))
        (local.set $s (call $ld (global.get $supply) (local.get $r)))
        (local.set $q (select (local.get $d) (local.get $s) (i32.le_s (local.get $d) (local.get $s))))
        (local.set $d (i32.sub (local.get $d) (local.get $q)))
        (call $st (global.get $demand) (local.get $c) (local.get $d))
        (if (i32.eqz (local.get $d))
          (then (call $st (global.get $col_done) (local.get $c) (i32.const 1))))
        (local.set $s (i32.sub (local.get $s) (local.get $q)))
        (call $st (global.get $supply) (local.get $r) (local.get $s))
        (if (i32.eqz (local.get $s))
          (then (call $st (global.get $row_done) (local.get $r) (i32.const 1))))
        (call $st (global.get $results)
          (i32.add (i32.mul (local.get $r) (i32.const 5)) (local.get $c)) (local.get $q))
        (local.set $supply_left (i32.sub (local.get $supply_left) (local.get $q)))
        (local.set $total_cost
          (i32.add (local.get $total_cost)
            (i32.mul (local.get $q) (call $cost (local.get $r) (local.get $c)))))
        (br $step)))

    (call $put_str (i32.const 2048) (i32.const 22))
    (local.set $i (i32.const 0))
    (loop $rows
      (call $putc (i32.load8_u (i32.add (i32.const 2120) (local.get $i))))
      (local.set $j (i32.const 0))
      (loop $cols
        (call $put_cell (call $ld (global.get $results)
          (i32.add (i32.mul (local.get $i) (i32.const 5)) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $cols (i32.lt_s (local.get $j) (i32.const 5))))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $rows (i32.lt_s (local.get $i) (i32.const 4))))
    (call $put_str (i32.const 2100) (i32.const 14))
    (call $put_int (local.get $total_cost))
    (call $putc (i32.const 10))
    (call $flush)))
