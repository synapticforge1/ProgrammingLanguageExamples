;; Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no interactive mode (REPL); this module defines $f(a, b, sep) and prints the result of
;; f("Rosetta", "Code", ":"), which is Rosetta::Code. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 1024.. the strings, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "Rosetta")   ;; 7 bytes
  (data (i32.const 1040) "Code")      ;; 4 bytes
  (data (i32.const 1056) ":")        ;; 1 byte

  (func $put_bytes (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (i32.store8 (global.get $out) (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (global.set $out (i32.add (global.get $out) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; f(a, b, sep): appends a + sep + sep + b to the output buffer
  (func $f (param $ap i32) (param $al i32) (param $bp i32) (param $bl i32) (param $sp i32) (param $sl i32)
    (call $put_bytes (local.get $ap) (local.get $al))
    (call $put_bytes (local.get $sp) (local.get $sl))
    (call $put_bytes (local.get $sp) (local.get $sl))
    (call $put_bytes (local.get $bp) (local.get $bl)))

  (func (export "_start")
    (call $f (i32.const 1024) (i32.const 7) (i32.const 1040) (i32.const 4) (i32.const 1056) (i32.const 1))
    (i32.store8 (global.get $out) (i32.const 10))
    (global.set $out (i32.add (global.get $out) (i32.const 1)))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))
)
