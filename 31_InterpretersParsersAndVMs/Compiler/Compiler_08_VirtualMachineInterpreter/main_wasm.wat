;; Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution); reads argv[1] or rsc/input.txt through WASI. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm [file]
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read" (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close" (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_sizes_get" (func $args_sizes_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_get" (func $args_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "proc_exit" (func $proc_exit (param i32)))

  ;; Memory layout:
  ;;   0..7 iovec  8 nread  12 opened fd  16 argc  20 argv buffer size
  ;;   256 "rsc/input.txt"   300 "Can't open "   340 "Unknown instruction\n"
  ;;   512 argv pointers  576 argv buffer
  ;;   1024 mnemonic table: 24 names, each NUL padded to 8 bytes, in opcode order
  ;;   2048 string pool table: (pointer, length) pairs, 8 bytes each
  ;;   4096..16383 output buffer   16384..32767 stack (i32)   32768..65535 code bytes
  ;;   65536..131071 decoded string constants   131072.. the input text (8 pages = 524288 bytes in all)
  (memory (export "memory") 8)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 300) "Can't open ")
  (data (i32.const 340) "Unknown instruction\0a")
  (data (i32.const 1024)
    "fetch\00\00\00" "store\00\00\00" "push\00\00\00\00" "add\00\00\00\00\00" "sub\00\00\00\00\00" "mul\00\00\00\00\00"
    "div\00\00\00\00\00" "mod\00\00\00\00\00" "lt\00\00\00\00\00\00" "gt\00\00\00\00\00\00" "le\00\00\00\00\00\00"
    "ge\00\00\00\00\00\00" "eq\00\00\00\00\00\00" "ne\00\00\00\00\00\00" "and\00\00\00\00\00" "or\00\00\00\00\00\00"
    "neg\00\00\00\00\00" "not\00\00\00\00\00" "jmp\00\00\00\00\00" "jz\00\00\00\00\00\00" "prtc\00\00\00\00"
    "prts\00\00\00\00" "prti\00\00\00\00" "halt\00\00\00\00")

  (global $out (mut i32) (i32.const 4096))
  (global $pp (mut i32) (i32.const 131072))   ;; parse pointer
  (global $te (mut i32) (i32.const 131072))   ;; end of the input text
  (global $cp (mut i32) (i32.const 32768))    ;; code pointer
  (global $sd (mut i32) (i32.const 65536))    ;; next free byte of the string constants

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1)))
    (if (i32.ge_u (global.get $out) (i32.const 16380)) (then (call $flush))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $put_int (param $n i32)
    (if (i32.lt_s (local.get $n) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $n (i32.sub (i32.const 0) (local.get $n)))))   ;; read as unsigned below, so INT_MIN works
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $fail (param $msg i32) (param $len i32)
    (call $put_str (local.get $msg) (local.get $len))
    (call $flush)
    (call $proc_exit (i32.const 1)))

  ;; the signed 32-bit integer in the text at the parse pointer, after skipping anything but a digit or '-'
  (func $read_int (result i32)
    (local $c i32) (local $neg i32) (local $v i32)
    (block $found
      (loop $skip
        (br_if $found (i32.ge_u (global.get $pp) (global.get $te)))
        (local.set $c (i32.load8_u (global.get $pp)))
        (br_if $found (i32.eq (local.get $c) (i32.const 45)))
        (br_if $found (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57))))
        (global.set $pp (i32.add (global.get $pp) (i32.const 1)))
        (br $skip)))
    (if (i32.and (i32.lt_u (global.get $pp) (global.get $te))
                 (i32.eq (i32.load8_u (global.get $pp)) (i32.const 45)))
      (then (local.set $neg (i32.const 1)) (global.set $pp (i32.add (global.get $pp) (i32.const 1)))))
    (block $end
      (loop $digits
        (br_if $end (i32.ge_u (global.get $pp) (global.get $te)))
        (local.set $c (i32.load8_u (global.get $pp)))
        (br_if $end (i32.lt_u (local.get $c) (i32.const 48)))
        (br_if $end (i32.gt_u (local.get $c) (i32.const 57)))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
        (global.set $pp (i32.add (global.get $pp) (i32.const 1)))
        (br $digits)))
    (if (result i32) (local.get $neg)
      (then (i32.sub (i32.const 0) (local.get $v)))
      (else (local.get $v))))

  ;; opcode of the mnemonic [p, p+len), or -1
  (func $find_op (param $p i32) (param $len i32) (result i32)
    (local $k i32) (local $i i32) (local $ok i32)
    (loop $names
      (local.set $ok (i32.const 1))
      (local.set $i (i32.const 0))
      (block $cmp_done
        (loop $cmp
          (br_if $cmp_done (i32.ge_u (local.get $i) (local.get $len)))
          (if (i32.ne (i32.load8_u (i32.add (local.get $p) (local.get $i)))
                      (i32.load8_u (i32.add (i32.const 1024) (i32.add (i32.shl (local.get $k) (i32.const 3)) (local.get $i)))))
            (then (local.set $ok (i32.const 0)) (br $cmp_done)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $cmp)))
      (if (i32.and (local.get $ok)
                   (i32.eqz (i32.load8_u (i32.add (i32.const 1024) (i32.add (i32.shl (local.get $k) (i32.const 3)) (local.get $len))))))
        (then (return (local.get $k))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $names (i32.lt_u (local.get $k) (i32.const 24))))
    (i32.const -1))

  (func $emit_word (param $x i32)
    (i32.store (global.get $cp) (local.get $x))
    (global.set $cp (i32.add (global.get $cp) (i32.const 4))))

  (func $sget (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 16384) (i32.shl (local.get $i) (i32.const 2)))))

  (func $sset (param $i i32) (param $v i32)
    (i32.store (i32.add (i32.const 16384) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))


  ;; the binary operators add .. or applied to a (below) and b (top)
  (func $binop (param $op i32) (param $a i32) (param $b i32) (result i32)
    (if (i32.eq (local.get $op) (i32.const 3)) (then (return (i32.add (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 4)) (then (return (i32.sub (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 5)) (then (return (i32.mul (local.get $a) (local.get $b)))))
    ;; C like division semantics
    (if (i32.eq (local.get $op) (i32.const 6)) (then (return (i32.div_s (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 7)) (then (return (i32.rem_s (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 8)) (then (return (i32.lt_s (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 9)) (then (return (i32.gt_s (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 10)) (then (return (i32.le_s (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 11)) (then (return (i32.ge_s (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 12)) (then (return (i32.eq (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 13)) (then (return (i32.ne (local.get $a) (local.get $b)))))
    (if (i32.eq (local.get $op) (i32.const 14))
      (then (return (i32.and (i32.ne (local.get $a) (i32.const 0)) (i32.ne (local.get $b) (i32.const 0))))))
    (i32.or (i32.ne (local.get $a) (i32.const 0)) (i32.ne (local.get $b) (i32.const 0))))

  (func $run_vm (param $data_size i32)
    (local $sp i32) (local $pc i32) (local $op i32) (local $v i32) (local $t i32)
    (local.set $sp (i32.add (local.get $data_size) (i32.const 1)))   ;; the data sit at the bottom of the stack
    (block $done
      (loop $vm
        (local.set $op (i32.load8_u (i32.add (i32.const 32768) (local.get $pc))))
        (local.set $pc (i32.add (local.get $pc) (i32.const 1)))
        (block $next
          (if (i32.eqz (local.get $op))    ;; fetch
            (then
              (call $sset (local.get $sp) (call $sget (i32.load (i32.add (i32.const 32768) (local.get $pc)))))
              (local.set $sp (i32.add (local.get $sp) (i32.const 1)))
              (local.set $pc (i32.add (local.get $pc) (i32.const 4)))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 1))   ;; store
            (then
              (local.set $sp (i32.sub (local.get $sp) (i32.const 1)))
              (call $sset (i32.load (i32.add (i32.const 32768) (local.get $pc))) (call $sget (local.get $sp)))
              (local.set $pc (i32.add (local.get $pc) (i32.const 4)))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 2))   ;; push
            (then
              (call $sset (local.get $sp) (i32.load (i32.add (i32.const 32768) (local.get $pc))))
              (local.set $sp (i32.add (local.get $sp) (i32.const 1)))
              (local.set $pc (i32.add (local.get $pc) (i32.const 4)))
              (br $next)))
          (if (i32.and (i32.ge_u (local.get $op) (i32.const 3)) (i32.le_u (local.get $op) (i32.const 15)))
            (then
              (call $sset (i32.sub (local.get $sp) (i32.const 2))
                (call $binop (local.get $op)
                  (call $sget (i32.sub (local.get $sp) (i32.const 2)))
                  (call $sget (i32.sub (local.get $sp) (i32.const 1)))))
              (local.set $sp (i32.sub (local.get $sp) (i32.const 1)))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 16))   ;; neg
            (then
              (call $sset (i32.sub (local.get $sp) (i32.const 1))
                (i32.sub (i32.const 0) (call $sget (i32.sub (local.get $sp) (i32.const 1)))))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 17))   ;; not
            (then
              (call $sset (i32.sub (local.get $sp) (i32.const 1))
                (i32.eqz (call $sget (i32.sub (local.get $sp) (i32.const 1)))))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 18))   ;; jmp
            (then
              (local.set $pc (i32.add (local.get $pc) (i32.load (i32.add (i32.const 32768) (local.get $pc)))))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 19))   ;; jz
            (then
              (local.set $sp (i32.sub (local.get $sp) (i32.const 1)))
              (if (i32.ne (call $sget (local.get $sp)) (i32.const 0))
                (then (local.set $pc (i32.add (local.get $pc) (i32.const 4))))
                (else (local.set $pc (i32.add (local.get $pc) (i32.load (i32.add (i32.const 32768) (local.get $pc)))))))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 20))   ;; prtc
            (then
              (local.set $sp (i32.sub (local.get $sp) (i32.const 1)))
              (call $putc (call $sget (local.get $sp)))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 21))   ;; prts
            (then
              (local.set $sp (i32.sub (local.get $sp) (i32.const 1)))
              (local.set $t (i32.add (i32.const 2048) (i32.shl (call $sget (local.get $sp)) (i32.const 3))))
              (call $put_str (i32.load (local.get $t)) (i32.load (i32.add (local.get $t) (i32.const 4))))
              (br $next)))
          (if (i32.eq (local.get $op) (i32.const 22))   ;; prti
            (then
              (local.set $sp (i32.sub (local.get $sp) (i32.const 1)))
              (call $put_int (call $sget (local.get $sp)))
              (br $next)))
          (br $done))   ;; halt
        (br $vm))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $name i32) (local $nlen i32) (local $i i32)
    (local $data_size i32) (local $n_strings i32) (local $ls i32) (local $le i32) (local $next i32)
    (local $c i32) (local $start i32) (local $offset i32) (local $op i32) (local $ws i32) (local $tlen i32)
    ;; the file name: argv[1] or rsc/input.txt
    (local.set $name (i32.const 256))
    (local.set $nlen (i32.const 13))
    (drop (call $args_sizes_get (i32.const 16) (i32.const 20)))
    (if (i32.ge_u (i32.load (i32.const 16)) (i32.const 2))
      (then
        (drop (call $args_get (i32.const 512) (i32.const 576)))
        (local.set $name (i32.load (i32.const 516)))
        (local.set $nlen (i32.const 0))
        (loop $len
          (if (i32.load8_u (i32.add (local.get $name) (local.get $nlen)))
            (then (local.set $nlen (i32.add (local.get $nlen) (i32.const 1))) (br $len))))))
    ;; open it relative to the preopened directory (fd 3) and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $name) (local.get $nlen) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then
        (call $put_str (i32.const 300) (i32.const 11))
        (call $fail (local.get $name) (local.get $nlen))
        (return)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (i32.const 131072) (local.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 393216) (local.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $tlen (i32.add (local.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))
    (global.set $te (i32.add (i32.const 131072) (local.get $tlen)))
    (global.set $pp (i32.const 131072))
    (if (i32.eqz (local.get $tlen)) (then (call $fail (i32.const 340) (i32.const 0)) (return)))

    ;; header: Datasize: N Strings: M
    (local.set $data_size (call $read_int))
    (local.set $n_strings (call $read_int))
    (block $eol
      (loop $skip_line
        (br_if $eol (i32.ge_u (global.get $pp) (global.get $te)))
        (local.set $c (i32.load8_u (global.get $pp)))
        (global.set $pp (i32.add (global.get $pp) (i32.const 1)))
        (br_if $eol (i32.eq (local.get $c) (i32.const 10)))
        (br $skip_line)))

    ;; string constants, one quoted line each, with \n and \\ decoded
    (local.set $i (i32.const 0))
    (block $strings_done
      (loop $strings
        (br_if $strings_done (i32.ge_u (local.get $i) (local.get $n_strings)))
        (local.set $ls (global.get $pp))
        (local.set $le (local.get $ls))
        (block $found
          (loop $find
            (br_if $found (i32.ge_u (local.get $le) (global.get $te)))
            (br_if $found (i32.eq (i32.load8_u (local.get $le)) (i32.const 10)))
            (local.set $le (i32.add (local.get $le) (i32.const 1)))
            (br $find)))
        (local.set $next (local.get $le))
        (if (i32.lt_u (local.get $next) (global.get $te)) (then (local.set $next (i32.add (local.get $next) (i32.const 1)))))
        ;; trim trailing whitespace, then the closing quote
        (block $t1
          (loop $trim
            (br_if $t1 (i32.le_u (local.get $le) (local.get $ls)))
            (local.set $c (i32.load8_u (i32.sub (local.get $le) (i32.const 1))))
            (br_if $t1 (i32.and (i32.ne (local.get $c) (i32.const 13)) (i32.and (i32.ne (local.get $c) (i32.const 32)) (i32.ne (local.get $c) (i32.const 9)))))
            (local.set $le (i32.sub (local.get $le) (i32.const 1)))
            (br $trim)))
        (if (i32.and (i32.gt_u (local.get $le) (local.get $ls))
                     (i32.eq (i32.load8_u (i32.sub (local.get $le) (i32.const 1))) (i32.const 34)))
          (then (local.set $le (i32.sub (local.get $le) (i32.const 1)))))
        ;; skip leading whitespace and the opening quote
        (block $t2
          (loop $lead
            (br_if $t2 (i32.ge_u (local.get $ls) (local.get $le)))
            (local.set $c (i32.load8_u (local.get $ls)))
            (br_if $t2 (i32.and (i32.ne (local.get $c) (i32.const 32)) (i32.ne (local.get $c) (i32.const 9))))
            (local.set $ls (i32.add (local.get $ls) (i32.const 1)))
            (br $lead)))
        (if (i32.and (i32.lt_u (local.get $ls) (local.get $le))
                     (i32.eq (i32.load8_u (local.get $ls)) (i32.const 34)))
          (then (local.set $ls (i32.add (local.get $ls) (i32.const 1)))))
        ;; decode into the string area
        (local.set $start (global.get $sd))
        (block $dec_done
          (loop $dec
            (br_if $dec_done (i32.ge_u (local.get $ls) (local.get $le)))
            (local.set $c (i32.load8_u (local.get $ls)))
            (if (i32.and (i32.eq (local.get $c) (i32.const 92)) (i32.lt_u (i32.add (local.get $ls) (i32.const 1)) (local.get $le)))
              (then
                (if (i32.eq (i32.load8_u (i32.add (local.get $ls) (i32.const 1))) (i32.const 110))
                  (then
                    (i32.store8 (global.get $sd) (i32.const 10))
                    (global.set $sd (i32.add (global.get $sd) (i32.const 1)))
                    (local.set $ls (i32.add (local.get $ls) (i32.const 2))))
                  (else
                    (if (i32.eq (i32.load8_u (i32.add (local.get $ls) (i32.const 1))) (i32.const 92))
                      (then
                        (i32.store8 (global.get $sd) (i32.const 92))
                        (global.set $sd (i32.add (global.get $sd) (i32.const 1)))
                        (local.set $ls (i32.add (local.get $ls) (i32.const 2))))
                      (else (local.set $ls (i32.add (local.get $ls) (i32.const 1))))))))
              (else
                (i32.store8 (global.get $sd) (local.get $c))
                (global.set $sd (i32.add (global.get $sd) (i32.const 1)))
                (local.set $ls (i32.add (local.get $ls) (i32.const 1)))))
            (br $dec)))
        (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 3))) (local.get $start))
        (i32.store (i32.add (i32.const 2052) (i32.shl (local.get $i) (i32.const 3))) (i32.sub (global.get $sd) (local.get $start)))
        (global.set $pp (local.get $next))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $strings)))

    ;; instructions: offset, mnemonic, optional operands
    (block $code_done
      (loop $instrs
        ;; skip whitespace, including line ends
        (block $ws_done
          (loop $ws
            (br_if $ws_done (i32.ge_u (global.get $pp) (global.get $te)))
            (br_if $ws_done (i32.gt_u (i32.load8_u (global.get $pp)) (i32.const 32)))
            (global.set $pp (i32.add (global.get $pp) (i32.const 1)))
            (br $ws)))
        (br_if $code_done (i32.ge_u (global.get $pp) (global.get $te)))
        (local.set $offset (call $read_int))
        (block $sp_done
          (loop $sp
            (br_if $sp_done (i32.ge_u (global.get $pp) (global.get $te)))
            (local.set $c (i32.load8_u (global.get $pp)))
            (br_if $sp_done (i32.and (i32.ne (local.get $c) (i32.const 32)) (i32.ne (local.get $c) (i32.const 9))))
            (global.set $pp (i32.add (global.get $pp) (i32.const 1)))
            (br $sp)))
        (local.set $ws (global.get $pp))
        (block $word_done
          (loop $word
            (br_if $word_done (i32.ge_u (global.get $pp) (global.get $te)))
            (local.set $c (i32.load8_u (global.get $pp)))
            (br_if $word_done (i32.lt_u (local.get $c) (i32.const 97)))
            (br_if $word_done (i32.gt_u (local.get $c) (i32.const 122)))
            (global.set $pp (i32.add (global.get $pp) (i32.const 1)))
            (br $word)))
        (local.set $op (call $find_op (local.get $ws) (i32.sub (global.get $pp) (local.get $ws))))
        (if (i32.lt_s (local.get $op) (i32.const 0))
          (then (call $fail (i32.const 340) (i32.const 20)) (return)))
        (i32.store8 (global.get $cp) (local.get $op))
        (global.set $cp (i32.add (global.get $cp) (i32.const 1)))
        (if (i32.or (i32.eq (local.get $op) (i32.const 18)) (i32.eq (local.get $op) (i32.const 19)))
          (then
            (drop (call $read_int))   ;; the relative distance in (n); the absolute address follows
            (call $emit_word (i32.sub (call $read_int) (i32.add (local.get $offset) (i32.const 1))))))
        (if (i32.or (i32.eq (local.get $op) (i32.const 2))
                    (i32.or (i32.eqz (local.get $op)) (i32.eq (local.get $op) (i32.const 1))))
          (then (call $emit_word (call $read_int))))
        (br $instrs)))

    (call $run_vm (local.get $data_size))
    (call $flush))
)
