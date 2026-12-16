;; Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Every token of the test expression is one character, so a token is a byte. The stack and the output queue are
;; byte arrays; each step of the table is a 32-byte record (token, action number, note number, output length,
;; stack length, a copy of the stack), and the text is built from the records when the table is printed.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the infix text (29 bytes)
  ;;   1500..   length tables: actions (5), notes (3), headers (5)
  ;;   1600..   output queue bytes      1650.. operator stack bytes     1700.. column widths (5 x i32)
  ;;   2048..   strings, 32 bytes apart: actions 0-4, notes 0-2, headers 0-4, then the two sentence parts
  ;;   3000..   the step records        8192.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  (global $n_out (mut i32) (i32.const 0))
  (global $n_stack (mut i32) (i32.const 0))
  (global $n_rows (mut i32) (i32.const 0))

  (data (i32.const 1024) "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3")
  (data (i32.const 1500) "\14\16\08\13\0b")          ;; action lengths: 20 22 8 19 11
  (data (i32.const 1510) "\00\1c\15")                ;; note lengths: 0 28 21
  (data (i32.const 1520) "\05\06\0a\08\05")          ;; header lengths: 5 6 10 8 5
  (data (i32.const 2048) "Add number to output")
  (data (i32.const 2080) "Push op token to stack")
  (data (i32.const 2112) "(Pop op)")
  (data (i32.const 2144) "(Pop & discard \22(\22)")
  (data (i32.const 2176) "Discard \22)\22")
  (data (i32.const 2240) "Pop ops from stack to output")
  (data (i32.const 2272) "Drain stack to output")
  (data (i32.const 2304) "TOKEN")
  (data (i32.const 2336) "ACTION")
  (data (i32.const 2368) "RPN OUTPUT")
  (data (i32.const 2400) "OP STACK")
  (data (i32.const 2432) "NOTES")
  (data (i32.const 2464) "For infix expression: '")
  (data (i32.const 2496) " The final output RPN is: '")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; n bytes at p, separated by spaces (the output queue or a stack copy)
  (func $put_list (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $putc (i32.const 32))))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; printed length of a list of n one-byte items
  (func $list_len (param $n i32) (result i32)
    (if (result i32) (i32.eqz (local.get $n))
      (then (i32.const 0))
      (else (i32.sub (i32.shl (local.get $n) (i32.const 1)) (i32.const 1)))))

  ;; ---- the algorithm ----
  ;; precedence of a token; -1 for a number
  (func $prec (param $c i32) (result i32)
    (if (i32.eq (local.get $c) (i32.const 94)) (then (return (i32.const 4))))                       ;; ^
    (if (i32.or (i32.eq (local.get $c) (i32.const 42)) (i32.eq (local.get $c) (i32.const 47)))
      (then (return (i32.const 3))))                                                                ;; * /
    (if (i32.or (i32.eq (local.get $c) (i32.const 43)) (i32.eq (local.get $c) (i32.const 45)))
      (then (return (i32.const 2))))                                                                ;; + -
    (if (i32.eq (local.get $c) (i32.const 40)) (then (return (i32.const 9))))                       ;; (
    (if (i32.eq (local.get $c) (i32.const 41)) (then (return (i32.const 0))))                       ;; )
    (i32.const -1))

  ;; record one step of the table
  (func $row (param $v i32) (param $act i32) (param $note i32) (local $r i32) (local $i i32)
    (local.set $r (i32.add (i32.const 3000) (i32.shl (global.get $n_rows) (i32.const 5))))
    (i32.store8 (local.get $r) (local.get $v))
    (i32.store8 (i32.add (local.get $r) (i32.const 1)) (local.get $act))
    (i32.store8 (i32.add (local.get $r) (i32.const 2)) (local.get $note))
    (i32.store8 (i32.add (local.get $r) (i32.const 3)) (global.get $n_out))
    (i32.store8 (i32.add (local.get $r) (i32.const 4)) (global.get $n_stack))
    (block $done
      (loop $copy
        (br_if $done (i32.ge_u (local.get $i) (global.get $n_stack)))
        (i32.store8 (i32.add (i32.add (local.get $r) (i32.const 5)) (local.get $i))
          (i32.load8_u (i32.add (i32.const 1650) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $copy)))
    (global.set $n_rows (i32.add (global.get $n_rows) (i32.const 1))))

  (func $push_out (param $c i32)
    (i32.store8 (i32.add (i32.const 1600) (global.get $n_out)) (local.get $c))
    (global.set $n_out (i32.add (global.get $n_out) (i32.const 1))))

  (func $push_stack (param $c i32)
    (i32.store8 (i32.add (i32.const 1650) (global.get $n_stack)) (local.get $c))
    (global.set $n_stack (i32.add (global.get $n_stack) (i32.const 1))))

  (func $shunting
    (local $i i32) (local $c i32) (local $p1 i32) (local $p2 i32) (local $t2 i32)
    (local $right i32) (local $v i32) (local $note i32)
    (block $end
      (loop $tokens
        (br_if $end (i32.ge_u (local.get $i) (i32.const 29)))
        (local.set $c (i32.load8_u (i32.add (i32.const 1024) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (if (i32.eq (local.get $c) (i32.const 32)) (then (br $tokens)))
        (local.set $p1 (call $prec (local.get $c)))
        (if (i32.lt_s (local.get $p1) (i32.const 0))
          (then
            (call $push_out (local.get $c))
            (call $row (local.get $c) (i32.const 0) (i32.const 0))
            (br $tokens)))
        (local.set $right (i32.eq (local.get $c) (i32.const 94)))
        (local.set $v (local.get $c))
        (local.set $note (i32.const 1))
        (block $stop
          (loop $pops
            (br_if $stop (i32.eqz (global.get $n_stack)))
            (local.set $t2 (i32.load8_u (i32.add (i32.const 1650) (i32.sub (global.get $n_stack) (i32.const 1)))))
            (local.set $p2 (call $prec (local.get $t2)))
            ;; stop unless (left && p1 <= p2) || (right && p1 < p2)
            (br_if $stop (i32.eqz (i32.or
              (i32.and (i32.eqz (local.get $right)) (i32.le_s (local.get $p1) (local.get $p2)))
              (i32.and (local.get $right) (i32.lt_s (local.get $p1) (local.get $p2))))))
            (br_if $stop (i32.and (i32.ne (local.get $c) (i32.const 41)) (i32.eq (local.get $t2) (i32.const 40))))
            (global.set $n_stack (i32.sub (global.get $n_stack) (i32.const 1)))
            (if (i32.ne (local.get $t2) (i32.const 40))
              (then
                (call $push_out (local.get $t2))
                (call $row (local.get $v) (i32.const 2) (local.get $note))
                (local.set $v (i32.const 0))
                (local.set $note (i32.const 0))
                (br $pops))
              (else
                (call $row (local.get $v) (i32.const 3) (local.get $note))
                (br $stop)))))
        (if (i32.ne (local.get $c) (i32.const 41))
          (then
            (call $push_stack (local.get $c))
            (call $row (local.get $v) (i32.const 1) (i32.const 0)))
          (else
            (call $row (local.get $v) (i32.const 4) (i32.const 0))))
        (br $tokens)))
    ;; drain the stack
    (local.set $note (i32.const 2))
    (block $drained
      (loop $drain
        (br_if $drained (i32.eqz (global.get $n_stack)))
        (global.set $n_stack (i32.sub (global.get $n_stack) (i32.const 1)))
        (call $push_out (i32.load8_u (i32.add (i32.const 1650) (global.get $n_stack))))
        (call $row (i32.const 0) (i32.const 2) (local.get $note))
        (local.set $note (i32.const 0))
        (br $drain))))

  ;; ---- the table ----
  (func $rec (param $r i32) (result i32)
    (i32.add (i32.const 3000) (i32.shl (local.get $r) (i32.const 5))))

  ;; printed length of column $col of record $r
  (func $cell_len (param $r i32) (param $col i32) (result i32)
    (local.set $r (call $rec (local.get $r)))
    (if (i32.eq (local.get $col) (i32.const 0))
      (then (return (i32.ne (i32.load8_u (local.get $r)) (i32.const 0)))))
    (if (i32.eq (local.get $col) (i32.const 1))
      (then (return (i32.load8_u (i32.add (i32.const 1500) (i32.load8_u (i32.add (local.get $r) (i32.const 1))))))))
    (if (i32.eq (local.get $col) (i32.const 2))
      (then (return (call $list_len (i32.load8_u (i32.add (local.get $r) (i32.const 3)))))))
    (if (i32.eq (local.get $col) (i32.const 3))
      (then (return (call $list_len (i32.load8_u (i32.add (local.get $r) (i32.const 4)))))))
    (i32.load8_u (i32.add (i32.const 1510) (i32.load8_u (i32.add (local.get $r) (i32.const 2))))))

  (func $print_cell (param $r i32) (param $col i32)
    (local.set $r (call $rec (local.get $r)))
    (if (i32.eq (local.get $col) (i32.const 0))
      (then
        (if (i32.ne (i32.load8_u (local.get $r)) (i32.const 0))
          (then (call $putc (i32.load8_u (local.get $r)))))
        (return)))
    (if (i32.eq (local.get $col) (i32.const 1))
      (then
        (call $put_mem
          (i32.add (i32.const 2048) (i32.shl (i32.load8_u (i32.add (local.get $r) (i32.const 1))) (i32.const 5)))
          (i32.load8_u (i32.add (i32.const 1500) (i32.load8_u (i32.add (local.get $r) (i32.const 1))))))
        (return)))
    (if (i32.eq (local.get $col) (i32.const 2))
      (then
        (call $put_list (i32.const 1600) (i32.load8_u (i32.add (local.get $r) (i32.const 3))))
        (return)))
    (if (i32.eq (local.get $col) (i32.const 3))
      (then
        (call $put_list (i32.add (local.get $r) (i32.const 5)) (i32.load8_u (i32.add (local.get $r) (i32.const 4))))
        (return)))
    (call $put_mem
      (i32.add (i32.const 2048) (i32.shl (i32.add (i32.const 5) (i32.load8_u (i32.add (local.get $r) (i32.const 2)))) (i32.const 5)))
      (i32.load8_u (i32.add (i32.const 1510) (i32.load8_u (i32.add (local.get $r) (i32.const 2)))))))

  (func $max_width (param $col i32) (local $r i32) (local $w i32) (local $l i32)
    (local.set $w (i32.load8_u (i32.add (i32.const 1520) (local.get $col))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $r) (global.get $n_rows)))
        (local.set $l (call $cell_len (local.get $r) (local.get $col)))
        (if (i32.gt_u (local.get $l) (local.get $w)) (then (local.set $w (local.get $l))))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $next)))
    (i32.store (i32.add (i32.const 1700) (i32.shl (local.get $col) (i32.const 2))) (local.get $w)))

  (func $width (param $col i32) (result i32)
    (i32.load (i32.add (i32.const 1700) (i32.shl (local.get $col) (i32.const 2)))))

  (func $_start (export "_start") (local $col i32) (local $r i32) (local $pad i32) (local $hl i32)
    (call $put_mem (i32.const 2464) (i32.const 23))
    (call $put_mem (i32.const 1024) (i32.const 29))
    (call $putc (i32.const 39)) (call $putc (i32.const 10)) (call $putc (i32.const 10))

    (call $shunting)

    (block $w (loop $wl
      (br_if $w (i32.ge_u (local.get $col) (i32.const 5)))
      (call $max_width (local.get $col))
      (local.set $col (i32.add (local.get $col) (i32.const 1)))
      (br $wl)))

    ;; the header, centred
    (local.set $col (i32.const 0))
    (block $h (loop $hl_loop
      (br_if $h (i32.ge_u (local.get $col) (i32.const 5)))
      (if (i32.gt_u (local.get $col) (i32.const 0)) (then (call $putc (i32.const 32))))
      (local.set $hl (i32.load8_u (i32.add (i32.const 1520) (local.get $col))))
      (local.set $pad (i32.sub (call $width (local.get $col)) (local.get $hl)))
      (call $spaces (i32.shr_u (local.get $pad) (i32.const 1)))
      (call $put_mem (i32.add (i32.const 2304) (i32.shl (local.get $col) (i32.const 5))) (local.get $hl))
      (call $spaces (i32.sub (local.get $pad) (i32.shr_u (local.get $pad) (i32.const 1))))
      (local.set $col (i32.add (local.get $col) (i32.const 1)))
      (br $hl_loop)))
    (call $putc (i32.const 10))

    ;; the rows, left aligned
    (block $rows (loop $rl
      (br_if $rows (i32.ge_u (local.get $r) (global.get $n_rows)))
      (local.set $col (i32.const 0))
      (block $c (loop $cl
        (br_if $c (i32.ge_u (local.get $col) (i32.const 5)))
        (if (i32.gt_u (local.get $col) (i32.const 0)) (then (call $putc (i32.const 32))))
        (call $print_cell (local.get $r) (local.get $col))
        (call $spaces (i32.sub (call $width (local.get $col)) (call $cell_len (local.get $r) (local.get $col))))
        (local.set $col (i32.add (local.get $col) (i32.const 1)))
        (br $cl)))
      (call $putc (i32.const 10))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br $rl)))

    (call $putc (i32.const 10))
    (call $put_mem (i32.const 2496) (i32.const 27))
    (call $put_list (i32.const 1600) (global.get $n_out))
    (call $putc (i32.const 39)) (call $putc (i32.const 10))
    (call $flush))
)
