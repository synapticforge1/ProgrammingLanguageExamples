;; Rosetta Code: Stem-and-leaf plot - https://rosettacode.org/wiki/Stem-and-leaf_plot
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the data, one byte per value
  ;;   2048..   the key text            4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $arr i32 (i32.const 1024))
  (global $count i32 (i32.const 121))

  ;; the 121 values of the task, as bytes (all are below 256)
  (data (i32.const 1024) "\0c\7f\1c\2a\27\71\2a\12\2c\76\2c\25\71\7c\25\30\7f\24\1d\1f\7d\8b\83\73\69\84\68\7b\23\71\7a\2a\75\77\3a\6d\17\69\3f\1b\2c\69\63\29\80\79\74\7d\20\3d\25\7f\1d\71\79\3a\72\7e\35\72\60\19\6d\07\1f\8d\2e\0d\1b\2b\75\74\1b\07\44\28\1f\73\7c\2a\80\34\47\76\75\26\1b\6a\21\75\74\6f\28\77\2f\69\39\7a\6d\7c\73\2b\78\2b\1b\1b\12\1c\30\7d\6b\72\22\85\2d\78\1e\7f\1f\74\92")

  (data (i32.const 2048) "\0a\0aKey:\0a Stem multiplier: 10\0a X | Y  =>  10*X+Y\0a")
  (global $key_len i32 (i32.const 47))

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $get (param $i i32) (result i32)
    (i32.load8_u (i32.add (global.get $arr) (local.get $i))))

  (func $set (param $i i32) (param $v i32)
    (i32.store8 (i32.add (global.get $arr) (local.get $i)) (local.get $v)))

  ;; insertion sort of the byte array
  (func $sort (local $a i32) (local $b i32) (local $key i32)
    (local.set $a (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_s (local.get $a) (global.get $count)))
        (local.set $key (call $get (local.get $a)))
        (local.set $b (i32.sub (local.get $a) (i32.const 1)))
        (block $shifted
          (loop $shift
            (br_if $shifted (i32.lt_s (local.get $b) (i32.const 0)))
            (br_if $shifted (i32.le_s (call $get (local.get $b)) (local.get $key)))
            (call $set (i32.add (local.get $b) (i32.const 1)) (call $get (local.get $b)))
            (local.set $b (i32.sub (local.get $b) (i32.const 1)))
            (br $shift)))
        (call $set (i32.add (local.get $b) (i32.const 1)) (local.get $key))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (br $outer))))

  (func $leaf_plot (local $next i32) (local $j i32) (local $d i32) (local $k i32)
    (call $sort)
    (local.set $next (i32.div_u (call $get (i32.const 0)) (i32.const 10)))
    (block $done
      (loop $each
        (br_if $done (i32.ge_s (local.get $j) (global.get $count)))
        (local.set $d (i32.div_u (call $get (local.get $j)) (i32.const 10)))
        (block $stems_done
          (loop $stems
            (br_if $stems_done (i32.lt_s (local.get $d) (local.get $next)))
            (if (i32.gt_s (local.get $j) (i32.const 0))
              (then (call $putc (i32.const 10))))
            (if (i32.lt_u (local.get $next) (i32.const 10))
              (then (call $putc (i32.const 32))))
            (call $put_int (local.get $next))
            (call $putc (i32.const 32))
            (call $putc (i32.const 124)) ;; '|'
            (local.set $next (i32.add (local.get $next) (i32.const 1)))
            (br $stems)))
        (call $putc (i32.const 32))
        (call $put_int (i32.rem_u (call $get (local.get $j)) (i32.const 10)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $each)))
    ;; the key text
    (block $key_done
      (loop $key
        (br_if $key_done (i32.ge_u (local.get $k) (global.get $key_len)))
        (call $putc (i32.load8_u (i32.add (i32.const 2048) (local.get $k))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $key))))

  (func $main (export "_start")
    (call $leaf_plot)
    (call $flush))
)
