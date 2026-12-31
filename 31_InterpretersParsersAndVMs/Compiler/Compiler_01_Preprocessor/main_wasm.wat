;; Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads the file named by the first argument, else rsc/input.txt (D59), and the
;; files it includes, from the preopened directory ".". Line by line, with the same token rules as main_py.py; the debug
;; flag and the output-file argument are left out (output goes to stdout).
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm [file]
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
  ;;   0..7 iovec  8..11 count  12..15 opened fd  16..19 argc  20..23 argv buffer size
  ;;   256 "rsc/input.txt"  288 "#include"  304 "#define"  320 error messages
  ;;   512 argv pointers  640 argv buffer
  ;;   0x10000..0x2ffff  text of every file read (bump allocated, never freed)
  ;;   0x30000 constants table, 16 bytes each: name ptr, name len, text ptr, text len
  ;;   0x31000 macros table, 24 bytes each: name ptr, name len, expr ptr, expr len, params ptr, params len
  ;;   0x50000 output  0x60000 macro body buffer  0x70000 expansion buffer
  (memory (export "memory") 16)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 288) "#include")
  (data (i32.const 304) "#define")
  (data (i32.const 320) "maximum include depth reached\n")
  (data (i32.const 352) "illegal constant redefinition\n")
  (data (i32.const 384) "illegal macro redefinition\n")
  (data (i32.const 416) "cannot read file\n")

  (global $dst (mut i32) (i32.const 0x50000))
  (global $heap (mut i32) (i32.const 0x10000))
  (global $rp (mut i32) (i32.const 0))
  (global $rl (mut i32) (i32.const 0))
  (global $nconst (mut i32) (i32.const 0))
  (global $nmacro (mut i32) (i32.const 0))
  ;; results of $match_include / $match_define
  (global $np (mut i32) (i32.const 0))
  (global $nl (mut i32) (i32.const 0))
  (global $pp (mut i32) (i32.const 0))
  (global $pl (mut i32) (i32.const 0))
  (global $has (mut i32) (i32.const 0))
  (global $ep (mut i32) (i32.const 0))
  (global $el (mut i32) (i32.const 0))

  (func $fail (param $msg i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $msg))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 2) (i32.const 0) (i32.const 1) (i32.const 8)))
    (call $proc_exit (i32.const 1)))

  (func $b (param $p i32) (param $i i32) (result i32)
    (i32.load8_u (i32.add (local.get $p) (local.get $i))))

  (func $isword (param $c i32) (result i32)
    (i32.or
      (i32.or
        (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
        (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90))))
      (i32.or
        (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
        (i32.eq (local.get $c) (i32.const 95)))))

  (func $isidstart (param $c i32) (result i32)
    (i32.and (call $isword (local.get $c))
             (i32.eqz (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57))))))

  ;; word characters, '.', ',', space, tab
  (func $isparam (param $c i32) (result i32)
    (i32.or (call $isword (local.get $c))
      (i32.or
        (i32.or (i32.eq (local.get $c) (i32.const 46)) (i32.eq (local.get $c) (i32.const 44)))
        (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9))))))

  (func $isblank (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9))))

  (func $putc (param $c i32)
    (i32.store8 (global.get $dst) (local.get $c))
    (global.set $dst (i32.add (global.get $dst) (i32.const 1))))

  (func $put (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $streq (param $p1 i32) (param $l1 i32) (param $p2 i32) (param $l2 i32) (result i32)
    (local $i i32)
    (if (i32.ne (local.get $l1) (local.get $l2)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $l1)))
        (if (i32.ne (call $b (local.get $p1) (local.get $i)) (call $b (local.get $p2) (local.get $i)))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  (func $starts_with (param $p i32) (param $l i32) (param $lit i32) (param $ll i32) (result i32)
    (if (i32.lt_u (local.get $l) (local.get $ll)) (then (return (i32.const 0))))
    (call $streq (local.get $p) (local.get $ll) (local.get $lit) (local.get $ll)))

  ;; reads the whole file at [path, path+plen) from the preopened directory into the heap; sets $rp, $rl
  (func $read_file (param $path i32) (param $plen i32)
    (local $fd i32) (local $start i32) (local $n i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $path) (local.get $plen) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (call $fail (i32.const 416) (i32.const 17))))
    (local.set $fd (i32.load (i32.const 12)))
    (local.set $start (global.get $heap))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (global.get $heap))
        (i32.store (i32.const 4) (i32.const 65536))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $heap (i32.add (global.get $heap) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))
    (global.set $rp (local.get $start))
    (global.set $rl (i32.sub (global.get $heap) (local.get $start))))

  ;; number of comma separated pieces in [p, p+l): commas + 1
  (func $count_pieces (param $p i32) (param $l i32) (result i32)
    (local $i i32) (local $k i32)
    (local.set $k (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $l)))
        (if (i32.eq (call $b (local.get $p) (local.get $i)) (i32.const 44))
          (then (local.set $k (i32.add (local.get $k) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $k))

  ;; the k-th comma separated piece of [p, p+l), trimmed of spaces and tabs; sets $rp, $rl
  (func $nth (param $p i32) (param $l i32) (param $k i32)
    (local $s i32) (local $e i32) (local $i i32) (local $idx i32)
    (local.set $e (local.get $l))
    (block $done
      (loop $next
        (if (i32.or (i32.eq (local.get $i) (local.get $l))
                    (i32.eq (call $b (local.get $p) (local.get $i)) (i32.const 44)))
          (then
            (if (i32.eq (local.get $idx) (local.get $k))
              (then (local.set $e (local.get $i)) (br $done)))
            (local.set $idx (i32.add (local.get $idx) (i32.const 1)))
            (local.set $s (i32.add (local.get $i) (i32.const 1)))))
        (br_if $done (i32.ge_u (local.get $i) (local.get $l)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.lt_u (local.get $idx) (local.get $k)) (then (local.set $s (local.get $l)) (local.set $e (local.get $l))))
    (block $t1
      (loop $l1
        (br_if $t1 (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $t1 (i32.eqz (call $isblank (call $b (local.get $p) (local.get $s)))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $l1)))
    (block $t2
      (loop $l2
        (br_if $t2 (i32.le_u (local.get $e) (local.get $s)))
        (br_if $t2 (i32.eqz (call $isblank (call $b (local.get $p) (i32.sub (local.get $e) (i32.const 1))))))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $l2)))
    (global.set $rp (i32.add (local.get $p) (local.get $s)))
    (global.set $rl (i32.sub (local.get $e) (local.get $s))))

  ;; constant named [p, p+l): sets $rp/$rl to its text and returns 1, or returns 0
  (func $lookup_const (param $p i32) (param $l i32) (result i32)
    (local $i i32) (local $e i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $nconst)))
        (local.set $e (i32.add (i32.const 0x30000) (i32.shl (local.get $i) (i32.const 4))))
        (if (call $streq (local.get $p) (local.get $l) (i32.load (local.get $e)) (i32.load offset=4 (local.get $e)))
          (then
            (global.set $rp (i32.load offset=8 (local.get $e)))
            (global.set $rl (i32.load offset=12 (local.get $e)))
            (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; address of the macro table entry named [p, p+l), or 0
  (func $lookup_macro (param $p i32) (param $l i32) (result i32)
    (local $i i32) (local $e i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $nmacro)))
        (local.set $e (i32.add (i32.const 0x31000) (i32.mul (local.get $i) (i32.const 24))))
        (if (call $streq (local.get $p) (local.get $l) (i32.load (local.get $e)) (i32.load offset=4 (local.get $e)))
          (then (return (local.get $e))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; Writes text with every whole word replaced. mode 0: by the call's argument when the word is one of the macro's
  ;; parameters (macro params [mp, mp+ml), call arguments [cp, cp+cl)); mode 1: by the constant of that name.
  (func $map_words (param $tp i32) (param $tl i32) (param $mode i32)
                   (param $mp i32) (param $ml i32) (param $cp i32) (param $cl i32)
    (local $i i32) (local $j i32) (local $k i32) (local $w i32) (local $wl i32) (local $found i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $tl)))
        (if (call $isword (call $b (local.get $tp) (local.get $i)))
          (then
            (local.set $j (local.get $i))
            (block $wend
              (loop $wl
                (br_if $wend (i32.ge_u (local.get $j) (local.get $tl)))
                (br_if $wend (i32.eqz (call $isword (call $b (local.get $tp) (local.get $j)))))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br $wl)))
            (local.set $w (i32.add (local.get $tp) (local.get $i)))
            (local.set $wl (i32.sub (local.get $j) (local.get $i)))
            (local.set $found (i32.const 0))
            (if (i32.eqz (local.get $mode))
              (then
                (local.set $k (call $count_pieces (local.get $mp) (local.get $ml)))
                (block $pdone
                  (loop $pk
                    (br_if $pdone (i32.eqz (local.get $k)))
                    (local.set $k (i32.sub (local.get $k) (i32.const 1)))
                    (call $nth (local.get $mp) (local.get $ml) (local.get $k))
                    (if (call $streq (global.get $rp) (global.get $rl) (local.get $w) (local.get $wl))
                      (then
                        (call $nth (local.get $cp) (local.get $cl) (local.get $k))
                        (call $put (global.get $rp) (global.get $rl))
                        (local.set $found (i32.const 1))
                        (br $pdone)))
                    (br $pk))))
              (else
                (if (call $lookup_const (local.get $w) (local.get $wl))
                  (then
                    (call $put (global.get $rp) (global.get $rl))
                    (local.set $found (i32.const 1))))))
            (if (i32.eqz (local.get $found)) (then (call $put (local.get $w) (local.get $wl))))
            (local.set $i (local.get $j)))
          (else
            (call $putc (call $b (local.get $tp) (local.get $i)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))))
        (br $next))))

  (func $expand_call (param $np i32) (param $nl i32) (param $pp i32) (param $pl i32) (param $op i32) (param $ol i32)
    (local $m i32) (local $save i32) (local $len i32)
    (local.set $m (call $lookup_macro (local.get $np) (local.get $nl)))
    (if (i32.eqz (local.get $m))
      (then (call $put (local.get $op) (local.get $ol)) (return)))
    (if (i32.ne (call $count_pieces (local.get $pp) (local.get $pl))
                (call $count_pieces (i32.load offset=16 (local.get $m)) (i32.load offset=20 (local.get $m))))
      (then (call $put (local.get $op) (local.get $ol)) (return)))
    (local.set $save (global.get $dst))
    (global.set $dst (i32.const 0x60000))
    (call $map_words (i32.load offset=8 (local.get $m)) (i32.load offset=12 (local.get $m)) (i32.const 0)
                     (i32.load offset=16 (local.get $m)) (i32.load offset=20 (local.get $m))
                     (local.get $pp) (local.get $pl))
    (local.set $len (i32.sub (global.get $dst) (i32.const 0x60000)))
    (global.set $dst (i32.const 0x70000))
    (call $map_words (i32.const 0x60000) (local.get $len) (i32.const 1) (i32.const 0) (i32.const 0) (i32.const 0) (i32.const 0))
    (local.set $len (i32.sub (global.get $dst) (i32.const 0x70000)))
    (global.set $dst (local.get $save))
    (call $put (i32.const 0x70000) (local.get $len)))

  ;; text with every valid #name(args)# replaced, written to the output
  (func $expand_literal (param $lp i32) (param $ll i32)
    (local $i i32) (local $j i32) (local $b i32) (local $c i32) (local $np i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $ll)))
        (local.set $c (call $b (local.get $lp) (local.get $i)))
        (if (i32.eq (local.get $c) (i32.const 35))
          (then
            (local.set $j (i32.add (local.get $i) (i32.const 1)))
            (if (i32.and (i32.lt_u (local.get $j) (local.get $ll))
                         (call $isidstart (call $b (local.get $lp) (local.get $j))))
              (then
                (block $nend
                  (loop $nl
                    (br_if $nend (i32.ge_u (local.get $j) (local.get $ll)))
                    (br_if $nend (i32.eqz (call $isword (call $b (local.get $lp) (local.get $j)))))
                    (local.set $j (i32.add (local.get $j) (i32.const 1)))
                    (br $nl)))
                (local.set $np (i32.add (local.get $lp) (i32.add (local.get $i) (i32.const 1))))
                (if (i32.and (i32.lt_u (local.get $j) (local.get $ll))
                             (i32.eq (call $b (local.get $lp) (local.get $j)) (i32.const 40)))
                  (then
                    (local.set $j (i32.add (local.get $j) (i32.const 1)))
                    (local.set $b (local.get $j))
                    (block $pend
                      (loop $pl
                        (br_if $pend (i32.ge_u (local.get $j) (local.get $ll)))
                        (br_if $pend (i32.eqz (call $isparam (call $b (local.get $lp) (local.get $j)))))
                        (local.set $j (i32.add (local.get $j) (i32.const 1)))
                        (br $pl)))
                    (if (i32.and
                          (i32.lt_u (i32.add (local.get $j) (i32.const 1)) (local.get $ll))
                          (i32.and
                            (i32.eq (call $b (local.get $lp) (local.get $j)) (i32.const 41))
                            (i32.eq (call $b (local.get $lp) (i32.add (local.get $j) (i32.const 1))) (i32.const 35))))
                      (then
                        (call $expand_call
                          (local.get $np)
                          (i32.sub (i32.sub (i32.add (local.get $lp) (local.get $b)) (i32.const 1)) (local.get $np))
                          (i32.add (local.get $lp) (local.get $b))
                          (i32.sub (local.get $j) (local.get $b))
                          (i32.add (local.get $lp) (local.get $i))
                          (i32.sub (i32.add (local.get $j) (i32.const 2)) (local.get $i)))
                        (local.set $i (i32.add (local.get $j) (i32.const 2)))
                        (br $next)))))))
            (call $putc (i32.const 35))
            (local.set $i (i32.add (local.get $i) (i32.const 1))))
          (else
            (call $putc (local.get $c))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))))
        (br $next))))

  ;; #include "file" with only blanks after it: sets $np/$nl to the file name and returns 1, or returns 0
  (func $match_include (param $lp i32) (param $ll i32) (result i32)
    (local $i i32) (local $s i32)
    (if (i32.eqz (call $starts_with (local.get $lp) (local.get $ll) (i32.const 288) (i32.const 8)))
      (then (return (i32.const 0))))
    (local.set $i (i32.const 8))
    (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                (i32.eqz (call $isblank (call $b (local.get $lp) (local.get $i)))))
      (then (return (i32.const 0))))
    (block $d1 (loop $l1
      (br_if $d1 (i32.ge_u (local.get $i) (local.get $ll)))
      (br_if $d1 (i32.eqz (call $isblank (call $b (local.get $lp) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l1)))
    (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                (i32.ne (call $b (local.get $lp) (local.get $i)) (i32.const 34)))
      (then (return (i32.const 0))))
    (local.set $i (i32.add (local.get $i) (i32.const 1)))
    (local.set $s (local.get $i))
    (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                (i32.eqz (call $isidstart (call $b (local.get $lp) (local.get $i)))))
      (then (return (i32.const 0))))
    (block $d2 (loop $l2
      (br_if $d2 (i32.ge_u (local.get $i) (local.get $ll)))
      (br_if $d2 (i32.eqz (i32.or (call $isword (call $b (local.get $lp) (local.get $i)))
                                  (i32.or (i32.eq (call $b (local.get $lp) (local.get $i)) (i32.const 46))
                                          (i32.eq (call $b (local.get $lp) (local.get $i)) (i32.const 47))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l2)))
    (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                (i32.ne (call $b (local.get $lp) (local.get $i)) (i32.const 34)))
      (then (return (i32.const 0))))
    (global.set $np (i32.add (local.get $lp) (local.get $s)))
    (global.set $nl (i32.sub (local.get $i) (local.get $s)))
    (local.set $i (i32.add (local.get $i) (i32.const 1)))
    (block $d3 (loop $l3
      (br_if $d3 (i32.ge_u (local.get $i) (local.get $ll)))
      (br_if $d3 (i32.eqz (call $isblank (call $b (local.get $lp) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l3)))
    (i32.eq (local.get $i) (local.get $ll)))

  ;; #define NAME EXPR or #define NAME(PARAMS) EXPR: sets $np/$nl (name), $pp/$pl/$has (params), $ep/$el (expr); returns 1 or 0
  (func $match_define (param $lp i32) (param $ll i32) (result i32)
    (local $i i32) (local $s i32)
    (if (i32.eqz (call $starts_with (local.get $lp) (local.get $ll) (i32.const 304) (i32.const 7)))
      (then (return (i32.const 0))))
    (local.set $i (i32.const 7))
    (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                (i32.eqz (call $isblank (call $b (local.get $lp) (local.get $i)))))
      (then (return (i32.const 0))))
    (block $d1 (loop $l1
      (br_if $d1 (i32.ge_u (local.get $i) (local.get $ll)))
      (br_if $d1 (i32.eqz (call $isblank (call $b (local.get $lp) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l1)))
    (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                (i32.eqz (call $isidstart (call $b (local.get $lp) (local.get $i)))))
      (then (return (i32.const 0))))
    (local.set $s (local.get $i))
    (block $d2 (loop $l2
      (br_if $d2 (i32.ge_u (local.get $i) (local.get $ll)))
      (br_if $d2 (i32.eqz (call $isword (call $b (local.get $lp) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l2)))
    (global.set $np (i32.add (local.get $lp) (local.get $s)))
    (global.set $nl (i32.sub (local.get $i) (local.get $s)))
    (global.set $has (i32.const 0))
    (global.set $pp (local.get $lp))
    (global.set $pl (i32.const 0))
    (if (i32.and (i32.lt_u (local.get $i) (local.get $ll))
                 (i32.eq (call $b (local.get $lp) (local.get $i)) (i32.const 40)))
      (then
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (local.set $s (local.get $i))
        (block $d3 (loop $l3
          (br_if $d3 (i32.ge_u (local.get $i) (local.get $ll)))
          (br_if $d3 (i32.eqz (call $isparam (call $b (local.get $lp) (local.get $i)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $l3)))
        (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                    (i32.ne (call $b (local.get $lp) (local.get $i)) (i32.const 41)))
          (then (return (i32.const 0))))
        (global.set $pp (i32.add (local.get $lp) (local.get $s)))
        (global.set $pl (i32.sub (local.get $i) (local.get $s)))
        (global.set $has (i32.const 1))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))))
    (if (i32.or (i32.ge_u (local.get $i) (local.get $ll))
                (i32.ne (call $b (local.get $lp) (local.get $i)) (i32.const 32)))
      (then (return (i32.const 0))))
    (block $d4 (loop $l4
      (br_if $d4 (i32.ge_u (local.get $i) (local.get $ll)))
      (br_if $d4 (i32.ne (call $b (local.get $lp) (local.get $i)) (i32.const 32)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l4)))
    (global.set $ep (i32.add (local.get $lp) (local.get $i)))
    (global.set $el (i32.sub (local.get $ll) (local.get $i)))
    (i32.const 1))

  (func $preprocess (param $sp i32) (param $sl i32) (param $depth i32)
    (local $p i32) (local $end i32) (local $ls i32) (local $le i32) (local $e i32)
    (local.set $p (local.get $sp))
    (local.set $end (i32.add (local.get $sp) (local.get $sl)))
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
        (if (i32.lt_u (local.get $p) (local.get $end))
          (then (local.set $p (i32.add (local.get $p) (i32.const 1)))))
        (if (call $match_include (local.get $ls) (i32.sub (local.get $le) (local.get $ls)))
          (then
            (if (i32.gt_u (i32.add (local.get $depth) (i32.const 1)) (i32.const 5))
              (then (call $fail (i32.const 320) (i32.const 30))))
            (call $read_file (global.get $np) (global.get $nl))
            (call $preprocess (global.get $rp) (global.get $rl) (i32.add (local.get $depth) (i32.const 1))))
          (else
            (if (call $match_define (local.get $ls) (i32.sub (local.get $le) (local.get $ls)))
              (then
                (if (global.get $has)
                  (then
                    (if (call $lookup_macro (global.get $np) (global.get $nl))
                      (then (call $fail (i32.const 384) (i32.const 27))))
                    (local.set $e (i32.add (i32.const 0x31000) (i32.mul (global.get $nmacro) (i32.const 24))))
                    (i32.store (local.get $e) (global.get $np))
                    (i32.store offset=4 (local.get $e) (global.get $nl))
                    (i32.store offset=8 (local.get $e) (global.get $ep))
                    (i32.store offset=12 (local.get $e) (global.get $el))
                    (i32.store offset=16 (local.get $e) (global.get $pp))
                    (i32.store offset=20 (local.get $e) (global.get $pl))
                    (global.set $nmacro (i32.add (global.get $nmacro) (i32.const 1))))
                  (else
                    (if (call $lookup_const (global.get $np) (global.get $nl))
                      (then (call $fail (i32.const 352) (i32.const 30))))
                    (local.set $e (i32.add (i32.const 0x30000) (i32.shl (global.get $nconst) (i32.const 4))))
                    (i32.store (local.get $e) (global.get $np))
                    (i32.store offset=4 (local.get $e) (global.get $nl))
                    (i32.store offset=8 (local.get $e) (global.get $ep))
                    (i32.store offset=12 (local.get $e) (global.get $el))
                    (global.set $nconst (i32.add (global.get $nconst) (i32.const 1))))))
              (else
                (call $expand_literal (local.get $ls) (i32.sub (local.get $le) (local.get $ls)))
                (if (i32.lt_u (local.get $le) (local.get $end))
                  (then (call $putc (i32.const 10))))))))
        (br $line))))

  (func $main (export "_start")
    (local $path i32) (local $plen i32)
    ;; argv[1] names the input file, when given
    (local.set $path (i32.const 256))
    (local.set $plen (i32.const 13))
    (drop (call $args_sizes_get (i32.const 16) (i32.const 20)))
    (drop (call $args_get (i32.const 512) (i32.const 640)))
    (if (i32.gt_u (i32.load (i32.const 16)) (i32.const 1))
      (then
        (local.set $path (i32.load (i32.const 516)))
        (local.set $plen (i32.const 0))
        (block $end
          (loop $len
            (br_if $end (i32.eqz (i32.load8_u (i32.add (local.get $path) (local.get $plen)))))
            (local.set $plen (i32.add (local.get $plen) (i32.const 1)))
            (br $len)))))
    (call $read_file (local.get $path) (local.get $plen))
    (call $preprocess (global.get $rp) (global.get $rl) (i32.const 0))
    (i32.store (i32.const 0) (i32.const 0x50000))
    (i32.store (i32.const 4) (i32.sub (global.get $dst) (i32.const 0x50000)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
