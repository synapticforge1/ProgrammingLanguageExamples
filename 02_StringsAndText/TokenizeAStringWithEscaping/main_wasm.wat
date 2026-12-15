;; Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
;; Transliterated from main_rs.rs (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the input string (36 bytes)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $in i32 (i32.const 1024))
  (global $len i32 (i32.const 36))

  ;; one^|uno||three^^^^|four^^^|^cuatro|   (separator '|' = 124, escape '^' = 94)
  (data (i32.const 1024) "one^|uno||three^^^^|four^^^|^cuatro|")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; Tokenize the input as in main_rs.rs and write each token as 'token', separated by ", ".
  (func $tokenize (local $i i32) (local $ch i32)
    (call $putc (i32.const 91))  ;; '['
    (call $putc (i32.const 39))  ;; '\''
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $len)))
        (local.set $ch (i32.load8_u (i32.add (global.get $in) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (if (i32.eq (local.get $ch) (i32.const 124))        ;; separator: close token, open next
          (then
            (call $putc (i32.const 39))
            (call $putc (i32.const 44))
            (call $putc (i32.const 32))
            (call $putc (i32.const 39)))
          (else
            (if (i32.eq (local.get $ch) (i32.const 94))     ;; escape: take the next char literally
              (then
                (if (i32.lt_u (local.get $i) (global.get $len))
                  (then
                    (call $putc (i32.load8_u (i32.add (global.get $in) (local.get $i))))
                    (local.set $i (i32.add (local.get $i) (i32.const 1))))))
              (else (call $putc (local.get $ch))))))
        (br $next)))
    (call $putc (i32.const 39))  ;; '\''
    (call $putc (i32.const 93))  ;; ']'
    (call $putc (i32.const 10))) ;; '\n'

  (func (export "_start")
    (call $tokenize)
    (call $flush)))
