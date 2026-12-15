;; Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WASI preview 1 has no formatting facility: the string is assembled from its three pieces ("Mary had a ", the value, " lamb.").
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "Mary had a ")
  (data (i32.const 1040) "little")
  (data (i32.const 1056) " lamb.\n")

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (global.get $out) (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (global.set $out (i32.add (global.get $out) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func (export "_start")
    (call $put_str (i32.const 1024) (i32.const 11))
    (call $put_str (i32.const 1040) (i32.const 6))
    (call $put_str (i32.const 1056) (i32.const 7))
    (call $flush)))
