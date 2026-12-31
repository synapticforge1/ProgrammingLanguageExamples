;; Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. Reads argv[1] or rsc/input.txt through WASI. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1 (wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm); nodes and tokens live in arrays in linear memory.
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
  ;;   64..87 start/end of the three fields of a line   256 "rsc/input.txt" (13)
  ;;   512..1007 token names, 16 bytes each (NUL ended)   1024..1423 node names, 16 bytes each
  ;;   1536 precedence + 1 per token (0: not an operator)   1600 node type made for each binary operator token
  ;;   4096..16383 output buffer   8192 argv pointers   8704 argv text
  ;;   16384..32767 tokens (32 bytes: tok, line, col, text ptr, text len)
  ;;   32768..65535 nodes (32 bytes: type, left, right, value ptr, value len; a child is an index, -1 is null)
  ;;   65536.. the file text
  (memory (export "memory") 4)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 512) "End_of_input\00")
  (data (i32.const 528) "Op_multiply\00")
  (data (i32.const 544) "Op_divide\00")
  (data (i32.const 560) "Op_mod\00")
  (data (i32.const 576) "Op_add\00")
  (data (i32.const 592) "Op_subtract\00")
  (data (i32.const 608) "Op_negate\00")
  (data (i32.const 624) "Op_not\00")
  (data (i32.const 640) "Op_less\00")
  (data (i32.const 656) "Op_lessequal\00")
  (data (i32.const 672) "Op_greater\00")
  (data (i32.const 688) "Op_greaterequal\00")
  (data (i32.const 704) "Op_equal\00")
  (data (i32.const 720) "Op_notequal\00")
  (data (i32.const 736) "Op_assign\00")
  (data (i32.const 752) "Op_and\00")
  (data (i32.const 768) "Op_or\00")
  (data (i32.const 784) "Keyword_if\00")
  (data (i32.const 800) "Keyword_else\00")
  (data (i32.const 816) "Keyword_while\00")
  (data (i32.const 832) "Keyword_print\00")
  (data (i32.const 848) "Keyword_putc\00")
  (data (i32.const 864) "LeftParen\00")
  (data (i32.const 880) "RightParen\00")
  (data (i32.const 896) "LeftBrace\00")
  (data (i32.const 912) "RightBrace\00")
  (data (i32.const 928) "Semicolon\00")
  (data (i32.const 944) "Comma\00")
  (data (i32.const 960) "Identifier\00")
  (data (i32.const 976) "Integer\00")
  (data (i32.const 992) "String\00")
  (data (i32.const 1024) "Identifier\00")
  (data (i32.const 1040) "String\00")
  (data (i32.const 1056) "Integer\00")
  (data (i32.const 1072) "Sequence\00")
  (data (i32.const 1088) "If\00")
  (data (i32.const 1104) "Prtc\00")
  (data (i32.const 1120) "Prts\00")
  (data (i32.const 1136) "Prti\00")
  (data (i32.const 1152) "While\00")
  (data (i32.const 1168) "Assign\00")
  (data (i32.const 1184) "Negate\00")
  (data (i32.const 1200) "Not\00")
  (data (i32.const 1216) "Multiply\00")
  (data (i32.const 1232) "Divide\00")
  (data (i32.const 1248) "Mod\00")
  (data (i32.const 1264) "Add\00")
  (data (i32.const 1280) "Subtract\00")
  (data (i32.const 1296) "Less\00")
  (data (i32.const 1312) "LessEqual\00")
  (data (i32.const 1328) "Greater\00")
  (data (i32.const 1344) "GreaterEqual\00")
  (data (i32.const 1360) "Equal\00")
  (data (i32.const 1376) "NotEqual\00")
  (data (i32.const 1392) "And\00")
  (data (i32.const 1408) "Or\00")
  (data (i32.const 1536) "\00\0e\0e\0e\0d\0d\0f\0f\0b\0b\0b\0b\0a\0a\00\06\05\00\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 1600) "\00\0c\0d\0e\0f\10\00\00\11\12\13\14\15\16\00\17\18")

  (global $out (mut i32) (i32.const 4096))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))
  (global $ntok (mut i32) (i32.const 0))
  (global $pos (mut i32) (i32.const 0))
  (global $ctok (mut i32) (i32.const 0))
  (global $cln (mut i32) (i32.const 0))
  (global $ccol (mut i32) (i32.const 0))
  (global $ctp (mut i32) (i32.const 0))
  (global $ctl (mut i32) (i32.const 0))
  (global $nnodes (mut i32) (i32.const 0))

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

  ;; put a NUL ended string, returning its length
  (func $put_cstr (param $p i32) (result i32)
    (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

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

  ;; a syntax error cannot happen on valid lexer output: stop
  (func $die
    (call $flush)
    (unreachable))

  (func $is_ws (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
      (i32.or (i32.eq (local.get $c) (i32.const 9)) (i32.eq (local.get $c) (i32.const 13)))))

  ;; precedence of token t (-1: not an operator)
  (func $prec (param $t i32) (result i32)
    (i32.sub (i32.load8_u (i32.add (i32.const 1536) (local.get $t))) (i32.const 1)))

  (func $is_binary (param $t i32) (result i32)
    (i32.and (i32.ge_s (call $prec (local.get $t)) (i32.const 4))
             (i32.le_s (call $prec (local.get $t)) (i32.const 13))))

  (func $parse_int (param $s i32) (param $e i32) (result i32)
    (local $v i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $s) (local.get $e)))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10))
                               (i32.sub (i32.load8_u (local.get $s)) (i32.const 48))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next)))
    (local.get $v))

  ;; 1 when the bytes [s, s+n) equal the NUL ended string at slot
  (func $name_eq (param $slot i32) (param $s i32) (param $n i32) (result i32)
    (local $i i32)
    (block $no
      (loop $next
        (br_if $no (i32.ge_u (local.get $i) (local.get $n)))
        (br_if $no (i32.ne (i32.load8_u (i32.add (local.get $slot) (local.get $i)))
                           (i32.load8_u (i32.add (local.get $s) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))
      )
    (i32.and (i32.eq (local.get $i) (local.get $n))
             (i32.eqz (i32.load8_u (i32.add (local.get $slot) (local.get $n))))))

  ;; one line [ls, le) of lexer output: {line} {col} token [text]
  (func $load_line (param $ls i32) (param $le i32)
    (local $i i32) (local $k i32) (local $t i32) (local $tok i32) (local $a i32)
    (block $trim
      (loop $tl
        (br_if $trim (i32.le_u (local.get $le) (local.get $ls)))
        (br_if $trim (i32.eqz (call $is_ws (i32.load8_u (i32.sub (local.get $le) (i32.const 1))))))
        (local.set $le (i32.sub (local.get $le) (i32.const 1)))
        (br $tl)))
    (if (i32.le_u (local.get $le) (local.get $ls)) (then (return)))
    (local.set $i (local.get $ls))
    (loop $fields
      (block $w1
        (loop $w1l
          (br_if $w1 (i32.ge_u (local.get $i) (local.get $le)))
          (br_if $w1 (i32.eqz (call $is_ws (i32.load8_u (local.get $i)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $w1l)))
      (i32.store (i32.add (i32.const 64) (i32.shl (local.get $k) (i32.const 3))) (local.get $i))
      (block $w2
        (loop $w2l
          (br_if $w2 (i32.ge_u (local.get $i) (local.get $le)))
          (br_if $w2 (call $is_ws (i32.load8_u (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $w2l)))
      (i32.store (i32.add (i32.const 68) (i32.shl (local.get $k) (i32.const 3))) (local.get $i))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $fields (i32.lt_u (local.get $k) (i32.const 3))))
    (block $w3
      (loop $w3l
        (br_if $w3 (i32.ge_u (local.get $i) (local.get $le)))
        (br_if $w3 (i32.eqz (call $is_ws (i32.load8_u (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $w3l)))
    ;; token number from its name
    (local.set $tok (i32.const -1))
    (local.set $t (i32.const 0))
    (loop $find
      (if (call $name_eq (i32.add (i32.const 512) (i32.shl (local.get $t) (i32.const 4)))
                         (i32.load (i32.const 80))
                         (i32.sub (i32.load (i32.const 84)) (i32.load (i32.const 80))))
        (then (local.set $tok (local.get $t))))
      (local.set $t (i32.add (local.get $t) (i32.const 1)))
      (br_if $find (i32.lt_u (local.get $t) (i32.const 31))))
    (if (i32.lt_s (local.get $tok) (i32.const 0)) (then (call $die)))
    (local.set $a (i32.add (i32.const 16384) (i32.shl (global.get $ntok) (i32.const 5))))
    (i32.store (local.get $a) (local.get $tok))
    (i32.store offset=4 (local.get $a) (call $parse_int (i32.load (i32.const 64)) (i32.load (i32.const 68))))
    (i32.store offset=8 (local.get $a) (call $parse_int (i32.load (i32.const 72)) (i32.load (i32.const 76))))
    (i32.store offset=12 (local.get $a) (local.get $i))
    (i32.store offset=16 (local.get $a) (i32.sub (local.get $le) (local.get $i)))
    (global.set $ntok (i32.add (global.get $ntok) (i32.const 1))))

  (func $get_tok
    (local $a i32)
    (if (i32.lt_u (global.get $pos) (global.get $ntok))
      (then
        (local.set $a (i32.add (i32.const 16384) (i32.shl (global.get $pos) (i32.const 5))))
        (global.set $ctok (i32.load (local.get $a)))
        (global.set $cln (i32.load offset=4 (local.get $a)))
        (global.set $ccol (i32.load offset=8 (local.get $a)))
        (global.set $ctp (i32.load offset=12 (local.get $a)))
        (global.set $ctl (i32.load offset=16 (local.get $a)))
        (global.set $pos (i32.add (global.get $pos) (i32.const 1))))
      (else
        (global.set $ctok (i32.const 0))
        (global.set $cln (i32.const 0))
        (global.set $ccol (i32.const 0))
        (global.set $ctp (i32.const 0))
        (global.set $ctl (i32.const 0)))))

  (func $make_leaf (param $typ i32) (param $vp i32) (param $vl i32) (result i32)
    (local $a i32)
    (local.set $a (i32.add (i32.const 32768) (i32.shl (global.get $nnodes) (i32.const 5))))
    (i32.store (local.get $a) (local.get $typ))
    (i32.store offset=4 (local.get $a) (i32.const -1))
    (i32.store offset=8 (local.get $a) (i32.const -1))
    (i32.store offset=12 (local.get $a) (local.get $vp))
    (i32.store offset=16 (local.get $a) (local.get $vl))
    (global.set $nnodes (i32.add (global.get $nnodes) (i32.const 1)))
    (i32.sub (global.get $nnodes) (i32.const 1)))

  (func $make_node (param $typ i32) (param $l i32) (param $r i32) (result i32)
    (local $n i32)
    (local.set $n (call $make_leaf (local.get $typ) (i32.const 0) (i32.const 0)))
    (i32.store offset=4 (i32.add (i32.const 32768) (i32.shl (local.get $n) (i32.const 5))) (local.get $l))
    (i32.store offset=8 (i32.add (i32.const 32768) (i32.shl (local.get $n) (i32.const 5))) (local.get $r))
    (local.get $n))

  (func $expect (param $s i32)
    (if (i32.eq (global.get $ctok) (local.get $s))
      (then (call $get_tok))
      (else (call $die))))

  (func $expr (param $p i32) (result i32)
    (local $x i32) (local $op i32) (local $node i32)
    (local.set $x (i32.const -1))
    (block $primary
      (if (i32.eq (global.get $ctok) (i32.const 22))
        (then (local.set $x (call $paren_expr)) (br $primary)))
      (if (i32.or (i32.eq (global.get $ctok) (i32.const 5)) (i32.eq (global.get $ctok) (i32.const 4)))
        (then
          (local.set $op (global.get $ctok))
          (call $get_tok)
          (local.set $node (call $expr (call $prec (i32.const 6))))
          (if (i32.eq (local.get $op) (i32.const 5))
            (then (local.set $x (call $make_node (i32.const 10) (local.get $node) (i32.const -1))))
            (else (local.set $x (local.get $node))))
          (br $primary)))
      (if (i32.eq (global.get $ctok) (i32.const 7))
        (then
          (call $get_tok)
          (local.set $node (call $expr (call $prec (i32.const 7))))
          (local.set $x (call $make_node (i32.const 11) (local.get $node) (i32.const -1)))
          (br $primary)))
      (if (i32.eq (global.get $ctok) (i32.const 28))
        (then
          (local.set $x (call $make_leaf (i32.const 0) (global.get $ctp) (global.get $ctl)))
          (call $get_tok)
          (br $primary)))
      (if (i32.eq (global.get $ctok) (i32.const 29))
        (then
          (local.set $x (call $make_leaf (i32.const 2) (global.get $ctp) (global.get $ctl)))
          (call $get_tok)
          (br $primary)))
      (call $die))
    (block $done
      (loop $again
        (br_if $done (i32.eqz (call $is_binary (global.get $ctok))))
        (br_if $done (i32.lt_s (call $prec (global.get $ctok)) (local.get $p)))
        (local.set $op (global.get $ctok))
        (call $get_tok)
        (local.set $node (call $expr (i32.add (call $prec (local.get $op)) (i32.const 1))))
        (local.set $x (call $make_node (i32.load8_u (i32.add (i32.const 1600) (local.get $op)))
                                       (local.get $x) (local.get $node)))
        (br $again)))
    (local.get $x))

  (func $paren_expr (result i32)
    (local $t i32)
    (call $expect (i32.const 22))
    (local.set $t (call $expr (i32.const 0)))
    (call $expect (i32.const 23))
    (local.get $t))

  (func $stmt (result i32)
    (local $t i32) (local $e i32) (local $s i32) (local $s2 i32) (local $v i32) (local $x i32)
    (local.set $t (i32.const -1))
    (block $end
      ;; if
      (if (i32.eq (global.get $ctok) (i32.const 17))
        (then
          (call $get_tok)
          (local.set $e (call $paren_expr))
          (local.set $s (call $stmt))
          (local.set $s2 (i32.const -1))
          (if (i32.eq (global.get $ctok) (i32.const 18))
            (then (call $get_tok) (local.set $s2 (call $stmt))))
          (local.set $x (call $make_node (i32.const 4) (local.get $s) (local.get $s2)))
          (local.set $t (call $make_node (i32.const 4) (local.get $e) (local.get $x)))
          (br $end)))
      ;; putc
      (if (i32.eq (global.get $ctok) (i32.const 21))
        (then
          (call $get_tok)
          (local.set $e (call $paren_expr))
          (local.set $t (call $make_node (i32.const 5) (local.get $e) (i32.const -1)))
          (call $expect (i32.const 26))
          (br $end)))
      ;; print
      (if (i32.eq (global.get $ctok) (i32.const 20))
        (then
          (call $get_tok)
          (call $expect (i32.const 22))
          (block $pd
            (loop $pl
              (if (i32.eq (global.get $ctok) (i32.const 30))
                (then
                  (local.set $v (call $make_leaf (i32.const 1) (global.get $ctp) (global.get $ctl)))
                  (local.set $e (call $make_node (i32.const 6) (local.get $v) (i32.const -1)))
                  (call $get_tok))
                (else
                  (local.set $x (call $expr (i32.const 0)))
                  (local.set $e (call $make_node (i32.const 7) (local.get $x) (i32.const -1)))))
              (local.set $t (call $make_node (i32.const 3) (local.get $t) (local.get $e)))
              (br_if $pd (i32.ne (global.get $ctok) (i32.const 27)))
              (call $get_tok)
              (br $pl)))
          (call $expect (i32.const 23))
          (call $expect (i32.const 26))
          (br $end)))
      ;; ;
      (if (i32.eq (global.get $ctok) (i32.const 26))
        (then (call $get_tok) (br $end)))
      ;; identifier = expr ;
      (if (i32.eq (global.get $ctok) (i32.const 28))
        (then
          (local.set $v (call $make_leaf (i32.const 0) (global.get $ctp) (global.get $ctl)))
          (call $get_tok)
          (call $expect (i32.const 14))
          (local.set $e (call $expr (i32.const 0)))
          (local.set $t (call $make_node (i32.const 9) (local.get $v) (local.get $e)))
          (call $expect (i32.const 26))
          (br $end)))
      ;; while
      (if (i32.eq (global.get $ctok) (i32.const 19))
        (then
          (call $get_tok)
          (local.set $e (call $paren_expr))
          (local.set $s (call $stmt))
          (local.set $t (call $make_node (i32.const 8) (local.get $e) (local.get $s)))
          (br $end)))
      ;; { stmt_list }
      (if (i32.eq (global.get $ctok) (i32.const 24))
        (then
          (call $get_tok)
          (block $bd
            (loop $bl
              (br_if $bd (i32.eq (global.get $ctok) (i32.const 25)))
              (br_if $bd (i32.eqz (global.get $ctok)))
              (local.set $s (call $stmt))
              (local.set $t (call $make_node (i32.const 3) (local.get $t) (local.get $s)))
              (br $bl)))
          (call $expect (i32.const 25))
          (br $end)))
      ;; end of input: nothing
      (br_if $end (i32.eqz (global.get $ctok)))
      (call $die))
    (local.get $t))

  (func $parse (result i32)
    (local $t i32) (local $s i32)
    (local.set $t (i32.const -1))
    (call $get_tok)
    (loop $next
      (local.set $s (call $stmt))
      (local.set $t (call $make_node (i32.const 3) (local.get $t) (local.get $s)))
      (br_if $next (i32.ne (global.get $ctok) (i32.const 0))))
    (local.get $t))

  (func $prt_ast (param $t i32)
    (local $a i32) (local $typ i32) (local $n i32)
    (if (i32.lt_s (local.get $t) (i32.const 0))
      (then (call $putc (i32.const 59)) (call $putc (i32.const 10)) (return)))
    (local.set $a (i32.add (i32.const 32768) (i32.shl (local.get $t) (i32.const 5))))
    (local.set $typ (i32.load (local.get $a)))
    (local.set $n (call $put_cstr (i32.add (i32.const 1024) (i32.shl (local.get $typ) (i32.const 4)))))
    (if (i32.le_u (local.get $typ) (i32.const 2))
      (then
        (call $put_spaces (i32.sub (i32.const 14) (local.get $n)))
        (call $put_str (i32.load offset=12 (local.get $a)) (i32.load offset=16 (local.get $a)))
        (call $putc (i32.const 10)))
      (else
        (call $putc (i32.const 10))
        (call $prt_ast (i32.load offset=4 (local.get $a)))
        (call $prt_ast (i32.load offset=8 (local.get $a))))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $end i32) (local $ls i32)
    (local $path i32) (local $plen i32)
    ;; path = argv[1] when given, otherwise "rsc/input.txt"
    (local.set $path (i32.const 256))
    (local.set $plen (i32.const 13))
    (drop (call $args_sizes_get (i32.const 16) (i32.const 20)))
    (if (i32.gt_u (i32.load (i32.const 16)) (i32.const 1))
      (then
        (drop (call $args_get (i32.const 8192) (i32.const 8704)))
        (local.set $path (i32.load (i32.const 8196)))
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
        (i32.store (i32.const 4) (i32.sub (i32.const 100000) (global.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $tlen (i32.add (global.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    ;; split the text into lines and load the tokens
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
        (call $load_line (local.get $ls) (local.get $p))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $line)))
    (call $prt_ast (call $parse))
    (call $flush))
)
