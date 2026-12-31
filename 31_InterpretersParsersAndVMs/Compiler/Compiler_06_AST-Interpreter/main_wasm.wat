;; Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads the AST from the file named by the first argument, else from
;; rsc/input.txt in the preopened directory ".": wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
;; String literals are not deduplicated in the string pool (the output does not depend on it).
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
  (import "wasi_snapshot_preview1" "proc_exit"
    (func $proc_exit (param i32)))

  ;; Memory layout:
  ;;   0x0000 iovec (8) and results      0x0040 "rsc/input.txt"        0x0200 argv pointers   0x0300 argv text
  ;;   0x0800 node names, 16-byte slots: a length byte, then the name, in node type order
  ;;   0x1000..0x3FFF output buffer      0x4000..0xBFFF the AST text (32 KB)
  ;;   0xC000.. nodes, 16 bytes each: type, left, right, value (node 0 is the null node)
  ;;   0x1C000 string pool entries (ptr, len), 8 bytes each     0x1D000 string text
  ;;   0x1F000 variable names (ptr, len), 8 bytes each          0x1F800 variable values (i32)
  (memory (export "memory") 3)
  (data (i32.const 0x40) "rsc/input.txt")
  (data (i32.const 0x800) "\0aIdentifier")
  (data (i32.const 0x810) "\06String")
  (data (i32.const 0x820) "\07Integer")
  (data (i32.const 0x830) "\08Sequence")
  (data (i32.const 0x840) "\02If")
  (data (i32.const 0x850) "\04Prtc")
  (data (i32.const 0x860) "\04Prts")
  (data (i32.const 0x870) "\04Prti")
  (data (i32.const 0x880) "\05While")
  (data (i32.const 0x890) "\06Assign")
  (data (i32.const 0x8a0) "\06Negate")
  (data (i32.const 0x8b0) "\03Not")
  (data (i32.const 0x8c0) "\08Multiply")
  (data (i32.const 0x8d0) "\06Divide")
  (data (i32.const 0x8e0) "\03Mod")
  (data (i32.const 0x8f0) "\03Add")
  (data (i32.const 0x900) "\08Subtract")
  (data (i32.const 0x910) "\04Less")
  (data (i32.const 0x920) "\09LessEqual")
  (data (i32.const 0x930) "\07Greater")
  (data (i32.const 0x940) "\0cGreaterEqual")
  (data (i32.const 0x950) "\05Equal")
  (data (i32.const 0x960) "\08NotEqual")
  (data (i32.const 0x970) "\03And")
  (data (i32.const 0x980) "\02Or")
  (data (i32.const 0x990) "error: Can't open the input\0a")

  (global $out (mut i32) (i32.const 0x1000))
  (global $text i32 (i32.const 0x4000))
  (global $tend (mut i32) (i32.const 0x4000))
  (global $pos (mut i32) (i32.const 0x4000))
  (global $nnodes (mut i32) (i32.const 0))
  (global $nstr (mut i32) (i32.const 0))
  (global $strheap (mut i32) (i32.const 0x1D000))
  (global $nvars (mut i32) (i32.const 0))

  (func $flush
    (i32.store (i32.const 0) (i32.const 0x1000))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 0x1000)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 0x1000)))

  (func $putc (param $c i32)
    (if (i32.ge_u (global.get $out) (i32.const 0x3F00)) (then (call $flush)))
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

  (func $put_int (param $n i32)
    (if (i32.lt_s (local.get $n) (i32.const 0))
      (then (call $putc (i32.const 45)) (local.set $n (i32.sub (i32.const 0) (local.get $n)))))
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $fail
    (call $put_str (i32.const 0x990) (i32.const 28))
    (call $flush)
    (call $proc_exit (i32.const 1)))

  ;; 1 when the n bytes at a and at b are equal
  (func $memeq (param $a i32) (param $b i32) (param $n i32) (result i32)
    (block $no
      (loop $next
        (br_if $no (i32.eqz (local.get $n)))
        (br_if $no (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))
      (unreachable))
    ;; reached through $no only when a byte differed or n hit zero: decide by n
    (i32.eqz (local.get $n)))

  ;; index of the node type named by the len bytes at p (-1 if unknown)
  (func $get_enum_value (param $p i32) (param $len i32) (result i32)
    (local $i i32) (local $slot i32)
    (loop $next
      (local.set $slot (i32.add (i32.const 0x800) (i32.mul (local.get $i) (i32.const 16))))
      (if (i32.eq (i32.load8_u (local.get $slot)) (local.get $len))
        (then (if (call $memeq (i32.add (local.get $slot) (i32.const 1)) (local.get $p) (local.get $len))
          (then (return (local.get $i))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 25))))
    (i32.const -1))

  (func $make_node (param $ty i32) (param $l i32) (param $r i32) (param $v i32) (result i32)
    (local $a i32)
    (global.set $nnodes (i32.add (global.get $nnodes) (i32.const 1)))
    (local.set $a (i32.add (i32.const 0xC000) (i32.shl (global.get $nnodes) (i32.const 4))))
    (i32.store (local.get $a) (local.get $ty))
    (i32.store offset=4 (local.get $a) (local.get $l))
    (i32.store offset=8 (local.get $a) (local.get $r))
    (i32.store offset=12 (local.get $a) (local.get $v))
    (global.get $nnodes))

  ;; the quoted literal at p (len bytes with the quotes): decode \n and \\ into the string heap, return its pool index
  (func $fetch_string_offset (param $p i32) (param $len i32) (result i32)
    (local $i i32) (local $c i32) (local $d i32) (local $start i32) (local $e i32)
    (local.set $start (global.get $strheap))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (i32.sub (local.get $len) (i32.const 1))))
        (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $d (i32.load8_u (i32.add (i32.add (local.get $p) (local.get $i)) (i32.const 1))))
        (if (i32.and (i32.eq (local.get $c) (i32.const 92))
              (i32.lt_s (i32.add (local.get $i) (i32.const 2)) (local.get $len)))
          (then
            (if (i32.eq (local.get $d) (i32.const 110))
              (then
                (i32.store8 (global.get $strheap) (i32.const 10))
                (global.set $strheap (i32.add (global.get $strheap) (i32.const 1)))
                (local.set $i (i32.add (local.get $i) (i32.const 2)))
                (br $next)))
            (if (i32.eq (local.get $d) (i32.const 92))
              (then
                (i32.store8 (global.get $strheap) (i32.const 92))
                (global.set $strheap (i32.add (global.get $strheap) (i32.const 1)))
                (local.set $i (i32.add (local.get $i) (i32.const 2)))
                (br $next)))))
        (i32.store8 (global.get $strheap) (local.get $c))
        (global.set $strheap (i32.add (global.get $strheap) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.set $e (i32.add (i32.const 0x1C000) (i32.shl (global.get $nstr) (i32.const 3))))
    (i32.store (local.get $e) (local.get $start))
    (i32.store offset=4 (local.get $e) (i32.sub (global.get $strheap) (local.get $start)))
    (global.set $nstr (i32.add (global.get $nstr) (i32.const 1)))
    (i32.sub (global.get $nstr) (i32.const 1)))

  ;; index of the variable named by the len bytes at p, adding it (value 0) when new
  (func $fetch_var_offset (param $p i32) (param $len i32) (result i32)
    (local $i i32) (local $e i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $nvars)))
        (local.set $e (i32.add (i32.const 0x1F000) (i32.shl (local.get $i) (i32.const 3))))
        (if (i32.eq (i32.load offset=4 (local.get $e)) (local.get $len))
          (then (if (call $memeq (i32.load (local.get $e)) (local.get $p) (local.get $len))
            (then (return (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.set $e (i32.add (i32.const 0x1F000) (i32.shl (global.get $nvars) (i32.const 3))))
    (i32.store (local.get $e) (local.get $p))
    (i32.store offset=4 (local.get $e) (local.get $len))
    (i32.store (i32.add (i32.const 0x1F800) (i32.shl (global.get $nvars) (i32.const 2))) (i32.const 0))
    (global.set $nvars (i32.add (global.get $nvars) (i32.const 1)))
    (i32.sub (global.get $nvars) (i32.const 1)))

  (func $parse_int (param $p i32) (param $e i32) (result i32)
    (local $v i32) (local $neg i32) (local $c i32)
    (if (i32.eq (i32.load8_u (local.get $p)) (i32.const 45))
      (then (local.set $neg (i32.const 1)) (local.set $p (i32.add (local.get $p) (i32.const 1)))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (local.set $c (i32.load8_u (local.get $p)))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next)))
    (if (result i32) (local.get $neg)
      (then (i32.sub (i32.const 0) (local.get $v)))
      (else (local.get $v))))

  (func $load_ast (result i32)
    (local $ls i32) (local $le i32) (local $te i32) (local $p i32) (local $ty i32) (local $l i32) (local $r i32)
    (if (i32.ge_u (global.get $pos) (global.get $tend)) (then (return (i32.const 0))))
    (local.set $ls (global.get $pos))
    ;; the line ends at a newline or at the end of the text
    (local.set $le (local.get $ls))
    (block $eol
      (loop $scan
        (br_if $eol (i32.ge_u (local.get $le) (global.get $tend)))
        (br_if $eol (i32.eq (i32.load8_u (local.get $le)) (i32.const 10)))
        (local.set $le (i32.add (local.get $le) (i32.const 1)))
        (br $scan)))
    (global.set $pos (i32.add (local.get $le) (i32.const 1)))
    ;; drop trailing blanks (and a carriage return)
    (block $trimmed
      (loop $trim
        (br_if $trimmed (i32.le_u (local.get $le) (local.get $ls)))
        (br_if $trimmed (i32.gt_u (i32.load8_u (i32.sub (local.get $le) (i32.const 1))) (i32.const 32)))
        (local.set $le (i32.sub (local.get $le) (i32.const 1)))
        (br $trim)))
    (if (i32.eq (i32.load8_u (local.get $ls)) (i32.const 59)) (then (return (i32.const 0))))
    ;; first token: up to the first blank
    (local.set $te (local.get $ls))
    (block $tok
      (loop $scan2
        (br_if $tok (i32.ge_u (local.get $te) (local.get $le)))
        (br_if $tok (i32.eq (i32.load8_u (local.get $te)) (i32.const 32)))
        (local.set $te (i32.add (local.get $te) (i32.const 1)))
        (br $scan2)))
    (local.set $ty (call $get_enum_value (local.get $ls) (i32.sub (local.get $te) (local.get $ls))))
    (if (i32.lt_s (local.get $ty) (i32.const 0)) (then (call $fail) (return (i32.const 0))))
    ;; extra data after the blanks makes a leaf
    (local.set $p (local.get $te))
    (block $skipped
      (loop $skip
        (br_if $skipped (i32.ge_u (local.get $p) (local.get $le)))
        (br_if $skipped (i32.ne (i32.load8_u (local.get $p)) (i32.const 32)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $skip)))
    (if (i32.lt_u (local.get $p) (local.get $le))
      (then
        (if (i32.eq (local.get $ty) (i32.const 0))
          (then (return (call $make_node (local.get $ty) (i32.const 0) (i32.const 0)
            (call $fetch_var_offset (local.get $p) (i32.sub (local.get $le) (local.get $p)))))))
        (if (i32.eq (local.get $ty) (i32.const 2))
          (then (return (call $make_node (local.get $ty) (i32.const 0) (i32.const 0)
            (call $parse_int (local.get $p) (local.get $le))))))
        (return (call $make_node (local.get $ty) (i32.const 0) (i32.const 0)
          (call $fetch_string_offset (local.get $p) (i32.sub (local.get $le) (local.get $p)))))))
    (local.set $l (call $load_ast))
    (local.set $r (call $load_ast))
    (call $make_node (local.get $ty) (local.get $l) (local.get $r) (i32.const 0)))

  (func $interp (param $x i32) (result i32)
    (local $a i32) (local $ty i32) (local $l i32) (local $r i32) (local $v i32) (local $t i32)
    (if (i32.eqz (local.get $x)) (then (return (i32.const 0))))
    (local.set $a (i32.add (i32.const 0xC000) (i32.shl (local.get $x) (i32.const 4))))
    (local.set $ty (i32.load (local.get $a)))
    (local.set $l (i32.load offset=4 (local.get $a)))
    (local.set $r (i32.load offset=8 (local.get $a)))
    (local.set $v (i32.load offset=12 (local.get $a)))
    ;; Integer, Identifier, String
    (if (i32.eq (local.get $ty) (i32.const 2)) (then (return (local.get $v))))
    (if (i32.eq (local.get $ty) (i32.const 0))
      (then (return (i32.load (i32.add (i32.const 0x1F800) (i32.shl (local.get $v) (i32.const 2)))))))
    (if (i32.eq (local.get $ty) (i32.const 1)) (then (return (local.get $v))))
    ;; Assign
    (if (i32.eq (local.get $ty) (i32.const 9))
      (then
        (local.set $t (call $interp (local.get $r)))
        (i32.store
          (i32.add (i32.const 0x1F800)
            (i32.shl (i32.load offset=12 (i32.add (i32.const 0xC000) (i32.shl (local.get $l) (i32.const 4)))) (i32.const 2)))
          (local.get $t))
        (return (local.get $t))))
    ;; And, Or (short circuit)
    (if (i32.eq (local.get $ty) (i32.const 23))
      (then
        (if (i32.eqz (call $interp (local.get $l))) (then (return (i32.const 0))))
        (return (i32.ne (call $interp (local.get $r)) (i32.const 0)))))
    (if (i32.eq (local.get $ty) (i32.const 24))
      (then
        (if (i32.ne (call $interp (local.get $l)) (i32.const 0)) (then (return (i32.const 1))))
        (return (i32.ne (call $interp (local.get $r)) (i32.const 0)))))
    ;; Negate, Not
    (if (i32.eq (local.get $ty) (i32.const 10))
      (then (return (i32.sub (i32.const 0) (call $interp (local.get $l))))))
    (if (i32.eq (local.get $ty) (i32.const 11))
      (then (return (i32.eqz (call $interp (local.get $l))))))
    ;; If: right holds the then and else branches
    (if (i32.eq (local.get $ty) (i32.const 4))
      (then
        (if (call $interp (local.get $l))
          (then (drop (call $interp (i32.load offset=4 (i32.add (i32.const 0xC000) (i32.shl (local.get $r) (i32.const 4)))))))
          (else (drop (call $interp (i32.load offset=8 (i32.add (i32.const 0xC000) (i32.shl (local.get $r) (i32.const 4))))))))
        (return (i32.const 0))))
    ;; While
    (if (i32.eq (local.get $ty) (i32.const 8))
      (then
        (block $done
          (loop $again
            (br_if $done (i32.eqz (call $interp (local.get $l))))
            (drop (call $interp (local.get $r)))
            (br $again)))
        (return (i32.const 0))))
    ;; Prtc, Prti, Prts
    (if (i32.eq (local.get $ty) (i32.const 5))
      (then (call $putc (call $interp (local.get $l))) (return (i32.const 0))))
    (if (i32.eq (local.get $ty) (i32.const 7))
      (then (call $put_int (call $interp (local.get $l))) (return (i32.const 0))))
    (if (i32.eq (local.get $ty) (i32.const 6))
      (then
        (local.set $t (i32.add (i32.const 0x1C000) (i32.shl (call $interp (local.get $l)) (i32.const 3))))
        (call $put_str (i32.load (local.get $t)) (i32.load offset=4 (local.get $t)))
        (return (i32.const 0))))
    ;; Sequence
    (if (i32.eq (local.get $ty) (i32.const 3))
      (then
        (drop (call $interp (local.get $l)))
        (drop (call $interp (local.get $r)))
        (return (i32.const 0))))
    ;; binary operators
    (local.set $l (call $interp (local.get $l)))
    (local.set $r (call $interp (local.get $r)))
    (if (i32.eq (local.get $ty) (i32.const 12)) (then (return (i32.mul (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 13)) (then (return (i32.div_s (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 14)) (then (return (i32.rem_s (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 15)) (then (return (i32.add (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 16)) (then (return (i32.sub (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 17)) (then (return (i32.lt_s (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 18)) (then (return (i32.le_s (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 19)) (then (return (i32.gt_s (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 20)) (then (return (i32.ge_s (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 21)) (then (return (i32.eq (local.get $l) (local.get $r)))))
    (if (i32.eq (local.get $ty) (i32.const 22)) (then (return (i32.ne (local.get $l) (local.get $r)))))
    (call $fail)
    (i32.const 0))

  ;; read the file whose name is the len bytes at p into the text area; 1 on success
  (func $read_file (param $p i32) (param $len i32) (result i32)
    (local $fd i32) (local $n i32)
    (if (call $path_open (i32.const 3) (i32.const 0) (local.get $p) (local.get $len)
          (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 16))
      (then (return (i32.const 0))))
    (local.set $fd (i32.load (i32.const 16)))
    (block $done
      (loop $more
        (i32.store (i32.const 0) (global.get $tend))
        (i32.store (i32.const 4) (i32.sub (i32.const 0xC000) (global.get $tend)))
        (br_if $done (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $done (i32.eqz (local.get $n)))
        (global.set $tend (i32.add (global.get $tend) (local.get $n)))
        (br $more)))
    (drop (call $fd_close (local.get $fd)))
    (i32.const 1))

  (func $main (export "_start")
    (local $p i32) (local $n i32)
    ;; the first argument after the program name, else rsc/input.txt
    (local.set $p (i32.const 0x40))
    (local.set $n (i32.const 13))
    (drop (call $args_sizes_get (i32.const 24) (i32.const 28)))
    (if (i32.gt_u (i32.load (i32.const 24)) (i32.const 1))
      (then
        (drop (call $args_get (i32.const 0x200) (i32.const 0x300)))
        (local.set $p (i32.load (i32.const 0x204)))
        (local.set $n (i32.const 0))
        (block $end
          (loop $len
            (br_if $end (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $n)))))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))
            (br $len)))))
    (if (i32.eqz (call $read_file (local.get $p) (local.get $n)))
      (then (call $fail) (return)))
    (drop (call $interp (call $load_ast)))
    (call $flush))
)
