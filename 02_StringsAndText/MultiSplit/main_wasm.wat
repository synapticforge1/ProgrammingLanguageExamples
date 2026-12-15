;; Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   2048     the text "a!===b=!=c" (10 bytes)
  ;;   2100     separator strings "==" "!=" "="
  ;;   2200     separator set 1: (ptr, len) pairs for "==" "!=" "="
  ;;   2224     separator set 2: (ptr, len) pairs for "!=" "==" "="
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $first (mut i32) (i32.const 1))
  (global $text i32 (i32.const 2048))
  (global $n i32 (i32.const 10))

  (data (i32.const 2048) "a!===b=!=c")
  (data (i32.const 2100) "==" "!=" "=")
  ;; set 1: (2100,2) (2102,2) (2104,1)   set 2: (2102,2) (2100,2) (2104,1)
  (data (i32.const 2200)
    "\34\08\00\00" "\02\00\00\00" "\36\08\00\00" "\02\00\00\00" "\38\08\00\00" "\01\00\00\00")
  (data (i32.const 2224)
    "\36\08\00\00" "\02\00\00\00" "\34\08\00\00" "\02\00\00\00" "\38\08\00\00" "\01\00\00\00")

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

  ;; ", " between list items
  (func $comma
    (if (i32.eqz (global.get $first))
      (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
    (global.set $first (i32.const 0)))

  ;; 'text[from..to)'
  (func $emit_text (param $from i32) (param $to i32)
    (call $comma)
    (call $putc (i32.const 39))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $from) (local.get $to)))
        (call $putc (i32.load8_u (i32.add (global.get $text) (local.get $from))))
        (local.set $from (i32.add (local.get $from) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 39)))

  ;; (j, i)
  (func $emit_pair (param $j i32) (param $i i32)
    (call $comma)
    (call $putc (i32.const 40))
    (call $put_int (local.get $j))
    (call $putc (i32.const 44))
    (call $putc (i32.const 32))
    (call $put_int (local.get $i))
    (call $putc (i32.const 41)))

  ;; 1 when the separator at $sp (length $len) starts text at $i
  (func $starts_at (param $sp i32) (param $len i32) (param $i i32) (result i32)
    (local $k i32)
    (if (i32.gt_u (i32.add (local.get $i) (local.get $len)) (global.get $n))
      (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $len)))
        (if (i32.ne
              (i32.load8_u (i32.add (local.get $sp) (local.get $k)))
              (i32.load8_u (i32.add (global.get $text) (i32.add (local.get $i) (local.get $k)))))
          (then (return (i32.const 0))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; ---- the algorithm: $tab points at three (ptr, len) pairs ----
  (func $multisplit (param $tab i32)
    (local $i i32) (local $last i32) (local $j i32) (local $matched i32)
    (local $sp i32) (local $len i32)
    (global.set $first (i32.const 1))
    (call $putc (i32.const 91)) ;; '['
    (block $end
      (loop $scan
        (br_if $end (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $matched (i32.const 0))
        (local.set $j (i32.const 0))
        (block $found
          (loop $try
            (br_if $found (i32.ge_u (local.get $j) (i32.const 3)))
            (local.set $sp (i32.load (i32.add (local.get $tab) (i32.shl (local.get $j) (i32.const 3)))))
            (local.set $len (i32.load (i32.add (local.get $tab) (i32.add (i32.shl (local.get $j) (i32.const 3)) (i32.const 4)))))
            (if (call $starts_at (local.get $sp) (local.get $len) (local.get $i))
              (then
                (if (i32.gt_u (local.get $i) (local.get $last))
                  (then (call $emit_text (local.get $last) (local.get $i))))
                (call $emit_pair (local.get $j) (local.get $i))
                (local.set $i (i32.add (local.get $i) (local.get $len)))
                (local.set $last (local.get $i))
                (local.set $matched (i32.const 1))
                (br $found)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $try)))
        (if (i32.eqz (local.get $matched))
          (then (local.set $i (i32.add (local.get $i) (i32.const 1)))))
        (br $scan)))
    (if (i32.gt_u (local.get $i) (local.get $last))
      (then (call $emit_text (local.get $last) (local.get $i))))
    (call $putc (i32.const 93))  ;; ']'
    (call $putc (i32.const 10))) ;; '\n'

  (func (export "_start")
    (call $multisplit (i32.const 2200))
    (call $multisplit (i32.const 2224))
    (call $flush)))
