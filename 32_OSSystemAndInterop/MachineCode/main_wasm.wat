;; Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Exempt (D40): WebAssembly cannot execute data as machine code. This version decodes the same x64 byte sequence
;; (89 C8 01 D0 C3 = mov eax,ecx / add eax,edx / ret) and interprets it on a register file in linear memory.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec  8..11 bytes written  16..63 text scratch  256..287 registers eax ecx edx ebx esp ebp esi edi
  ;; 512.. the "machine code"
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 512) "\89\c8\01\d0\c3")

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

  (func $reg_addr (param $r i32) (result i32)
    (i32.add (i32.const 256) (i32.shl (local.get $r) (i32.const 2))))

  ;; Interpret the bytes at 512 until ret: 89 /r = mov r/m32,r32 and 01 /r = add r/m32,r32 (register forms, mod = 3).
  (func $run (param $a i32) (param $b i32) (result i32)
    (local $pc i32) (local $op i32) (local $modrm i32) (local $reg i32) (local $rm i32)
    (i32.store (call $reg_addr (i32.const 1)) (local.get $a)) ;; ecx = 7 (Windows x64 first argument)
    (i32.store (call $reg_addr (i32.const 2)) (local.get $b)) ;; edx = 12 (second argument)
    (local.set $pc (i32.const 512))
    (block $done
      (loop $step
        (local.set $op (i32.load8_u (local.get $pc)))
        (local.set $pc (i32.add (local.get $pc) (i32.const 1)))
        (br_if $done (i32.eq (local.get $op) (i32.const 0xC3))) ;; ret
        (local.set $modrm (i32.load8_u (local.get $pc)))
        (local.set $pc (i32.add (local.get $pc) (i32.const 1)))
        (local.set $reg (i32.and (i32.shr_u (local.get $modrm) (i32.const 3)) (i32.const 7)))
        (local.set $rm (i32.and (local.get $modrm) (i32.const 7)))
        (if (i32.eq (local.get $op) (i32.const 0x89))
          (then
            (i32.store (call $reg_addr (local.get $rm)) (i32.load (call $reg_addr (local.get $reg))))))
        (if (i32.eq (local.get $op) (i32.const 0x01))
          (then
            (i32.store (call $reg_addr (local.get $rm))
              (i32.add (i32.load (call $reg_addr (local.get $rm)))
                       (i32.load (call $reg_addr (local.get $reg)))))))
        (br $step)))
    (i32.load (call $reg_addr (i32.const 0)))) ;; eax

  (func (export "_start")
    (call $put_int (call $run (i32.const 7) (i32.const 12)))
    (call $putc (i32.const 10))
    (call $flush)))
