;; Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Arguments come from WASI args_sizes_get / args_get; argument 0 (the program) is skipped.
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_sizes_get" (func $args_sizes_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_get" (func $args_get (param i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 0: argc, 4: argv buf size, 8: iovec, 16: nwritten, 32..: text out, 1024..: argv pointers, 2048..: argv strings
  (data (i32.const 3072) "argument #")
  (data (i32.const 3100) " is ")
  (global $olen (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 32) (global.get $olen)) (local.get $c))
    (global.set $olen (i32.add (global.get $olen) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32)
    (local $i i32)
    (block $done (loop $l
      (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l))))

  ;; print a non-negative int (single or multiple digits)
  (func $put_int (param $v i32)
    (if (i32.ge_u (local.get $v) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $v) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 8) (i32.const 32))
    (i32.store (i32.const 12) (global.get $olen))
    (drop (call $fd_write (i32.const 1) (i32.const 8) (i32.const 1) (i32.const 16)))
    (global.set $olen (i32.const 0)))

  (func (export "_start")
    (local $i i32) (local $p i32) (local $q i32)
    (drop (call $args_sizes_get (i32.const 0) (i32.const 4)))
    (drop (call $args_get (i32.const 1024) (i32.const 2048)))
    (local.set $i (i32.const 1))
    (block $done (loop $l
      (br_if $done (i32.ge_u (local.get $i) (i32.load (i32.const 0))))
      (call $put_mem (i32.const 3072) (i32.const 10))
      (call $put_int (i32.sub (local.get $i) (i32.const 1)))
      (call $put_mem (i32.const 3100) (i32.const 4))
      (local.set $p (i32.load (i32.add (i32.const 1024) (i32.mul (local.get $i) (i32.const 4)))))
      (local.set $q (local.get $p))
      (block $e (loop $s
        (br_if $e (i32.eqz (i32.load8_u (local.get $q))))
        (call $putc (i32.load8_u (local.get $q)))
        (local.set $q (i32.add (local.get $q) (i32.const 1)))
        (br $s)))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l)))
    (call $flush)))
