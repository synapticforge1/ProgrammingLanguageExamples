;; Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads the file named by argv[1], otherwise rsc/input.txt, from the preopened directory "." (wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm). AST text up to 64 KB, 1024 nodes.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_sizes_get"
    (func $args_sizes_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_get"
    (func $args_get (param i32 i32) (result i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd   16 argc   20 argbuf size
  ;;   40 globals count   44 strings count   64..95 digit scratch
  ;;   256 "rsc/input.txt" (13)   320 "Datasize: " (10)   336 " Strings: " (10)   352 "push  " (6)
  ;;   368 "jmp    (" (8)   384 "jz     (" (8)
  ;;   1024 argv pointers   1536 argv text
  ;;   2048 node names (16 bytes each, NUL ended)   2560 opcode names (8 bytes each)
  ;;   2816 opcode of each node type (node types 10..24 only)
  ;;   4096 node type   8192 left   12288 right   16384 value pointer   20480 value length (4 bytes per node)
  ;;   24576..28671 code bytes   28672 string pointers   29696 string lengths
  ;;   30720 global name pointers   31744 global name lengths
  ;;   32768..65535 output buffer   65536..131071 the AST text
  (memory (export "memory") 2)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 320) "Datasize: ")
  (data (i32.const 336) " Strings: ")
  (data (i32.const 352) "push  ")
  (data (i32.const 368) "jmp    (")
  (data (i32.const 384) "jz     (")
  (data (i32.const 2816) "\ff\ff\ff\ff\ff\ff\ff\ff\ff\ff\10\11\05\06\07\03\04\08\0a\09\0b\0c\0d\0e\0f")
  (data (i32.const 2048) "Identifier\00")
  (data (i32.const 2064) "String\00")
  (data (i32.const 2080) "Integer\00")
  (data (i32.const 2096) "Sequence\00")
  (data (i32.const 2112) "If\00")
  (data (i32.const 2128) "Prtc\00")
  (data (i32.const 2144) "Prts\00")
  (data (i32.const 2160) "Prti\00")
  (data (i32.const 2176) "While\00")
  (data (i32.const 2192) "Assign\00")
  (data (i32.const 2208) "Negate\00")
  (data (i32.const 2224) "Not\00")
  (data (i32.const 2240) "Multiply\00")
  (data (i32.const 2256) "Divide\00")
  (data (i32.const 2272) "Mod\00")
  (data (i32.const 2288) "Add\00")
  (data (i32.const 2304) "Subtract\00")
  (data (i32.const 2320) "Less\00")
  (data (i32.const 2336) "LessEqual\00")
  (data (i32.const 2352) "Greater\00")
  (data (i32.const 2368) "GreaterEqual\00")
  (data (i32.const 2384) "Equal\00")
  (data (i32.const 2400) "NotEqual\00")
  (data (i32.const 2416) "And\00")
  (data (i32.const 2432) "Or\00")
  (data (i32.const 2560) "fetch\00")
  (data (i32.const 2568) "store\00")
  (data (i32.const 2576) "push\00")
  (data (i32.const 2584) "add\00")
  (data (i32.const 2592) "sub\00")
  (data (i32.const 2600) "mul\00")
  (data (i32.const 2608) "div\00")
  (data (i32.const 2616) "mod\00")
  (data (i32.const 2624) "lt\00")
  (data (i32.const 2632) "gt\00")
  (data (i32.const 2640) "le\00")
  (data (i32.const 2648) "ge\00")
  (data (i32.const 2656) "eq\00")
  (data (i32.const 2664) "ne\00")
  (data (i32.const 2672) "and\00")
  (data (i32.const 2680) "or\00")
  (data (i32.const 2688) "neg\00")
  (data (i32.const 2696) "not\00")
  (data (i32.const 2704) "jmp\00")
  (data (i32.const 2712) "jz\00")
  (data (i32.const 2720) "prtc\00")
  (data (i32.const 2728) "prts\00")
  (data (i32.const 2736) "prti\00")
  (data (i32.const 2744) "halt\00")
  (global $out (mut i32) (i32.const 32768))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))
  (global $lp (mut i32) (i32.const 0))     ;; cursor into the AST text
  (global $tend (mut i32) (i32.const 0))   ;; end of the AST text
  (global $nn (mut i32) (i32.const 0))     ;; node count
  (global $cl (mut i32) (i32.const 0))     ;; code length

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  ;; write the NUL-ended string at p
  (func $put_cstr (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $strlen (param $p i32) (result i32)
    (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $n)))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

  ;; length of the decimal text of n, with its minus sign
  (func $int_len (param $n i32) (result i32)
    (local $len i32)
    (if (i32.lt_s (local.get $n) (i32.const 0))
      (then (local.set $len (i32.const 1))
            (local.set $n (i32.sub (i32.const 0) (local.get $n)))))
    (if (i32.eqz (local.get $n)) (then (return (i32.const 1))))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
        (br $next)))
    (local.get $len))

  (func $put_int (param $n i32)
    (local $i i32)
    (if (i32.lt_s (local.get $n) (i32.const 0))
      (then (call $putc (i32.const 45))
            (local.set $n (i32.sub (i32.const 0) (local.get $n)))))
    (if (i32.eqz (local.get $n)) (then (call $putc (i32.const 48)) (return)))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (i32.store8 (i32.add (i32.const 64) (local.get $i))
                    (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
        (br $next)))
    (block $out
      (loop $back
        (br_if $out (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (call $putc (i32.load8_u (i32.add (i32.const 64) (local.get $i))))
        (br $back))))

  ;; n right-aligned in a field of w characters
  (func $put_int_w (param $n i32) (param $w i32)
    (local $pad i32)
    (local.set $pad (i32.sub (local.get $w) (call $int_len (local.get $n))))
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $pad) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $pad (i32.sub (local.get $pad) (i32.const 1)))
        (br $next)))
    (call $put_int (local.get $n)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 32768))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 32768)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 32768)))

  ;; do the two byte strings hold the same text
  (func $eq (param $p1 i32) (param $l1 i32) (param $p2 i32) (param $l2 i32) (result i32)
    (local $i i32)
    (if (i32.ne (local.get $l1) (local.get $l2)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $l1)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $p1) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $p2) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; decimal integer text, with an optional minus sign
  (func $atoi (param $p i32) (param $n i32) (result i32)
    (local $i i32) (local $v i32) (local $neg i32)
    (if (i32.eq (i32.load8_u (local.get $p)) (i32.const 45))
      (then (local.set $neg (i32.const 1)) (local.set $i (i32.const 1))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10))
                               (i32.sub (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.const 48))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (result i32) (local.get $neg)
      (then (i32.sub (i32.const 0) (local.get $v)))
      (else (local.get $v))))

  ;; index of the text in a table of (pointer, length) pairs, adding it when new;
  ;; the table's entry count is kept at cnt
  (func $lookup (param $tp i32) (param $tl i32) (param $cnt i32) (param $p i32) (param $n i32) (result i32)
    (local $i i32) (local $c i32)
    (local.set $c (i32.load (local.get $cnt)))
    (block $none
      (loop $next
        (br_if $none (i32.ge_u (local.get $i) (local.get $c)))
        (if (call $eq
              (i32.load (i32.add (local.get $tp) (i32.shl (local.get $i) (i32.const 2))))
              (i32.load (i32.add (local.get $tl) (i32.shl (local.get $i) (i32.const 2))))
              (local.get $p) (local.get $n))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.store (i32.add (local.get $tp) (i32.shl (local.get $c) (i32.const 2))) (local.get $p))
    (i32.store (i32.add (local.get $tl) (i32.shl (local.get $c) (i32.const 2))) (local.get $n))
    (i32.store (local.get $cnt) (i32.add (local.get $c) (i32.const 1)))
    (local.get $c))

  (func $ty (param $x i32) (result i32) (i32.load (i32.add (i32.const 4096) (i32.shl (local.get $x) (i32.const 2)))))
  (func $lf (param $x i32) (result i32) (i32.load (i32.add (i32.const 8192) (i32.shl (local.get $x) (i32.const 2)))))
  (func $rt (param $x i32) (result i32) (i32.load (i32.add (i32.const 12288) (i32.shl (local.get $x) (i32.const 2)))))
  (func $vp (param $x i32) (result i32) (i32.load (i32.add (i32.const 16384) (i32.shl (local.get $x) (i32.const 2)))))
  (func $vl (param $x i32) (result i32) (i32.load (i32.add (i32.const 20480) (i32.shl (local.get $x) (i32.const 2)))))

  (func $make_node (param $t i32) (param $l i32) (param $r i32) (param $vp i32) (param $vl i32) (result i32)
    (local $i i32)
    (local.set $i (global.get $nn))
    (i32.store (i32.add (i32.const 4096) (i32.shl (local.get $i) (i32.const 2))) (local.get $t))
    (i32.store (i32.add (i32.const 8192) (i32.shl (local.get $i) (i32.const 2))) (local.get $l))
    (i32.store (i32.add (i32.const 12288) (i32.shl (local.get $i) (i32.const 2))) (local.get $r))
    (i32.store (i32.add (i32.const 16384) (i32.shl (local.get $i) (i32.const 2))) (local.get $vp))
    (i32.store (i32.add (i32.const 20480) (i32.shl (local.get $i) (i32.const 2))) (local.get $vl))
    (global.set $nn (i32.add (local.get $i) (i32.const 1)))
    (local.get $i))

  (func $emit_byte (param $b i32)
    (i32.store8 (i32.add (i32.const 24576) (global.get $cl)) (local.get $b))
    (global.set $cl (i32.add (global.get $cl) (i32.const 1))))

  ;; four little-endian bytes
  (func $emit_word (param $x i32)
    (i32.store (i32.add (i32.const 24576) (global.get $cl)) (local.get $x))
    (global.set $cl (i32.add (global.get $cl) (i32.const 4))))

  (func $emit_word_at (param $at i32) (param $n i32)
    (i32.store (i32.add (i32.const 24576) (local.get $at)) (local.get $n)))

  (func $hole (result i32)
    (local $t i32)
    (local.set $t (global.get $cl))
    (call $emit_word (i32.const 0))
    (local.get $t))

  (func $code_gen (param $x i32)
    (local $t i32) (local $n i32) (local $p1 i32) (local $p2 i32) (local $body i32)
    (if (i32.lt_s (local.get $x) (i32.const 0)) (then (return)))
    (local.set $t (call $ty (local.get $x)))
    (if (i32.eq (local.get $t) (i32.const 0))                      ;; Identifier
      (then
        (call $emit_byte (i32.const 0))
        (call $emit_word (call $lookup (i32.const 30720) (i32.const 31744) (i32.const 40)
                                       (call $vp (local.get $x)) (call $vl (local.get $x))))
        (return)))
    (if (i32.eq (local.get $t) (i32.const 2))                      ;; Integer
      (then
        (call $emit_byte (i32.const 2))
        (call $emit_word (call $atoi (call $vp (local.get $x)) (call $vl (local.get $x))))
        (return)))
    (if (i32.eq (local.get $t) (i32.const 1))                      ;; String
      (then
        (call $emit_byte (i32.const 2))
        (call $emit_word (call $lookup (i32.const 28672) (i32.const 29696) (i32.const 44)
                                       (call $vp (local.get $x)) (call $vl (local.get $x))))
        (return)))
    (if (i32.eq (local.get $t) (i32.const 9))                      ;; Assign
      (then
        (local.set $n (call $lookup (i32.const 30720) (i32.const 31744) (i32.const 40)
                                    (call $vp (call $lf (local.get $x))) (call $vl (call $lf (local.get $x)))))
        (call $code_gen (call $rt (local.get $x)))
        (call $emit_byte (i32.const 1))
        (call $emit_word (local.get $n))
        (return)))
    (if (i32.eq (local.get $t) (i32.const 4))                      ;; If
      (then
        (call $code_gen (call $lf (local.get $x)))                 ;; expr
        (call $emit_byte (i32.const 19))                           ;; if false, jump
        (local.set $p1 (call $hole))                               ;; make room for jump dest
        (local.set $body (call $rt (local.get $x)))
        (call $code_gen (call $lf (local.get $body)))              ;; if true statements
        (if (i32.ge_s (call $rt (local.get $body)) (i32.const 0))
          (then
            (call $emit_byte (i32.const 18))                       ;; jump over else statements
            (local.set $p2 (call $hole))))
        (call $emit_word_at (local.get $p1) (i32.sub (global.get $cl) (local.get $p1)))
        (if (i32.ge_s (call $rt (local.get $body)) (i32.const 0))
          (then
            (call $code_gen (call $rt (local.get $body)))          ;; else statements
            (call $emit_word_at (local.get $p2) (i32.sub (global.get $cl) (local.get $p2)))))
        (return)))
    (if (i32.eq (local.get $t) (i32.const 8))                      ;; While
      (then
        (local.set $p1 (global.get $cl))
        (call $code_gen (call $lf (local.get $x)))
        (call $emit_byte (i32.const 19))
        (local.set $p2 (call $hole))
        (call $code_gen (call $rt (local.get $x)))
        (call $emit_byte (i32.const 18))                           ;; jump back to the top
        (call $emit_word (i32.sub (local.get $p1) (global.get $cl)))
        (call $emit_word_at (local.get $p2) (i32.sub (global.get $cl) (local.get $p2)))
        (return)))
    (if (i32.eq (local.get $t) (i32.const 3))                      ;; Sequence
      (then
        (call $code_gen (call $lf (local.get $x)))
        (call $code_gen (call $rt (local.get $x)))
        (return)))
    (if (i32.eq (local.get $t) (i32.const 5))                      ;; Prtc
      (then (call $code_gen (call $lf (local.get $x))) (call $emit_byte (i32.const 20)) (return)))
    (if (i32.eq (local.get $t) (i32.const 6))                      ;; Prts
      (then (call $code_gen (call $lf (local.get $x))) (call $emit_byte (i32.const 21)) (return)))
    (if (i32.eq (local.get $t) (i32.const 7))                      ;; Prti
      (then (call $code_gen (call $lf (local.get $x))) (call $emit_byte (i32.const 22)) (return)))
    (if (i32.or (i32.eq (local.get $t) (i32.const 10)) (i32.eq (local.get $t) (i32.const 11)))   ;; Negate, Not
      (then
        (call $code_gen (call $lf (local.get $x)))
        (call $emit_byte (i32.load8_u (i32.add (i32.const 2816) (local.get $t))))
        (return)))
    (if (i32.ge_s (local.get $t) (i32.const 12))                   ;; binary operators
      (then
        (call $code_gen (call $lf (local.get $x)))
        (call $code_gen (call $rt (local.get $x)))
        (call $emit_byte (i32.load8_u (i32.add (i32.const 2816) (local.get $t))))
        (return)))
    (unreachable))

  (func $list_code
    (local $pc i32) (local $op i32) (local $w i32) (local $i i32)
    (call $put_mem (i32.const 320) (i32.const 10))
    (call $put_int (i32.load (i32.const 40)))
    (call $put_mem (i32.const 336) (i32.const 10))
    (call $put_int (i32.load (i32.const 44)))
    (call $putc (i32.const 10))
    (block $sdone
      (loop $snext
        (br_if $sdone (i32.ge_u (local.get $i) (i32.load (i32.const 44))))
        (call $put_mem
          (i32.load (i32.add (i32.const 28672) (i32.shl (local.get $i) (i32.const 2))))
          (i32.load (i32.add (i32.const 29696) (i32.shl (local.get $i) (i32.const 2)))))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $snext)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $pc) (global.get $cl)))
        (call $put_int_w (local.get $pc) (i32.const 4))
        (call $putc (i32.const 32))
        (local.set $op (i32.load8_u (i32.add (i32.const 24576) (local.get $pc))))
        (local.set $pc (i32.add (local.get $pc) (i32.const 1)))
        (local.set $w (i32.load (i32.add (i32.const 24576) (local.get $pc))))
        (if (i32.or (i32.eq (local.get $op) (i32.const 0)) (i32.eq (local.get $op) (i32.const 1)))
          (then                                                     ;; fetch, store
            (call $put_cstr (i32.add (i32.const 2560) (i32.shl (local.get $op) (i32.const 3))))
            (call $putc (i32.const 32))
            (call $putc (i32.const 91))
            (call $put_int (local.get $w))
            (call $putc (i32.const 93))
            (local.set $pc (i32.add (local.get $pc) (i32.const 4))))
          (else (if (i32.eq (local.get $op) (i32.const 2))
            (then                                                   ;; push
              (call $put_mem (i32.const 352) (i32.const 6))
              (call $put_int (local.get $w))
              (local.set $pc (i32.add (local.get $pc) (i32.const 4))))
            (else (if (i32.or (i32.eq (local.get $op) (i32.const 18)) (i32.eq (local.get $op) (i32.const 19)))
              (then                                                 ;; jmp, jz
                (if (i32.eq (local.get $op) (i32.const 18))
                  (then (call $put_mem (i32.const 368) (i32.const 8)))
                  (else (call $put_mem (i32.const 384) (i32.const 8))))
                (call $put_int (local.get $w))
                (call $putc (i32.const 41))
                (call $putc (i32.const 32))
                (call $put_int (i32.add (local.get $pc) (local.get $w)))
                (local.set $pc (i32.add (local.get $pc) (i32.const 4))))
              (else (if (i32.and (i32.ge_u (local.get $op) (i32.const 3)) (i32.le_u (local.get $op) (i32.const 23)))
                (then (call $put_cstr (i32.add (i32.const 2560) (i32.shl (local.get $op) (i32.const 3)))))
                (else (unreachable)))))))))
        (call $putc (i32.const 10))
        (br $next))))

  ;; the node read from the next line of the text, or -1 for a ";" line
  (func $load_ast (result i32)
    (local $ls i32) (local $le i32) (local $sp i32) (local $q i32) (local $t i32) (local $i i32)
    (local $left i32) (local $right i32)
    (if (i32.ge_u (global.get $lp) (global.get $tend)) (then (return (i32.const -1))))
    (local.set $ls (global.get $lp))
    (local.set $le (local.get $ls))
    (block $eol
      (loop $find
        (br_if $eol (i32.ge_u (local.get $le) (global.get $tend)))
        (br_if $eol (i32.eq (i32.load8_u (local.get $le)) (i32.const 10)))
        (local.set $le (i32.add (local.get $le) (i32.const 1)))
        (br $find)))
    (global.set $lp (i32.add (local.get $le) (i32.const 1)))
    ;; trim blanks at both ends
    (block $t1
      (loop $trim1
        (br_if $t1 (i32.le_u (local.get $le) (local.get $ls)))
        (br_if $t1 (i32.gt_u (i32.load8_u (i32.sub (local.get $le) (i32.const 1))) (i32.const 32)))
        (local.set $le (i32.sub (local.get $le) (i32.const 1)))
        (br $trim1)))
    (block $t2
      (loop $trim2
        (br_if $t2 (i32.ge_u (local.get $ls) (local.get $le)))
        (br_if $t2 (i32.gt_u (i32.load8_u (local.get $ls)) (i32.const 32)))
        (local.set $ls (i32.add (local.get $ls) (i32.const 1)))
        (br $trim2)))
    (local.set $sp (local.get $ls))
    (block $w
      (loop $word
        (br_if $w (i32.ge_u (local.get $sp) (local.get $le)))
        (br_if $w (i32.eq (i32.load8_u (local.get $sp)) (i32.const 32)))
        (local.set $sp (i32.add (local.get $sp) (i32.const 1)))
        (br $word)))
    (if (i32.eq (local.get $sp) (local.get $ls)) (then (return (i32.const -1))))
    (if (i32.and (i32.eq (i32.sub (local.get $sp) (local.get $ls)) (i32.const 1))
                 (i32.eq (i32.load8_u (local.get $ls)) (i32.const 59)))
      (then (return (i32.const -1))))
    ;; the node type from its name
    (local.set $t (i32.const -1))
    (block $found
      (loop $scan
        (br_if $found (i32.ge_u (local.get $i) (i32.const 25)))
        (if (call $eq
              (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 4)))
              (call $strlen (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 4))))
              (local.get $ls) (i32.sub (local.get $sp) (local.get $ls)))
          (then (local.set $t (local.get $i)) (br $found)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    (if (i32.lt_s (local.get $t) (i32.const 0)) (then (unreachable)))
    (local.set $q (local.get $sp))
    (block $s
      (loop $skip
        (br_if $s (i32.ge_u (local.get $q) (local.get $le)))
        (br_if $s (i32.ne (i32.load8_u (local.get $q)) (i32.const 32)))
        (local.set $q (i32.add (local.get $q) (i32.const 1)))
        (br $skip)))
    (if (i32.lt_u (local.get $q) (local.get $le))
      (then
        (return (call $make_node (local.get $t) (i32.const -1) (i32.const -1)
                                 (local.get $q) (i32.sub (local.get $le) (local.get $q))))))
    (local.set $left (call $load_ast))
    (local.set $right (call $load_ast))
    (call $make_node (local.get $t) (local.get $left) (local.get $right) (i32.const 0) (i32.const 0)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $path i32) (local $plen i32) (local $root i32)
    ;; path = argv[1] when given, otherwise "rsc/input.txt"
    (local.set $path (i32.const 256))
    (local.set $plen (i32.const 13))
    (drop (call $args_sizes_get (i32.const 16) (i32.const 20)))
    (if (i32.gt_u (i32.load (i32.const 16)) (i32.const 1))
      (then
        (drop (call $args_get (i32.const 1024) (i32.const 1536)))
        (local.set $path (i32.load (i32.const 1028)))
        (local.set $plen (i32.const 0))
        (block $e
          (loop $l
            (br_if $e (i32.eqz (i32.load8_u (i32.add (local.get $path) (local.get $plen)))))
            (local.set $plen (i32.add (local.get $plen) (i32.const 1)))
            (br $l)))))
    ;; open the file relative to preopened fd 3 and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (local.get $plen) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 65535) (global.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $tlen (i32.add (global.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))
    (global.set $lp (global.get $text))
    (global.set $tend (i32.add (global.get $text) (global.get $tlen)))
    (local.set $root (call $load_ast))
    (call $code_gen (local.get $root))
    (call $emit_byte (i32.const 23))
    (call $list_code)
    (call $flush))
)
