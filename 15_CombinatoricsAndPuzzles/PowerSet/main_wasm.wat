;; Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the subsets (i32 bit masks, up to 16)
  ;;   1200..   the set s (4 x i32)     2048.. text constants
  ;;   4096..   output buffer (flushed once at the end)
  ;; A subset is a bit mask over s; bit k set means s[k] is in the subset.
  (global $out (mut i32) (i32.const 4096))
  (global $r i32 (i32.const 1024))
  (global $s i32 (i32.const 1200))
  (global $ns i32 (i32.const 4))

  ;; s = 0, 1, 2, 3 as little-endian i32 values
  (data (i32.const 1200) "\00\00\00\00" "\01\00\00\00" "\02\00\00\00" "\03\00\00\00")
  (data (i32.const 2048) "r: ")                                    ;; 3 bytes
  (data (i32.const 2051) " e: ")                                   ;; 4 bytes
  (data (i32.const 2055) ", ")                                     ;; 2 bytes
  (data (i32.const 2057) "\0apowersetlist([0, 1, 2, 3]) =\0a  ")   ;; 32 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (loop $next
      (if (i32.gt_s (local.get $n) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (local.set $n (i32.sub (local.get $n) (i32.const 1)))
          (br $next)))))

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- subsets ----
  (func $get_r (param $i i32) (result i32)
    (i32.load (i32.add (global.get $r) (i32.shl (local.get $i) (i32.const 2)))))

  ;; prints "[[], [0], ...]" for the first $n subsets
  (func $repr (param $n i32) (local $i i32) (local $k i32) (local $m i32) (local $first i32)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $put_str (i32.const 2055) (i32.const 2))))
        (call $putc (i32.const 91))
        (local.set $m (call $get_r (local.get $i)))
        (local.set $first (i32.const 1))
        (local.set $k (i32.const 0))
        (block $kdone
          (loop $knext
            (br_if $kdone (i32.ge_s (local.get $k) (global.get $ns)))
            (if (i32.and (i32.shr_u (local.get $m) (local.get $k)) (i32.const 1))
              (then
                (if (i32.eqz (local.get $first))
                  (then (call $put_str (i32.const 2055) (i32.const 2))))
                (call $put_int (i32.load (i32.add (global.get $s) (i32.shl (local.get $k) (i32.const 2)))))
                (local.set $first (i32.const 0))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $knext)))
        (call $putc (i32.const 93)) ;; ']'
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)))

  (func (export "_start") (local $n i32) (local $k i32) (local $j i32) (local $start i32)
    (local.set $n (i32.const 1))
    (i32.store (global.get $r) (i32.const 0))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $k) (global.get $ns)))
        (call $put_str (i32.const 2048) (i32.const 3))
        (local.set $start (global.get $out))
        (call $repr (local.get $n))
        ;; pad to 55 columns
        (block $padded
          (loop $pad
            (br_if $padded (i32.ge_s (i32.sub (global.get $out) (local.get $start)) (i32.const 55)))
            (call $putc (i32.const 32))
            (br $pad)))
        (call $put_str (i32.const 2051) (i32.const 4))
        (call $put_int (i32.load (i32.add (global.get $s) (i32.shl (local.get $k) (i32.const 2)))))
        (call $putc (i32.const 10))
        ;; r[n + j] = r[j] | (1 << k)
        (local.set $j (i32.const 0))
        (block $jdone
          (loop $jnext
            (br_if $jdone (i32.ge_s (local.get $j) (local.get $n)))
            (i32.store
              (i32.add (global.get $r) (i32.shl (i32.add (local.get $n) (local.get $j)) (i32.const 2)))
              (i32.or (call $get_r (local.get $j)) (i32.shl (i32.const 1) (local.get $k))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $jnext)))
        (local.set $n (i32.shl (local.get $n) (i32.const 1)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $put_str (i32.const 2057) (i32.const 32))
    (call $repr (local.get $n))
    (call $putc (i32.const 10))
    (call $flush)))
