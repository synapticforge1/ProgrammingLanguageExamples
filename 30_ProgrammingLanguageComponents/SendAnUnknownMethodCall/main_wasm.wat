;; Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no reflection: a name table in memory holds each method's name and table index, and call_indirect
;; invokes the method found by comparing the run-time name. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..47 digits scratch, 64.. name table: "foo\00" then the table index (i32 0)
  (data (i32.const 64) "foo\00" "\00\00\00\00")
  (data (i32.const 128) "foo\00")   ;; the run-time name

  (type $method (func (param i32) (result i32)))
  (table 1 funcref)
  (elem (i32.const 0) $foo)

  ;; Example.foo
  (func $foo (type $method) (param $x i32) (result i32)
    (i32.add (i32.const 42) (local.get $x)))

  ;; 1 when the NUL-terminated strings at $a and $b are equal
  (func $streq (param $a i32) (param $b i32) (result i32)
    (block $done
      (loop $next
        (br_if $done (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))))
        (if (i32.eqz (i32.load8_u (local.get $a))) (then (return (i32.const 1))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; writes the decimal digits of $v followed by a newline
  (func $print_int (param $v i32)
    (local $p i32)
    (local.set $p (i32.const 47))
    (i32.store8 (local.get $p) (i32.const 10))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (local.get $v)))
    (i32.store (i32.const 0) (local.get $p))
    (i32.store (i32.const 4) (i32.sub (i32.const 48) (local.get $p)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $main (export "_start")
    (if (call $streq (i32.const 64) (i32.const 128))
      (then (call $print_int
        (call_indirect (type $method) (i32.const 5) (i32.load (i32.const 68)))))))
)
