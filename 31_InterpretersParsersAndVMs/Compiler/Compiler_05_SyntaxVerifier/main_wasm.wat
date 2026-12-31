;; Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; ;; WebAssembly text format using WASI preview 1. Reads the file named by argv[1], otherwise rsc/input.txt, from the preopened directory "." (wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm); a result flag replaces C's longjmp.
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
  ;;   0..7 iovec   8..11 count result   12..15 opened fd   16 argc   20 argv buffer size
  ;;   256 "rsc/input.txt" (13)   272 "false  " (7)   288 " true  " (7)
  ;;   304 "missing close paren" (19)   336 "expected a primary, found an operator" (37)
  ;;   384 "expected a primary" (18)   416 "non-associative" (15)
  ;;   448 "unexpected character following valid parse" (42)
  ;;   512 "not" (3)   520 "or" (2)   528 "and" (3)   536 "^ " (2)
  ;;   1024 argv pointers   1536 argv text
  ;;   4096..16383 output buffer
  ;;   65536..131071 the file text (a page and a bit of room)
  (memory (export "memory") 2)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 272) "false  ")
  (data (i32.const 288) " true  ")
  (data (i32.const 304) "missing close paren")
  (data (i32.const 336) "expected a primary, found an operator")
  (data (i32.const 384) "expected a primary")
  (data (i32.const 416) "non-associative")
  (data (i32.const 448) "unexpected character following valid parse")
  (data (i32.const 512) "not")
  (data (i32.const 520) "or")
  (data (i32.const 528) "and")
  (data (i32.const 536) "^ ")
  (global $out (mut i32) (i32.const 4096))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))
  (global $src (mut i32) (i32.const 0))   ;; start of the statement being checked
  (global $len (mut i32) (i32.const 0))   ;; its length
  (global $pos (mut i32) (i32.const 0))   ;; current position in it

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

  (func $put_spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; the byte at index i of the statement, or 0 past its end
  (func $ch (param $i i32) (result i32)
    (if (result i32) (i32.lt_u (local.get $i) (global.get $len))
      (then (i32.load8_u (i32.add (global.get $src) (local.get $i))))
      (else (i32.const 0))))

  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
      (i32.and (i32.ge_u (local.get $c) (i32.const 9)) (i32.le_u (local.get $c) (i32.const 13)))))

  (func $is_digit (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57))))

  (func $is_alpha (param $c i32) (result i32)
    (i32.or
      (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
      (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))))

  (func $is_alnum (param $c i32) (result i32)
    (i32.or (call $is_digit (local.get $c)) (call $is_alpha (local.get $c))))

  (func $skip_space
    (block $done
      (loop $next
        (br_if $done (i32.eqz (call $is_space (call $ch (global.get $pos)))))
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (br $next))))

  ;; AT(CHAR): consume c when it is the next byte
  (func $at (param $c i32) (result i32)
    (if (i32.eq (call $ch (global.get $pos)) (local.get $c))
      (then
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (return (i32.const 1))))
    (i32.const 0))

  ;; TEST(STR): the word at p (n bytes) is next and is not followed by a letter, digit or underscore
  (func $test (param $p i32) (param $n i32) (result i32)
    (local $k i32)
    (if (i32.gt_u (i32.add (global.get $pos) (local.get $n)) (global.get $len))
      (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (if (i32.ne (call $ch (i32.add (global.get $pos) (local.get $k)))
                    (i32.load8_u (i32.add (local.get $p) (local.get $k))))
          (then (return (i32.const 0))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (if (call $is_alnum (call $ch (i32.add (global.get $pos) (local.get $n))))
      (then (return (i32.const 0))))
    (i32.ne (call $ch (i32.add (global.get $pos) (local.get $n))) (i32.const 95)))

  ;; IS(STR): TEST, then consume the word
  (func $is_word (param $p i32) (param $n i32) (result i32)
    (if (call $test (local.get $p) (local.get $n))
      (then
        (global.set $pos (i32.add (global.get $pos) (local.get $n)))
        (return (i32.const 1))))
    (i32.const 0))

  ;; prints the error report and returns 0 so the callers can stop
  (func $fail (param $m i32) (param $n i32) (result i32)
    (call $put_str (i32.const 272) (i32.const 7))
    (call $put_str (global.get $src) (global.get $len))
    (call $putc (i32.const 10))
    (call $put_spaces (i32.add (global.get $pos) (i32.const 7)))
    (call $put_str (i32.const 536) (i32.const 2))
    (call $put_str (local.get $m) (local.get $n))
    (call $putc (i32.const 10))
    (i32.const 0))

  ;; returns 1 when the expression parsed, 0 after an error report
  (func $expr (param $level i32) (result i32)
    (call $skip_space)
    (block $primary
      (if (call $at (i32.const 40))                                       ;; (
        (then
          (if (i32.eqz (call $expr (i32.const 0))) (then (return (i32.const 0))))
          (if (i32.eqz (call $at (i32.const 41)))
            (then (return (call $fail (i32.const 304) (i32.const 19)))))
          (br $primary)))
      (if (i32.le_s (local.get $level) (i32.const 4))
        (then
          (if (call $is_word (i32.const 512) (i32.const 3))               ;; not
            (then
              (if (i32.eqz (call $expr (i32.const 6))) (then (return (i32.const 0))))
              (br $primary)))))
      (if (i32.or (i32.or (call $test (i32.const 520) (i32.const 2))
                          (call $test (i32.const 528) (i32.const 3)))
                  (call $test (i32.const 512) (i32.const 3)))
        (then (return (call $fail (i32.const 336) (i32.const 37)))))
      (if (call $is_digit (call $ch (global.get $pos)))
        (then
          (block $d (loop $dl
            (br_if $d (i32.eqz (call $is_digit (call $ch (global.get $pos)))))
            (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
            (br $dl)))
          (br $primary)))
      (if (call $is_alpha (call $ch (global.get $pos)))
        (then
          (block $a (loop $al
            (br_if $a (i32.eqz (i32.or (call $is_alnum (call $ch (global.get $pos)))
                                       (i32.eq (call $ch (global.get $pos)) (i32.const 95)))))
            (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
            (br $al)))
          (br $primary)))
      (return (call $fail (i32.const 384) (i32.const 18))))

    ;; then look for zero or more valid following operators
    (loop $ops
      (call $skip_space)
      (if (i32.le_s (local.get $level) (i32.const 2))
        (then
          (if (call $is_word (i32.const 520) (i32.const 2))               ;; or
            (then
              (if (i32.eqz (call $expr (i32.const 3))) (then (return (i32.const 0))))
              (br $ops)))))
      (if (i32.le_s (local.get $level) (i32.const 3))
        (then
          (if (call $is_word (i32.const 528) (i32.const 3))               ;; and
            (then
              (if (i32.eqz (call $expr (i32.const 4))) (then (return (i32.const 0))))
              (br $ops)))))
      (if (i32.le_s (local.get $level) (i32.const 4))
        (then
          (if (call $at (i32.const 61))                                   ;; =
            (then
              (if (i32.eqz (call $expr (i32.const 5))) (then (return (i32.const 0))))
              (br $ops)))
          (if (call $at (i32.const 60))                                   ;; <
            (then
              (if (i32.eqz (call $expr (i32.const 5))) (then (return (i32.const 0))))
              (br $ops)))))
      (if (i32.eq (local.get $level) (i32.const 5))
        (then
          (if (i32.or (i32.eq (call $ch (global.get $pos)) (i32.const 61))
                      (i32.eq (call $ch (global.get $pos)) (i32.const 60)))
            (then (return (call $fail (i32.const 416) (i32.const 15)))))))
      (if (i32.le_s (local.get $level) (i32.const 6))
        (then
          (if (call $at (i32.const 43))                                   ;; +
            (then
              (if (i32.eqz (call $expr (i32.const 7))) (then (return (i32.const 0))))
              (br $ops)))
          (if (call $at (i32.const 45))                                   ;; -
            (then
              (if (i32.eqz (call $expr (i32.const 7))) (then (return (i32.const 0))))
              (br $ops)))))
      (if (i32.le_s (local.get $level) (i32.const 7))
        (then
          (if (call $at (i32.const 42))                                   ;; *
            (then
              (if (i32.eqz (call $expr (i32.const 8))) (then (return (i32.const 0))))
              (br $ops)))
          (if (call $at (i32.const 47))                                   ;; /
            (then
              (if (i32.eqz (call $expr (i32.const 8))) (then (return (i32.const 0))))
              (br $ops))))))
    (i32.const 1))

  (func $parse (param $s i32) (param $n i32)
    (global.set $src (local.get $s))
    (global.set $len (local.get $n))
    (global.set $pos (i32.const 0))
    (if (i32.eqz (call $expr (i32.const 0))) (then (return)))
    (if (i32.lt_u (global.get $pos) (global.get $len))
      (then
        (drop (call $fail (i32.const 448) (i32.const 42)))
        (return)))
    (call $put_str (i32.const 288) (i32.const 7))
    (call $put_str (local.get $s) (local.get $n))
    (call $putc (i32.const 10)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $end i32) (local $ls i32)
    (local $path i32) (local $plen i32) (local $le i32)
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

    ;; check each non-empty line
    (local.set $p (global.get $text))
    (local.set $end (i32.add (global.get $text) (global.get $tlen)))
    (block $done
      (loop $line
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $ls (local.get $p))
        (block $eol
          (loop $find
            (br_if $eol (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $eol (i32.eq (i32.load8_u (local.get $p)) (i32.const 10)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $find)))
        (local.set $le (local.get $p))
        (if (i32.and (i32.gt_u (local.get $le) (local.get $ls))
                     (i32.eq (i32.load8_u (i32.sub (local.get $le) (i32.const 1))) (i32.const 13)))
          (then (local.set $le (i32.sub (local.get $le) (i32.const 1)))))
        (if (i32.gt_u (local.get $le) (local.get $ls))
          (then (call $parse (local.get $ls) (i32.sub (local.get $le) (local.get $ls)))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $line)))
    (call $flush))
)
