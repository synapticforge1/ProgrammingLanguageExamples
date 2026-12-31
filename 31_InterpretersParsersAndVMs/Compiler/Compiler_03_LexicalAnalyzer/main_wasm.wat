;; Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/input.txt from the preopened directory "." (no command-line argument is read):
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "proc_exit"
    (func $proc_exit (param i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd
  ;;   256 "rsc/input.txt" (13)
  ;;   320, 384, ... (64 bytes apart) the error messages
  ;;   1024.. the keywords "if" "else" "while" "print" "putc" (16 bytes apart)
  ;;   2048.. the 31 token names, 16 bytes each, zero padded
  ;;   4096..65535 output buffer
  ;;   65536..  the file text (10 pages hold up to 589824 bytes)
  (memory (export "memory") 10)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 320) "empty character constant")
  (data (i32.const 384) "unknown escape sequence")
  (data (i32.const 448) "multi-character constant")
  (data (i32.const 512) "EOF in comment")
  (data (i32.const 576) "EOF while scanning string literal")
  (data (i32.const 640) "EOL while scanning string literal")
  (data (i32.const 704) "escape sequence unknown")
  (data (i32.const 768) "ident_or_int: unrecognized character")
  (data (i32.const 832) "invalid number")
  (data (i32.const 896) "follow: unrecognized character")
  (data (i32.const 1024) "if")
  (data (i32.const 1040) "else")
  (data (i32.const 1056) "while")
  (data (i32.const 1072) "print")
  (data (i32.const 1088) "putc")
  (data (i32.const 2048) "End_of_input\00\00\00\00")
  (data (i32.const 2064) "Op_multiply\00\00\00\00\00")
  (data (i32.const 2080) "Op_divide\00\00\00\00\00\00\00")
  (data (i32.const 2096) "Op_mod\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2112) "Op_add\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2128) "Op_subtract\00\00\00\00\00")
  (data (i32.const 2144) "Op_negate\00\00\00\00\00\00\00")
  (data (i32.const 2160) "Op_not\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2176) "Op_less\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2192) "Op_lessequal\00\00\00\00")
  (data (i32.const 2208) "Op_greater\00\00\00\00\00\00")
  (data (i32.const 2224) "Op_greaterequal\00")
  (data (i32.const 2240) "Op_equal\00\00\00\00\00\00\00\00")
  (data (i32.const 2256) "Op_notequal\00\00\00\00\00")
  (data (i32.const 2272) "Op_assign\00\00\00\00\00\00\00")
  (data (i32.const 2288) "Op_and\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2304) "Op_or\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2320) "Keyword_if\00\00\00\00\00\00")
  (data (i32.const 2336) "Keyword_else\00\00\00\00")
  (data (i32.const 2352) "Keyword_while\00\00\00")
  (data (i32.const 2368) "Keyword_print\00\00\00")
  (data (i32.const 2384) "Keyword_putc\00\00\00\00")
  (data (i32.const 2400) "LeftParen\00\00\00\00\00\00\00")
  (data (i32.const 2416) "RightParen\00\00\00\00\00\00")
  (data (i32.const 2432) "LeftBrace\00\00\00\00\00\00\00")
  (data (i32.const 2448) "RightBrace\00\00\00\00\00\00")
  (data (i32.const 2464) "Semicolon\00\00\00\00\00\00\00")
  (data (i32.const 2480) "Comma\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2496) "Identifier\00\00\00\00\00\00")
  (data (i32.const 2512) "Integer\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2528) "String\00\00\00\00\00\00\00\00\00\00")

  (global $out (mut i32) (i32.const 4096))
  (global $text i32 (i32.const 65536))
  (global $len (mut i32) (i32.const 0))
  (global $pos (mut i32) (i32.const 0))
  (global $ch (mut i32) (i32.const 32))   ;; dummy first char - but it must be a space; -1 means end of input
  (global $col (mut i32) (i32.const 0))
  (global $line (mut i32) (i32.const 1))
  ;; the token just scanned: type, number value, text slice (offsets into the file text), error line and column
  (global $tok (mut i32) (i32.const 0))
  (global $tn (mut i32) (i32.const 0))
  (global $ts (mut i32) (i32.const 0))
  (global $te (mut i32) (i32.const 0))
  (global $el (mut i32) (i32.const 0))
  (global $ec (mut i32) (i32.const 0))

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

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; n right-aligned in a field of w columns
  (func $put_pad_int (param $n i32) (param $w i32)
    (local $d i32) (local $t i32)
    (local.set $d (i32.const 1))
    (local.set $t (local.get $n))
    (block $counted
      (loop $count
        (br_if $counted (i32.lt_u (local.get $t) (i32.const 10)))
        (local.set $t (i32.div_u (local.get $t) (i32.const 10)))
        (local.set $d (i32.add (local.get $d) (i32.const 1)))
        (br $count)))
    (block $padded
      (loop $pad
        (br_if $padded (i32.ge_u (local.get $d) (local.get $w)))
        (call $putc (i32.const 32))
        (local.set $d (i32.add (local.get $d) (i32.const 1)))
        (br $pad)))
    (call $put_int (local.get $n)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; show error and exit
  (func $fail (param $p i32) (param $n i32)
    (call $put_int (global.get $el))
    (call $putc (i32.const 32))
    (call $put_int (global.get $ec))
    (call $putc (i32.const 32))
    (call $put_str (local.get $p) (local.get $n))
    (call $putc (i32.const 10))
    (call $flush)
    (call $proc_exit (i32.const 1)))

  ;; get the next character from the input
  (func $next_ch (result i32)
    (if (i32.lt_u (global.get $pos) (global.get $len))
      (then
        (global.set $ch (i32.load8_u (i32.add (global.get $text) (global.get $pos))))
        (global.set $pos (i32.add (global.get $pos) (i32.const 1))))
      (else (global.set $ch (i32.const -1))))
    (global.set $col (i32.add (global.get $col) (i32.const 1)))
    (if (i32.eq (global.get $ch) (i32.const 10))
      (then
        (global.set $line (i32.add (global.get $line) (i32.const 1)))
        (global.set $col (i32.const 0))))
    (global.get $ch))

  (func $is_digit (param $c i32) (result i32)
    (i32.le_u (i32.sub (local.get $c) (i32.const 48)) (i32.const 9)))

  (func $is_alnum (param $c i32) (result i32)
    (i32.or (call $is_digit (local.get $c))
            (i32.le_u (i32.sub (i32.or (local.get $c) (i32.const 32)) (i32.const 97)) (i32.const 25))))

  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
            (i32.le_u (i32.sub (local.get $c) (i32.const 9)) (i32.const 4))))

  ;; the token type of a single-character symbol, or -1
  (func $symbol (param $c i32) (result i32)
    (if (i32.eq (local.get $c) (i32.const 123)) (then (return (i32.const 24))))  ;; {
    (if (i32.eq (local.get $c) (i32.const 125)) (then (return (i32.const 25))))  ;; }
    (if (i32.eq (local.get $c) (i32.const 40)) (then (return (i32.const 22))))   ;; (
    (if (i32.eq (local.get $c) (i32.const 41)) (then (return (i32.const 23))))   ;; )
    (if (i32.eq (local.get $c) (i32.const 43)) (then (return (i32.const 4))))    ;; +
    (if (i32.eq (local.get $c) (i32.const 45)) (then (return (i32.const 5))))    ;; -
    (if (i32.eq (local.get $c) (i32.const 42)) (then (return (i32.const 1))))    ;; *
    (if (i32.eq (local.get $c) (i32.const 37)) (then (return (i32.const 3))))    ;; %
    (if (i32.eq (local.get $c) (i32.const 59)) (then (return (i32.const 26))))   ;; ;
    (if (i32.eq (local.get $c) (i32.const 44)) (then (return (i32.const 27))))   ;; ,
    (i32.const -1))

  (func $streq (param $a i32) (param $b i32) (param $n i32) (result i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (if (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b)))
          (then (return (i32.const 0))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; the keyword token type of the text slice [first, last), or -1
  (func $kw (param $first i32) (param $last i32) (result i32)
    (local $p i32) (local $n i32)
    (local.set $p (i32.add (global.get $text) (local.get $first)))
    (local.set $n (i32.sub (local.get $last) (local.get $first)))
    (if (i32.eq (local.get $n) (i32.const 2))
      (then (if (call $streq (local.get $p) (i32.const 1024) (i32.const 2)) (then (return (i32.const 17))))))
    (if (i32.eq (local.get $n) (i32.const 4))
      (then
        (if (call $streq (local.get $p) (i32.const 1040) (i32.const 4)) (then (return (i32.const 18))))
        (if (call $streq (local.get $p) (i32.const 1088) (i32.const 4)) (then (return (i32.const 21))))))
    (if (i32.eq (local.get $n) (i32.const 5))
      (then
        (if (call $streq (local.get $p) (i32.const 1056) (i32.const 5)) (then (return (i32.const 19))))
        (if (call $streq (local.get $p) (i32.const 1072) (i32.const 5)) (then (return (i32.const 20))))))
    (i32.const -1))

  ;; look ahead for '>=', etc.
  (func $follow (param $expect i32) (param $ifyes i32) (param $ifno i32)
    (if (i32.eq (call $next_ch) (local.get $expect))
      (then
        (drop (call $next_ch))
        (global.set $tok (local.get $ifyes)))
      (else
        (if (i32.eqz (local.get $ifno))
          (then (call $fail (i32.const 896) (i32.const 30))))
        (global.set $tok (local.get $ifno)))))

  ;; scan the next token into the $tok, $tn, $ts, $te, $el and $ec globals
  (func $gettok
    (local $first i32) (local $last i32) (local $isnum i32) (local $n i32) (local $k i32)
    (block $out
      (loop $again
        ;; skip white space
        (block $sd
          (loop $sl
            (br_if $sd (i32.eqz (call $is_space (global.get $ch))))
            (drop (call $next_ch))
            (br $sl)))
        (global.set $el (global.get $line))
        (global.set $ec (global.get $col))
        ;; end of input
        (if (i32.eq (global.get $ch) (i32.const -1))
          (then (global.set $tok (i32.const 0)) (br $out)))
        ;; divide or comment
        (if (i32.eq (global.get $ch) (i32.const 47))
          (then
            (if (i32.ne (call $next_ch) (i32.const 42))
              (then (global.set $tok (i32.const 2)) (br $out)))
            (drop (call $next_ch))
            (block $cd
              (loop $cl
                (if (i32.eq (global.get $ch) (i32.const 42))
                  (then
                    (if (i32.eq (call $next_ch) (i32.const 47))
                      (then (drop (call $next_ch)) (br $cd))))
                  (else
                    (if (i32.eq (global.get $ch) (i32.const -1))
                      (then (call $fail (i32.const 512) (i32.const 14))))
                    (drop (call $next_ch))))
                (br $cl)))
            (br $again)))
        ;; 'x' - character constants
        (if (i32.eq (global.get $ch) (i32.const 39))
          (then
            (drop (call $next_ch))
            (local.set $n (global.get $ch))
            (if (i32.eq (global.get $ch) (i32.const 39))
              (then (call $fail (i32.const 320) (i32.const 24)))
              (else
                (if (i32.eq (global.get $ch) (i32.const 92))
                  (then
                    (drop (call $next_ch))
                    (if (i32.eq (global.get $ch) (i32.const 110))
                      (then (local.set $n (i32.const 10)))
                      (else
                        (if (i32.eq (global.get $ch) (i32.const 92))
                          (then (local.set $n (i32.const 92)))
                          (else (call $fail (i32.const 384) (i32.const 23))))))))))
            (if (i32.ne (call $next_ch) (i32.const 39))
              (then (call $fail (i32.const 448) (i32.const 24))))
            (drop (call $next_ch))
            (global.set $tok (i32.const 29))
            (global.set $tn (local.get $n))
            (br $out)))
        ;; operators with a possible second character
        (if (i32.eq (global.get $ch) (i32.const 60))
          (then (call $follow (i32.const 61) (i32.const 9) (i32.const 8)) (br $out)))    ;; <
        (if (i32.eq (global.get $ch) (i32.const 62))
          (then (call $follow (i32.const 61) (i32.const 11) (i32.const 10)) (br $out)))  ;; >
        (if (i32.eq (global.get $ch) (i32.const 61))
          (then (call $follow (i32.const 61) (i32.const 12) (i32.const 14)) (br $out)))  ;; =
        (if (i32.eq (global.get $ch) (i32.const 33))
          (then (call $follow (i32.const 61) (i32.const 13) (i32.const 7)) (br $out)))   ;; !
        (if (i32.eq (global.get $ch) (i32.const 38))
          (then (call $follow (i32.const 38) (i32.const 15) (i32.const 0)) (br $out)))   ;; &
        (if (i32.eq (global.get $ch) (i32.const 124))
          (then (call $follow (i32.const 124) (i32.const 16) (i32.const 0)) (br $out)))  ;; |
        ;; "string" (the text keeps its escapes, as the task output shows them)
        (if (i32.eq (global.get $ch) (i32.const 34))
          (then
            (local.set $first (global.get $pos))
            (block $sd2
              (loop $s
                (br_if $sd2 (i32.eq (call $next_ch) (i32.const 34)))
                (if (i32.eq (global.get $ch) (i32.const -1))
                  (then (call $fail (i32.const 576) (i32.const 33))))
                (if (i32.eq (global.get $ch) (i32.const 10))
                  (then (call $fail (i32.const 640) (i32.const 33))))
                (if (i32.eq (global.get $ch) (i32.const 92))
                  (then
                    (drop (call $next_ch))
                    (if (i32.and (i32.ne (global.get $ch) (i32.const 110))
                                 (i32.ne (global.get $ch) (i32.const 92)))
                      (then (call $fail (i32.const 704) (i32.const 23))))))
                (br $s)))
            (global.set $ts (local.get $first))
            (global.set $te (i32.sub (global.get $pos) (i32.const 1)))
            (drop (call $next_ch))
            (global.set $tok (i32.const 30))
            (br $out)))
        ;; single character symbols
        (local.set $k (call $symbol (global.get $ch)))
        (if (i32.ge_s (local.get $k) (i32.const 0))
          (then
            (drop (call $next_ch))
            (global.set $tok (local.get $k))
            (br $out)))
        ;; identifiers and integers
        (local.set $isnum (i32.const 1))
        (local.set $first (i32.sub (global.get $pos) (i32.const 1)))
        (block $idd
          (loop $idl
            (br_if $idd (i32.eqz (i32.or (call $is_alnum (global.get $ch))
                                          (i32.eq (global.get $ch) (i32.const 95)))))
            (if (i32.eqz (call $is_digit (global.get $ch)))
              (then (local.set $isnum (i32.const 0))))
            (drop (call $next_ch))
            (br $idl)))
        (local.set $last (select (global.get $pos) (i32.sub (global.get $pos) (i32.const 1))
                                  (i32.eq (global.get $ch) (i32.const -1))))
        (if (i32.eq (local.get $last) (local.get $first))
          (then (call $fail (i32.const 768) (i32.const 36))))
        (if (call $is_digit (i32.load8_u (i32.add (global.get $text) (local.get $first))))
          (then
            (if (i32.eqz (local.get $isnum))
              (then (call $fail (i32.const 832) (i32.const 14))))
            (local.set $n (i32.const 0))
            (local.set $k (local.get $first))
            (block $nd
              (loop $nl
                (br_if $nd (i32.ge_u (local.get $k) (local.get $last)))
                (local.set $n (i32.add (i32.mul (local.get $n) (i32.const 10))
                                        (i32.sub (i32.load8_u (i32.add (global.get $text) (local.get $k)))
                                                 (i32.const 48))))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $nl)))
            (global.set $tok (i32.const 29))
            (global.set $tn (local.get $n))
            (br $out)))
        (local.set $k (call $kw (local.get $first) (local.get $last)))
        (if (i32.ge_s (local.get $k) (i32.const 0))
          (then (global.set $tok (local.get $k)) (br $out)))
        (global.set $tok (i32.const 28))
        (global.set $ts (local.get $first))
        (global.set $te (local.get $last))
        (br $out))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $c i32)
    ;; open rsc/input.txt relative to preopened fd 3 and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 13) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $len)))
        (i32.store (i32.const 4) (i32.sub (i32.const 589824) (global.get $len)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $len (i32.add (global.get $len) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    (loop $tokens
      (call $gettok)
      (call $put_pad_int (global.get $el) (i32.const 5))
      (call $putc (i32.const 32))
      (call $putc (i32.const 32))
      (call $put_pad_int (global.get $ec) (i32.const 5))
      (call $putc (i32.const 32))
      ;; the token name, padded to 14 columns
      (local.set $p (i32.add (i32.const 2048) (i32.shl (global.get $tok) (i32.const 4))))
      (local.set $c (i32.const 0))
      (block $named
        (loop $name
          (br_if $named (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $c)))))
          (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $c))))
          (local.set $c (i32.add (local.get $c) (i32.const 1)))
          (br $name)))
      (block $padded
        (loop $pad
          (br_if $padded (i32.ge_u (local.get $c) (i32.const 14)))
          (call $putc (i32.const 32))
          (local.set $c (i32.add (local.get $c) (i32.const 1)))
          (br $pad)))
      ;; the value
      (if (i32.eq (global.get $tok) (i32.const 29))
        (then (call $putc (i32.const 32)) (call $put_int (global.get $tn))))
      (if (i32.eq (global.get $tok) (i32.const 28))
        (then
          (call $putc (i32.const 32))
          (call $put_str (i32.add (global.get $text) (global.get $ts))
                          (i32.sub (global.get $te) (global.get $ts)))))
      (if (i32.eq (global.get $tok) (i32.const 30))
        (then
          (call $putc (i32.const 32))
          (call $putc (i32.const 34))
          (call $put_str (i32.add (global.get $text) (global.get $ts))
                          (i32.sub (global.get $te) (global.get $ts)))
          (call $putc (i32.const 34))))
      (call $putc (i32.const 10))
      (call $flush)
      (br_if $tokens (i32.ne (global.get $tok) (i32.const 0)))))
)
