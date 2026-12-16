;; Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution); the tokenizer is written by hand instead of with a regex. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; A parsed value is a 16-byte node in an arena: list (kind 0: first child, last child), string (kind 1) or
;; number (kind 2): pointer and length of its text in the input; word 3 links to the next sibling.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64       the input text (77 bytes)
  ;;   256 288 320 352  fixed output texts (21, 21, 17, 2 bytes)
  ;;   1024     stack of open lists (i32 each)     4096..  node arena
  ;;   32768..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 32768))
  (global $heap (mut i32) (i32.const 4096))

  (data (i32.const 64) " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))")
  (data (i32.const 256) "Input S-expression: '")
  (data (i32.const 288) "'\n\nParsed to Python: ")
  (data (i32.const 320) "\n\nThen back to: '")
  (data (i32.const 352) "'\n")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $e i32)
    (local.set $e (i32.add (local.get $p) (local.get $n)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 32768))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 32768)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 32768)))

  ;; ---- character classes ----
  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
            (i32.and (i32.ge_u (local.get $c) (i32.const 9)) (i32.le_u (local.get $c) (i32.const 13)))))

  (func $is_digit (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57))))

  ;; -?\d+(\.\d+)?   for the $n bytes at $p
  (func $is_number (param $p i32) (param $n i32) (result i32)
    (local $i i32) (local $d0 i32) (local $d1 i32)
    (if (i32.and (i32.lt_s (local.get $i) (local.get $n))
                 (i32.eq (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.const 45)))
      (then (local.set $i (i32.add (local.get $i) (i32.const 1)))))
    (local.set $d0 (local.get $i))
    (block $e0
      (loop $l0
        (br_if $e0 (i32.ge_s (local.get $i) (local.get $n)))
        (br_if $e0 (i32.eqz (call $is_digit (i32.load8_u (i32.add (local.get $p) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l0)))
    (if (i32.eq (local.get $i) (local.get $d0)) (then (return (i32.const 0))))
    (if (i32.eq (local.get $i) (local.get $n)) (then (return (i32.const 1))))
    (if (i32.ne (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.const 46))
      (then (return (i32.const 0))))
    (local.set $i (i32.add (local.get $i) (i32.const 1)))
    (local.set $d1 (local.get $i))
    (block $e1
      (loop $l1
        (br_if $e1 (i32.ge_s (local.get $i) (local.get $n)))
        (br_if $e1 (i32.eqz (call $is_digit (i32.load8_u (i32.add (local.get $p) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))
    (i32.and (i32.gt_s (local.get $i) (local.get $d1)) (i32.eq (local.get $i) (local.get $n))))

  ;; ---- nodes ----
  (func $new_node (param $kind i32) (param $a i32) (param $b i32) (result i32)
    (local $p i32)
    (local.set $p (global.get $heap))
    (global.set $heap (i32.add (local.get $p) (i32.const 16)))
    (i32.store (local.get $p) (local.get $kind))
    (i32.store offset=4 (local.get $p) (local.get $a))
    (i32.store offset=8 (local.get $p) (local.get $b))
    (i32.store offset=12 (local.get $p) (i32.const 0))
    (local.get $p))

  ;; add $child at the end of the list $list
  (func $append (param $list i32) (param $child i32)
    (if (i32.eqz (i32.load offset=4 (local.get $list)))
      (then (i32.store offset=4 (local.get $list) (local.get $child)))
      (else (i32.store offset=12 (i32.load offset=8 (local.get $list)) (local.get $child))))
    (i32.store offset=8 (local.get $list) (local.get $child)))

  ;; ---- parser: returns the node of the single top-level expression ----
  (func $parse (result i32)
    (local $i i32) (local $end i32) (local $c i32) (local $close i32) (local $k i32) (local $j i32)
    (local $cur i32) (local $root i32) (local $sp i32) (local $node i32)
    (local.set $root (call $new_node (i32.const 0) (i32.const 0) (i32.const 0)))
    (local.set $cur (local.get $root))
    (local.set $i (i32.const 64))
    (local.set $end (i32.const 141))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $end)))
        (local.set $c (i32.load8_u (local.get $i)))
        ;; the closing quote of a quoted string, or -1
        (local.set $close (i32.const -1))
        (if (i32.eq (local.get $c) (i32.const 34))
          (then
            (local.set $k (i32.add (local.get $i) (i32.const 1)))
            (block $qe
              (loop $ql
                (br_if $qe (i32.ge_u (local.get $k) (local.get $end)))
                (if (i32.eq (i32.load8_u (local.get $k)) (i32.const 34))
                  (then (local.set $close (local.get $k)) (br $qe)))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $ql)))))
        (if (call $is_space (local.get $c))
          (then (local.set $i (i32.add (local.get $i) (i32.const 1))))
          (else (if (i32.eq (local.get $c) (i32.const 40))
            (then
              (local.set $node (call $new_node (i32.const 0) (i32.const 0) (i32.const 0)))
              (call $append (local.get $cur) (local.get $node))
              (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $sp) (i32.const 2))) (local.get $cur))
              (local.set $sp (i32.add (local.get $sp) (i32.const 1)))
              (local.set $cur (local.get $node))
              (local.set $i (i32.add (local.get $i) (i32.const 1))))
            (else (if (i32.eq (local.get $c) (i32.const 41))
              (then
                (if (i32.eqz (local.get $sp)) (then unreachable)) ;; Trouble with nesting of brackets
                (local.set $sp (i32.sub (local.get $sp) (i32.const 1)))
                (local.set $cur (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $sp) (i32.const 2)))))
                (local.set $i (i32.add (local.get $i) (i32.const 1))))
              (else (if (i32.ge_s (local.get $close) (i32.const 0))
                (then
                  (call $append (local.get $cur)
                    (call $new_node (i32.const 1) (i32.add (local.get $i) (i32.const 1))
                      (i32.sub (i32.sub (local.get $close) (local.get $i)) (i32.const 1))))
                  (local.set $i (i32.add (local.get $close) (i32.const 1))))
                (else
                  (local.set $j (local.get $i))
                  (block $te
                    (loop $tl
                      (br_if $te (i32.ge_u (local.get $j) (local.get $end)))
                      (br_if $te (call $is_space (i32.load8_u (local.get $j))))
                      (br_if $te (i32.eq (i32.load8_u (local.get $j)) (i32.const 40)))
                      (br_if $te (i32.eq (i32.load8_u (local.get $j)) (i32.const 41)))
                      (local.set $j (i32.add (local.get $j) (i32.const 1)))
                      (br $tl)))
                  (if (call $is_number (local.get $i) (i32.sub (local.get $j) (local.get $i)))
                    (then
                      (call $append (local.get $cur)
                        (call $new_node (i32.const 2) (local.get $i) (i32.sub (local.get $j) (local.get $i)))))
                    (else
                      (call $append (local.get $cur)
                        (call $new_node (i32.const 1) (local.get $i) (i32.sub (local.get $j) (local.get $i))))))
                  (local.set $i (local.get $j))))))))))
        (br $next)))
    (if (local.get $sp) (then unreachable)) ;; Trouble with nesting of brackets
    (i32.load offset=4 (local.get $root)))

  ;; ---- printing ----
  ;; a number as Python prints it: trailing zeros of the fraction go, and so does an all-zero fraction
  (func $put_num (param $p i32) (param $n i32)
    (local $dot i32) (local $end i32) (local $i i32)
    (local.set $dot (i32.const -1))
    (block $e
      (loop $l
        (br_if $e (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.eq (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.const 46))
          (then (local.set $dot (local.get $i)) (br $e)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (local.set $end (local.get $n))
    (if (i32.ge_s (local.get $dot) (i32.const 0))
      (then
        (block $z
          (loop $zl
            (br_if $z (i32.le_s (local.get $end) (i32.add (local.get $dot) (i32.const 1))))
            (br_if $z (i32.ne (i32.load8_u (i32.add (local.get $p) (i32.sub (local.get $end) (i32.const 1)))) (i32.const 48)))
            (local.set $end (i32.sub (local.get $end) (i32.const 1)))
            (br $zl)))
        (if (i32.eq (local.get $end) (i32.add (local.get $dot) (i32.const 1)))
          (then (local.set $end (local.get $dot))))))
    (call $put_str (local.get $p) (local.get $end)))

  ;; true when the text holds white space or a parenthesis
  (func $has_special (param $p i32) (param $n i32) (result i32)
    (local $i i32) (local $c i32)
    (block $e
      (loop $l
        (br_if $e (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (if (i32.or (call $is_space (local.get $c))
                    (i32.or (i32.eq (local.get $c) (i32.const 40)) (i32.eq (local.get $c) (i32.const 41))))
          (then (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (i32.const 0))

  ;; the parsed list as Python prints it: strings in single quotes, numbers bare
  (func $repr (param $node i32)
    (local $kind i32) (local $c i32)
    (local.set $kind (i32.load (local.get $node)))
    (if (i32.eqz (local.get $kind))
      (then
        (call $putc (i32.const 91))
        (local.set $c (i32.load offset=4 (local.get $node)))
        (block $e
          (loop $l
            (br_if $e (i32.eqz (local.get $c)))
            (call $repr (local.get $c))
            (local.set $c (i32.load offset=12 (local.get $c)))
            (if (local.get $c) (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
            (br $l)))
        (call $putc (i32.const 93)))
      (else (if (i32.eq (local.get $kind) (i32.const 1))
        (then
          (call $putc (i32.const 39))
          (call $put_str (i32.load offset=4 (local.get $node)) (i32.load offset=8 (local.get $node)))
          (call $putc (i32.const 39)))
        (else
          (call $put_num (i32.load offset=4 (local.get $node)) (i32.load offset=8 (local.get $node))))))))

  ;; the list written back on one line; a string that holds white space or parentheses is quoted
  (func $write (param $node i32)
    (local $kind i32) (local $c i32) (local $q i32)
    (local.set $kind (i32.load (local.get $node)))
    (if (i32.eqz (local.get $kind))
      (then
        (call $putc (i32.const 40))
        (local.set $c (i32.load offset=4 (local.get $node)))
        (block $e
          (loop $l
            (br_if $e (i32.eqz (local.get $c)))
            (call $write (local.get $c))
            (local.set $c (i32.load offset=12 (local.get $c)))
            (if (local.get $c) (then (call $putc (i32.const 32))))
            (br $l)))
        (call $putc (i32.const 41)))
      (else (if (i32.eq (local.get $kind) (i32.const 1))
        (then
          (local.set $q (call $has_special (i32.load offset=4 (local.get $node)) (i32.load offset=8 (local.get $node))))
          (if (local.get $q) (then (call $putc (i32.const 34))))
          (call $put_str (i32.load offset=4 (local.get $node)) (i32.load offset=8 (local.get $node)))
          (if (local.get $q) (then (call $putc (i32.const 34)))))
        (else
          (call $put_num (i32.load offset=4 (local.get $node)) (i32.load offset=8 (local.get $node))))))))

  (func $main (export "_start")
    (local $i i32) (local $c i32) (local $parsed i32)
    (call $put_str (i32.const 256) (i32.const 21))
    ;; the input as Python shows it: a newline is written \n
    (local.set $i (i32.const 64))
    (block $e
      (loop $l
        (br_if $e (i32.ge_u (local.get $i) (i32.const 141)))
        (local.set $c (i32.load8_u (local.get $i)))
        (if (i32.eq (local.get $c) (i32.const 10))
          (then (call $putc (i32.const 92)) (call $putc (i32.const 110)))
          (else (call $putc (local.get $c))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (local.set $parsed (call $parse))
    (call $put_str (i32.const 288) (i32.const 21))
    (call $repr (local.get $parsed))
    (call $put_str (i32.const 320) (i32.const 17))
    (call $write (local.get $parsed))
    (call $put_str (i32.const 352) (i32.const 2))
    (call $flush))
)
