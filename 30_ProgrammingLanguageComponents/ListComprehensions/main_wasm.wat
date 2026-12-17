;; Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; WebAssembly has no list comprehensions: $run(1) is nested loops, $run(2) tests each candidate through a
;; function table (call_indirect, standing in for a callback / bind), $run(3) walks every ordered candidate
;; x, y, z in 1..20 and keeps those with x <= y <= z.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   256..   label text
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 256) "Triples1: [")  ;; 11 bytes
  (data (i32.const 288) "Triples2: [")
  (data (i32.const 320) "Triples3: [")

  (type $pred (func (param i32 i32 i32) (result i32)))
  (table 1 funcref)
  (elem (i32.const 0) $is_triple)

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the predicate, reached through the function table ----
  (func $is_triple (type $pred) (param $x i32) (param $y i32) (param $z i32) (result i32)
    (i32.eq
      (i32.add (i32.mul (local.get $x) (local.get $x)) (i32.mul (local.get $y) (local.get $y)))
      (i32.mul (local.get $z) (local.get $z))))

  ;; (x, y, z)
  (func $put_triple (param $x i32) (param $y i32) (param $z i32)
    (call $putc (i32.const 40))
    (call $put_int (local.get $x))
    (call $put_str (i32.const 352) (i32.const 2))
    (call $put_int (local.get $y))
    (call $put_str (i32.const 352) (i32.const 2))
    (call $put_int (local.get $z))
    (call $putc (i32.const 41)))
  (data (i32.const 352) ", ")

  ;; mode 1: nested loops; mode 2: same loops, predicate through the table; mode 3: all candidates, then filter
  (func $run (param $mode i32) (param $label i32)
    (local $x i32) (local $y i32) (local $z i32) (local $first i32) (local $ok i32)
    (call $put_str (local.get $label) (i32.const 11))
    (local.set $first (i32.const 1))
    (local.set $x (i32.const 1))
    (block $xdone
      (loop $xloop
        (br_if $xdone (i32.gt_s (local.get $x) (i32.const 20)))
        (local.set $y (select (i32.const 1) (local.get $x) (i32.eq (local.get $mode) (i32.const 3))))
        (block $ydone
          (loop $yloop
            (br_if $ydone (i32.gt_s (local.get $y) (i32.const 20)))
            (local.set $z (select (i32.const 1) (local.get $y) (i32.eq (local.get $mode) (i32.const 3))))
            (block $zdone
              (loop $zloop
                (br_if $zdone (i32.gt_s (local.get $z) (i32.const 20)))
                (if (i32.eq (local.get $mode) (i32.const 2))
                  (then (local.set $ok (call_indirect (type $pred) (local.get $x) (local.get $y) (local.get $z) (i32.const 0))))
                  (else (local.set $ok (call $is_triple (local.get $x) (local.get $y) (local.get $z)))))
                (if (i32.eq (local.get $mode) (i32.const 3))
                  (then
                    (local.set $ok (i32.and (local.get $ok)
                      (i32.and (i32.le_s (local.get $x) (local.get $y)) (i32.le_s (local.get $y) (local.get $z)))))))
                (if (local.get $ok)
                  (then
                    (if (i32.eqz (local.get $first)) (then (call $put_str (i32.const 352) (i32.const 2))))
                    (local.set $first (i32.const 0))
                    (call $put_triple (local.get $x) (local.get $y) (local.get $z))))
                (local.set $z (i32.add (local.get $z) (i32.const 1)))
                (br $zloop)))
            (local.set $y (i32.add (local.get $y) (i32.const 1)))
            (br $yloop)))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br $xloop)))
    (call $putc (i32.const 93))   ;; ']'
    (call $putc (i32.const 10)))  ;; '\n'

  (func $main (export "_start")
    (call $run (i32.const 1) (i32.const 256))
    (call $run (i32.const 2) (i32.const 288))
    (call $run (i32.const 3) (i32.const 320))
    (call $flush))
)
