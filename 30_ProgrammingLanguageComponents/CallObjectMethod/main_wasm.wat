;; Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no classes: the "instance method" takes the object (an unused i32 handle) first, the "static method" does not. Output via WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  (data (i32.const 16) "Hello instance world!\n")  ;; 22 bytes
  (data (i32.const 48) "Hello static world!\n")    ;; 20 bytes

  (func $print (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; instance method: self first
  (func $instance_method (param $self i32) (param $ptr i32) (param $len i32)
    (call $print (local.get $ptr) (local.get $len)))

  ;; static method: no self
  (func $static_method (param $ptr i32) (param $len i32)
    (call $print (local.get $ptr) (local.get $len)))

  (func (export "_start")
    (call $instance_method (i32.const 0) (i32.const 16) (i32.const 22))
    (call $static_method (i32.const 48) (i32.const 20)))
)
