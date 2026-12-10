;; Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Every floor assignment 0..3124 is read as five base-5 digits (floor = digit + 1) for Baker, Cooper, Fletcher,
;; Miller, Smith; the first one that uses five different floors and meets all conditions is printed.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   128..    name strings (each padded to 16 bytes)
  ;;   256..260 the five floors (bytes)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 128) "Baker\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 144) "Cooper\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 160) "Fletcher\00\00\00\00\00\00\00\00")
  (data (i32.const 176) "Miller\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 192) "Smith\00\00\00\00\00\00\00\00\00\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  ;; prints the NUL-terminated string at $p
  (func $put_str (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the puzzle ----
  (func $floor (param $i i32) (result i32)
    (i32.load8_u (i32.add (i32.const 256) (local.get $i))))

  (func $abs (param $v i32) (result i32)
    (select (i32.sub (i32.const 0) (local.get $v)) (local.get $v) (i32.lt_s (local.get $v) (i32.const 0))))

  ;; 1 when the floors stored at 256..260 satisfy every condition
  (func $ok (result i32)
    (local $i i32) (local $j i32)
    ;; all floors different
    (local.set $i (i32.const 0))
    (loop $outer
      (local.set $j (i32.add (local.get $i) (i32.const 1)))
      (block $jdone (loop $inner
        (br_if $jdone (i32.ge_u (local.get $j) (i32.const 5)))
        (if (i32.eq (call $floor (local.get $i)) (call $floor (local.get $j)))
          (then (return (i32.const 0))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $inner)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $outer (i32.lt_u (local.get $i) (i32.const 4))))
    ;; Baker != 5, Cooper != 1, Fletcher != 1 and != 5
    (if (i32.eq (call $floor (i32.const 0)) (i32.const 5)) (then (return (i32.const 0))))
    (if (i32.eq (call $floor (i32.const 1)) (i32.const 1)) (then (return (i32.const 0))))
    (if (i32.eq (call $floor (i32.const 2)) (i32.const 1)) (then (return (i32.const 0))))
    (if (i32.eq (call $floor (i32.const 2)) (i32.const 5)) (then (return (i32.const 0))))
    ;; Cooper < Miller
    (if (i32.ge_s (call $floor (i32.const 1)) (call $floor (i32.const 3))) (then (return (i32.const 0))))
    ;; |Smith - Fletcher| > 1
    (if (i32.le_s (call $abs (i32.sub (call $floor (i32.const 4)) (call $floor (i32.const 2)))) (i32.const 1))
      (then (return (i32.const 0))))
    ;; |Cooper - Fletcher| > 1
    (if (i32.le_s (call $abs (i32.sub (call $floor (i32.const 1)) (call $floor (i32.const 2)))) (i32.const 1))
      (then (return (i32.const 0))))
    (i32.const 1))

  (func $main (export "_start")
    (local $n i32) (local $k i32) (local $t i32)
    (block $found
      (loop $search
        (br_if $found (i32.ge_u (local.get $n) (i32.const 3125)))
        ;; decode n into five base-5 digits, floor = digit + 1
        (local.set $t (local.get $n))
        (local.set $k (i32.const 0))
        (loop $digits
          (i32.store8 (i32.add (i32.const 256) (local.get $k))
            (i32.add (i32.rem_u (local.get $t) (i32.const 5)) (i32.const 1)))
          (local.set $t (i32.div_u (local.get $t) (i32.const 5)))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $digits (i32.lt_u (local.get $k) (i32.const 5))))
        (if (call $ok)
          (then
            (local.set $k (i32.const 0))
            (loop $print
              (call $put_str (i32.add (i32.const 128) (i32.shl (local.get $k) (i32.const 4))))
              (call $putc (i32.const 32))
              (call $put_int (call $floor (local.get $k)))
              (call $putc (i32.const 10))
              (local.set $k (i32.add (local.get $k) (i32.const 1)))
              (br_if $print (i32.lt_u (local.get $k) (i32.const 5))))
            (br $found)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $search)))
    (call $flush))
)
