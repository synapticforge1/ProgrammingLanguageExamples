;; Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; A complex number is a (real, imaginary) pair of f64 values.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the texts below         4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "True")    ;; 1024, 4 bytes
  (data (i32.const 1032) "False")   ;; 1032, 5 bytes
  (data (i32.const 1040) ", ")      ;; 1040, 2 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_bool (param $b i32)
    (if (local.get $b)
      (then (call $put_str (i32.const 1024) (i32.const 4)))
      (else (call $put_str (i32.const 1032) (i32.const 5)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the test: imaginary part zero, real part finite and equal to its floor ----
  (func $isint (param $re f64) (param $im f64) (result i32)
    (i32.and
      (f64.eq (local.get $im) (f64.const 0))
      (i32.and
        (f64.lt (f64.abs (local.get $re)) (f64.const inf))
        (f64.eq (local.get $re) (f64.floor (local.get $re))))))

  ;; print one result line
  (func $line (param $re f64) (param $im f64)
    (call $put_bool (call $isint (local.get $re) (local.get $im)))
    (call $putc (i32.const 10)))

  ;; print one element of the list, with the separator before it unless first
  (func $elem (param $first i32) (param $re f64) (param $im f64)
    (if (i32.eqz (local.get $first))
      (then (call $put_str (i32.const 1040) (i32.const 2))))
    (call $put_bool (call $isint (local.get $re) (local.get $im))))

  (func $main (export "_start")
    (call $putc (i32.const 91)) ;; '['
    (call $elem (i32.const 1) (f64.const 1.0) (f64.const 0))
    (call $elem (i32.const 0) (f64.const 2) (f64.const 0))
    (call $elem (i32.const 0) (f64.const 3.0) (f64.const 0.0))
    (call $elem (i32.const 0) (f64.const 4.1) (f64.const 0))
    (call $elem (i32.const 0) (f64.const 3) (f64.const 4))
    (call $elem (i32.const 0) (f64.const 5.6) (f64.const 0))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10))

    (call $line (f64.const 25.000000) (f64.const 0))
    (call $line (f64.const 24.999999) (f64.const 0))
    (call $line (f64.const 25.000100) (f64.const 0))
    (call $line (f64.const -2.1e120) (f64.const 0))
    (call $line (f64.const -5e-2) (f64.const 0))
    (call $line (f64.const nan) (f64.const 0))
    (call $line (f64.const inf) (f64.const 0))
    (call $line (f64.const 5.0) (f64.const 0.0))
    (call $line (f64.const 5) (f64.const -5))
    (call $flush))
)
