;; Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)

  ;; the array: four 8-byte entries {offset, length} of the strings "foo", "bar", "baz", "biff" at 64..
  ;; (offsets 64, 67, 70, 73 hold the characters; the array itself sits at 128)
  (data (i32.const 64) "foobarbazbiff")
  (data (i32.const 128)
    "\40\00\00\00\03\00\00\00"   ;; foo
    "\43\00\00\00\03\00\00\00"   ;; bar
    "\46\00\00\00\03\00\00\00"   ;; baz
    "\49\00\00\00\04\00\00\00")  ;; biff
  (data (i32.const 0) "the array has ")
  (data (i32.const 16) " elements\0a")

  (func $main (export "_start")
    (local $n i32)
    ;; length = size of all elements / size of one element, as in the C solution
    (local.set $n (i32.div_u (i32.const 32) (i32.const 8)))
    ;; iovec 0: prefix at 0, length 14; iovec 1: the digit; iovec 2: suffix
    (i32.store (i32.const 256) (i32.const 0))
    (i32.store (i32.const 260) (i32.const 14))
    ;; digit at 300
    (i32.store8 (i32.const 300) (i32.add (i32.const 48) (local.get $n)))
    (i32.store (i32.const 264) (i32.const 300))
    (i32.store (i32.const 268) (i32.const 1))
    ;; suffix at 16, length 10
    (i32.store (i32.const 272) (i32.const 16))
    (i32.store (i32.const 276) (i32.const 10))
    ;; fd_write may write only the first iovec per call, so write each piece separately
    (drop (call $fd_write (i32.const 1) (i32.const 256) (i32.const 1) (i32.const 320)))
    (drop (call $fd_write (i32.const 1) (i32.const 264) (i32.const 1) (i32.const 320)))
    (drop (call $fd_write (i32.const 1) (i32.const 272) (i32.const 1) (i32.const 320)))
  )
)
