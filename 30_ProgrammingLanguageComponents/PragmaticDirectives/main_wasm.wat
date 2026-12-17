;; Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
;; Transliterated from main_rs.rs (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no pragmas or preprocessor. D73: the closest module-level directives are shown instead: the (start)
;; section runs a function before any export, (memory 1) fixes the linear memory size and (data) places bytes in it.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  (global $out (mut i32) (i32.const 4096))
  (global $state (mut i32) (i32.const 0))

  ;; string table: offset, length
  (data (i32.const 1024) "(start $init): the start function ran before _start\0a")           ;; 1024, 52
  (data (i32.const 1100) "(memory 1): linear memory size in 64 KiB pages = ")                 ;; 1100, 49
  (data (i32.const 1200) "(data (i32.const 1024) ...): first byte of the data segment = ")    ;; 1200, 62
  (data (i32.const 1300) "global state set by the start function = ")                         ;; 1300, 41

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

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

  ;; the start section: runs when the module is instantiated, before _start
  (func $init
    (global.set $state (i32.const 7))
    (call $put_str (i32.const 1024) (i32.const 52)))
  (start $init)

  (func (export "_start")
    (call $put_str (i32.const 1100) (i32.const 49))
    (call $put_int (memory.size))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 1200) (i32.const 62))
    (call $put_int (i32.load8_u (i32.const 1024)))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 1300) (i32.const 41))
    (call $put_int (global.get $state))
    (call $putc (i32.const 10))
    (call $flush)))
