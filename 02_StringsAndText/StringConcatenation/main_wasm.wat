;; Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; "hello" at 0 (5 bytes), " world\n" at 8 (7 bytes), result buffer at 64
  (data (i32.const 0) "hello")
  (data (i32.const 8) " world\n")

  ;; copy len bytes from src to dst, return dst + len
  (func $copy (param $dst i32) (param $src i32) (param $len i32) (result i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (i32.store8 (i32.add (local.get $dst) (local.get $i))
          (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.add (local.get $dst) (local.get $len)))

  ;; write len bytes at ptr to stdout
  (func $write (param $ptr i32) (param $len i32)
    (i32.store (i32.const 128) (local.get $ptr))
    (i32.store (i32.const 132) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 128) (i32.const 1) (i32.const 136))))

  (func (export "_start")
    (local $end i32)
    ;; s2 = s1 + " world\n" built in the buffer at 64
    (local.set $end (call $copy (i32.const 64) (i32.const 0) (i32.const 5)))
    (local.set $end (call $copy (local.get $end) (i32.const 8) (i32.const 7)))
    ;; print it twice: the concatenation, then the stored variable
    (call $write (i32.const 64) (i32.sub (local.get $end) (i32.const 64)))
    (call $write (i32.const 64) (i32.sub (local.get $end) (i32.const 64)))
  )
)
