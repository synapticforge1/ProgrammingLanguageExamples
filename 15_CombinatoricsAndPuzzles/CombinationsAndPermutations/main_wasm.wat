;; Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   128.. text pieces (data segments)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 128) "P(12.0,")   ;; 128, length 7
  (data (i32.const 144) "C(60.0,")   ;; 144, length 7
  (data (i32.const 160) ".0) = ")    ;; 160, length 6

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.wrap_i64 (i64.add (i64.const 48) (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the algorithm (f64 arithmetic, as in main_py.py) ----
  (func $perm (param $n f64) (param $k f64) (result f64) (local $result f64) (local $i f64)
    (local.set $result (f64.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (f64.lt (local.get $i) (local.get $k))))
        (local.set $result (f64.mul (local.get $result) (f64.sub (local.get $n) (local.get $i))))
        (local.set $i (f64.add (local.get $i) (f64.const 1)))
        (br $next)))
    (local.get $result))

  (func $comb (param $n f64) (param $k f64) (result f64)
    (f64.div (call $perm (local.get $n) (local.get $k))
             (call $perm (local.get $k) (local.get $k))))

  ;; prints "<prefix><j>.0) = <value>\n"; the value is floor(v) as an integer
  (func $line (param $prefix i32) (param $j f64) (param $v f64)
    (call $put_str (local.get $prefix) (i32.const 7))
    (call $put_int (i64.trunc_f64_s (local.get $j)))
    (call $put_str (i32.const 160) (i32.const 6))
    (call $put_int (i64.trunc_f64_s (f64.floor (local.get $v))))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $j f64) (local $k f64)
    (local.set $j (f64.const 1))
    (local.set $k (f64.const 10))
    (block $pdone
      (loop $ploop
        (br_if $pdone (i32.eqz (f64.lt (local.get $j) (f64.const 12))))
        (call $line (i32.const 128) (local.get $j) (call $perm (f64.const 12) (local.get $j)))
        (local.set $j (f64.add (local.get $j) (f64.const 1)))
        (br $ploop)))
    (block $cdone
      (loop $cloop
        (br_if $cdone (i32.eqz (f64.lt (local.get $k) (f64.const 60))))
        (call $line (i32.const 144) (local.get $k) (call $comb (f64.const 60) (local.get $k)))
        (local.set $k (f64.add (local.get $k) (f64.const 10)))
        (br $cloop)))
    (call $flush)))
