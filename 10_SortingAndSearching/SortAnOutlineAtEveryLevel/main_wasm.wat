;; Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. unused
  ;;   8192..   node table (16 bytes each: text ptr, text len, level, parent)
  ;;   9216..   scratch stack for child index lists; 16384.. strings
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $indent_ptr (mut i32) (i32.const 0))
  (global $ilen (mut i32) (i32.const 0))
  (global $count (mut i32) (i32.const 0))
  (global $errline (mut i32) (i32.const 0))
  (global $sp (mut i32) (i32.const 9216))

  ;; spaces
  (data (i32.const 16384) "\0a\7a\65\74\61\0a\20\20\20\20\62\65\74\61\0a\20\20\20\20\67\61\6d\6d\61\0a\20\20\20\20\20\20\20\20\6c\61\6d\62\64\61\0a\20\20\20\20\20\20\20\20\6b\61\70\70\61\0a\20\20\20\20\20\20\20\20\6d\75\0a\20\20\20\20\64\65\6c\74\61\0a\61\6c\70\68\61\0a\20\20\20\20\74\68\65\74\61\0a\20\20\20\20\69\6f\74\61\0a\20\20\20\20\65\70\73\69\6c\6f\6e\00")
  ;; tabs
  (data (i32.const 16496) "\0a\7a\65\74\61\0a\09\67\61\6d\6d\61\0a\09\09\6d\75\0a\09\09\6c\61\6d\62\64\61\0a\09\09\6b\61\70\70\61\0a\09\64\65\6c\74\61\0a\09\62\65\74\61\0a\61\6c\70\68\61\0a\09\74\68\65\74\61\0a\09\69\6f\74\61\0a\09\65\70\73\69\6c\6f\6e\00")
  ;; bad1
  (data (i32.const 16576) "\0a\61\6c\70\68\61\0a\20\20\20\20\65\70\73\69\6c\6f\6e\0a\09\69\6f\74\61\0a\20\20\20\20\74\68\65\74\61\0a\7a\65\74\61\0a\20\20\20\20\62\65\74\61\0a\20\20\20\20\64\65\6c\74\61\0a\20\20\20\20\67\61\6d\6d\61\0a\20\20\20\20\09\6b\61\70\70\61\0a\20\20\20\20\20\20\20\20\6c\61\6d\62\64\61\0a\20\20\20\20\20\20\20\20\6d\75\00")
  ;; bad2
  (data (i32.const 16688) "\0a\7a\65\74\61\0a\20\20\20\20\62\65\74\61\0a\20\20\20\67\61\6d\6d\61\0a\20\20\20\20\20\20\20\20\6c\61\6d\62\64\61\0a\20\20\20\20\20\20\20\20\20\6b\61\70\70\61\0a\20\20\20\20\20\20\20\20\6d\75\0a\20\20\20\20\64\65\6c\74\61\0a\61\6c\70\68\61\0a\20\20\20\20\74\68\65\74\61\0a\20\20\20\20\69\6f\74\61\0a\20\20\20\20\65\70\73\69\6c\6f\6e\00")
  ;; t_given_spaces
  (data (i32.const 16800) "\47\69\76\65\6e\20\74\68\65\20\74\65\78\74\20\63\6f\6e\74\61\69\6e\69\6e\67\20\73\70\61\63\65\73\3a\20\00")
  ;; t_given_tabs
  (data (i32.const 16840) "\47\69\76\65\6e\20\74\68\65\20\74\65\78\74\20\63\6f\6e\74\61\69\6e\69\6e\67\20\74\61\62\73\3a\20\00")
  ;; t_asc
  (data (i32.const 16880) "\54\68\65\20\61\73\63\65\6e\64\69\6e\67\20\73\6f\72\74\65\64\20\74\65\78\74\20\69\73\3a\20\00")
  ;; t_desc
  (data (i32.const 16912) "\54\68\65\20\64\65\73\63\65\6e\64\69\6e\67\20\73\6f\72\74\65\64\20\74\65\78\74\20\69\73\3a\20\00")
  ;; t_try1
  (data (i32.const 16944) "\54\72\79\69\6e\67\20\74\6f\20\70\61\72\73\65\20\74\68\65\20\66\69\72\73\74\20\62\61\64\20\6f\75\74\6c\69\6e\65\3a\0a\00")
  ;; t_try2
  (data (i32.const 16984) "\54\72\79\69\6e\67\20\74\6f\20\70\61\72\73\65\20\74\68\65\20\73\65\63\6f\6e\64\20\62\61\64\20\6f\75\74\6c\69\6e\65\3a\0a\00")
  ;; t_mixed
  (data (i32.const 17032) "\45\72\72\6f\72\3a\20\4d\69\78\65\64\20\74\61\62\73\20\61\6e\64\20\73\70\61\63\65\73\20\61\72\65\20\6e\6f\74\20\61\6c\6c\6f\77\65\64\0a\00")
  ;; t_invalid
  (data (i32.const 17080) "\45\72\72\6f\72\3a\20\49\6e\76\61\6c\69\64\20\69\6e\64\65\6e\74\61\74\69\6f\6e\20\6f\6e\20\6c\69\6e\65\20\00")
  ;; one_space
  (data (i32.const 17120) "\20\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  ;; print a NUL-terminated string
  (func $put_str (param $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $s))))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  ;; 1 if the two NUL-terminated strings are equal
  (func $streq (param $a i32) (param $b i32) (result i32)
    (block $ne
      (loop $next
        (br_if $ne (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))))
        (if (i32.eqz (i32.load8_u (local.get $a))) (then (return (i32.const 1))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; print a non-negative f64 with up to 2 decimals, trailing zeros trimmed
  (func $put_f64 (param $v f64) (local $n i32)
    (local.set $n (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 100)))))
    (call $put_int (i32.div_u (local.get $n) (i32.const 100)))
    (if (i32.rem_u (local.get $n) (i32.const 100))
      (then
        (call $putc (i32.const 46)) ;; '.'
        (call $putc (i32.add (i32.const 48) (i32.div_u (i32.rem_u (local.get $n) (i32.const 100)) (i32.const 10))))
        (if (i32.rem_u (local.get $n) (i32.const 10))
          (then (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $put_n (param $p i32) (param $n i32)
    (block $d (loop $l
      (br_if $d (i32.le_s (local.get $n) (i32.const 0)))
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (local.set $n (i32.sub (local.get $n) (i32.const 1)))
      (br $l))))

  ;; end of the line starting at $s: address of '\n' or NUL
  (func $line_end (param $s i32) (result i32)
    (block $d (loop $l
      (br_if $d (i32.eqz (i32.load8_u (local.get $s))))
      (br_if $d (i32.eq (i32.load8_u (local.get $s)) (i32.const 10)))
      (local.set $s (i32.add (local.get $s) (i32.const 1)))
      (br $l)))
    (local.get $s))

  ;; number of leading blanks (space or tab) of the line [s, e)
  (func $blanks (param $s i32) (param $e i32) (result i32) (local $n i32)
    (block $d (loop $l
      (br_if $d (i32.ge_u (i32.add (local.get $s) (local.get $n)) (local.get $e)))
      (br_if $d (i32.and (i32.ne (i32.load8_u (i32.add (local.get $s) (local.get $n))) (i32.const 32))
                         (i32.ne (i32.load8_u (i32.add (local.get $s) (local.get $n))) (i32.const 9))))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br $l)))
    (local.get $n))

  (func $node (param $k i32) (result i32) (i32.add (i32.const 8192) (i32.shl (local.get $k) (i32.const 4))))

  ;; 1 if the byte range contains $c
  (func $has (param $p i32) (param $n i32) (param $c i32) (result i32)
    (block $d (loop $l
      (br_if $d (i32.le_s (local.get $n) (i32.const 0)))
      (if (i32.eq (i32.load8_u (local.get $p)) (local.get $c)) (then (return (i32.const 1))))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (local.set $n (i32.sub (local.get $n) (i32.const 1)))
      (br $l)))
    (i32.const 0))

  ;; parse the outline text; 0 = ok, 1 = mixed tabs and spaces, 2 = invalid indentation (line in $errline)
  (func $parse (param $text i32) (result i32)
    (local $s i32) (local $e i32) (local $b i32) (local $i i32) (local $cur i32) (local $prev i32)
    (local $parent i32) (local $k i32) (local $n i32)
    (global.set $indent_ptr (i32.const 0))
    (global.set $ilen (i32.const 0))
    ;; first indent: the blanks of the first line that has any
    (local.set $s (local.get $text))
    (block $found (loop $scan
      (local.set $e (call $line_end (local.get $s)))
      (local.set $b (call $blanks (local.get $s) (local.get $e)))
      (if (i32.gt_s (local.get $b) (i32.const 0))
        (then
          (global.set $indent_ptr (local.get $s))
          (global.set $ilen (local.get $b))
          (br $found)))
      (br_if $found (i32.eqz (i32.load8_u (local.get $e))))
      (local.set $s (i32.add (local.get $e) (i32.const 1)))
      (br $scan)))
    (if (i32.eqz (global.get $ilen))
      (then (global.set $indent_ptr (i32.const 17120)) (global.set $ilen (i32.const 0))))
    (if (i32.and (call $has (global.get $indent_ptr) (global.get $ilen) (i32.const 32))
                 (call $has (global.get $indent_ptr) (global.get $ilen) (i32.const 9)))
      (then (return (i32.const 1))))
    (if (i32.eqz (global.get $ilen)) ;; default indent: four spaces
      (then (global.set $indent_ptr (i32.const 16800)) (global.set $ilen (i32.const 0))
            (global.set $indent_ptr (i32.const 20000))
            (i64.store (i32.const 20000) (i64.const 0x20202020))
            (global.set $ilen (i32.const 4))))
    ;; root node
    (i32.store (call $node (i32.const 0)) (i32.const 0))
    (i32.store offset=4 (call $node (i32.const 0)) (i32.const 0))
    (i32.store offset=8 (call $node (i32.const 0)) (i32.const 0))
    (i32.store offset=12 (call $node (i32.const 0)) (i32.const -1))
    (global.set $count (i32.const 1))
    (local.set $s (local.get $text))
    (block $done (loop $lines
      (local.set $e (call $line_end (local.get $s)))
      (local.set $b (call $blanks (local.get $s) (local.get $e)))
      (local.set $cur (i32.div_u (local.get $b) (global.get $ilen)))
      (if (i32.ne (i32.mul (local.get $cur) (global.get $ilen)) (local.get $b))
        (then (global.set $errline (local.get $i)) (return (i32.const 2))))
      (if (i32.gt_u (local.get $cur) (local.get $prev))
        (then (local.set $parent (local.get $i)))
        (else (if (i32.lt_u (local.get $cur) (local.get $prev))
          (then
            (local.set $parent (i32.const -1))
            (local.set $k (i32.sub (global.get $count) (i32.const 1)))
            (block $f (loop $back
              (br_if $f (i32.lt_s (local.get $k) (i32.const 0)))
              (if (i32.eq (i32.load offset=8 (call $node (local.get $k))) (local.get $cur))
                (then (local.set $parent (local.get $k)) (br $f)))
              (local.set $k (i32.sub (local.get $k) (i32.const 1)))
              (br $back)))))))
      (local.set $prev (local.get $cur))
      (local.set $n (call $node (global.get $count)))
      (if (i32.eq (local.get $b) (i32.sub (local.get $e) (local.get $s)))
        (then ;; all blank (or empty) line: content is a single space
          (i32.store (local.get $n) (i32.const 17120))
          (i32.store offset=4 (local.get $n) (i32.const 1)))
        (else
          (i32.store (local.get $n) (i32.add (local.get $s) (local.get $b)))
          (i32.store offset=4 (local.get $n) (i32.sub (i32.sub (local.get $e) (local.get $s)) (local.get $b)))))
      (i32.store offset=8 (local.get $n) (i32.add (local.get $cur) (i32.const 1)))
      (i32.store offset=12 (local.get $n) (local.get $parent))
      (global.set $count (i32.add (global.get $count) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $done (i32.eqz (i32.load8_u (local.get $e))))
      (local.set $s (i32.add (local.get $e) (i32.const 1)))
      (br $lines)))
    (i32.const 0))

  ;; bytewise compare of the texts of nodes $a and $b: <0, 0, >0
  (func $cmp (param $a i32) (param $b i32) (result i32)
    (local $pa i32) (local $pb i32) (local $la i32) (local $lb i32) (local $i i32) (local $d i32)
    (local.set $pa (i32.load (call $node (local.get $a))))
    (local.set $la (i32.load offset=4 (call $node (local.get $a))))
    (local.set $pb (i32.load (call $node (local.get $b))))
    (local.set $lb (i32.load offset=4 (call $node (local.get $b))))
    (block $d (loop $l
      (br_if $d (i32.or (i32.ge_s (local.get $i) (local.get $la)) (i32.ge_s (local.get $i) (local.get $lb))))
      (local.set $d (i32.sub (i32.load8_u (i32.add (local.get $pa) (local.get $i)))
                             (i32.load8_u (i32.add (local.get $pb) (local.get $i)))))
      (if (local.get $d) (then (return (local.get $d))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l)))
    (i32.sub (local.get $la) (local.get $lb)))

  ;; mode: 0 as given, 1 ascending, 2 descending
  (func $render (param $n i32) (param $mode i32)
    (local $kids i32) (local $nk i32) (local $i i32) (local $j i32) (local $key i32) (local $c i32) (local $nd i32)
    (local.set $nd (call $node (local.get $n)))
    (local.set $i (i32.load offset=8 (local.get $nd)))
    (block $d (loop $l
      (br_if $d (i32.le_s (local.get $i) (i32.const 0)))
      (call $put_n (global.get $indent_ptr) (global.get $ilen))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br $l)))
    (call $put_n (i32.load (local.get $nd)) (i32.load offset=4 (local.get $nd)))
    (call $putc (i32.const 10))
    ;; collect the children (indexes) on the scratch stack
    (local.set $kids (global.get $sp))
    (global.set $sp (i32.add (global.get $sp) (i32.const 128)))
    (local.set $i (i32.const 0))
    (block $d2 (loop $l2
      (br_if $d2 (i32.ge_s (local.get $i) (global.get $count)))
      (if (i32.eq (i32.load offset=12 (call $node (local.get $i))) (local.get $n))
        (then
          (i32.store (i32.add (local.get $kids) (i32.shl (local.get $nk) (i32.const 2))) (local.get $i))
          (local.set $nk (i32.add (local.get $nk) (i32.const 1)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l2)))
    ;; insertion sort
    (if (local.get $mode)
      (then
        (local.set $i (i32.const 1))
        (block $d3 (loop $l3
          (br_if $d3 (i32.ge_s (local.get $i) (local.get $nk)))
          (local.set $key (i32.load (i32.add (local.get $kids) (i32.shl (local.get $i) (i32.const 2)))))
          (local.set $j (i32.sub (local.get $i) (i32.const 1)))
          (block $d4 (loop $l4
            (br_if $d4 (i32.lt_s (local.get $j) (i32.const 0)))
            (local.set $c (call $cmp (i32.load (i32.add (local.get $kids) (i32.shl (local.get $j) (i32.const 2)))) (local.get $key)))
            (if (i32.eq (local.get $mode) (i32.const 2)) (then (local.set $c (i32.sub (i32.const 0) (local.get $c)))))
            (br_if $d4 (i32.le_s (local.get $c) (i32.const 0)))
            (i32.store (i32.add (local.get $kids) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2)))
                       (i32.load (i32.add (local.get $kids) (i32.shl (local.get $j) (i32.const 2)))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $l4)))
          (i32.store (i32.add (local.get $kids) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2))) (local.get $key))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $l3)))))
    (local.set $i (i32.const 0))
    (block $d5 (loop $l5
      (br_if $d5 (i32.ge_s (local.get $i) (local.get $nk)))
      (call $render (i32.load (i32.add (local.get $kids) (i32.shl (local.get $i) (i32.const 2)))) (local.get $mode))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l5)))
    (global.set $sp (local.get $kids)))

  (func $show (param $title i32) (param $mode i32)
    (call $put_str (local.get $title))
    (call $render (i32.const 0) (local.get $mode))
    (call $putc (i32.const 10)))

  (func $try_bad (param $text i32) (param $title i32)
    (local $r i32)
    (call $put_str (local.get $title))
    (local.set $r (call $parse (local.get $text)))
    (if (i32.eq (local.get $r) (i32.const 1)) (then (call $put_str (i32.const 17032))))
    (if (i32.eq (local.get $r) (i32.const 2))
      (then
        (call $put_str (i32.const 17080))
        (call $put_int (global.get $errline))
        (call $putc (i32.const 10)))))

  (func (export "_start")
    (drop (call $parse (i32.const 16384)))
    (call $show (i32.const 16800) (i32.const 0))
    (call $show (i32.const 16880) (i32.const 1))
    (call $show (i32.const 16912) (i32.const 2))
    (call $flush)
    (drop (call $parse (i32.const 16496)))
    (call $show (i32.const 16840) (i32.const 0))
    (call $show (i32.const 16880) (i32.const 1))
    (call $show (i32.const 16912) (i32.const 2))
    (call $flush)
    (call $try_bad (i32.const 16576) (i32.const 16944))
    (call $try_bad (i32.const 16688) (i32.const 16984))
    (call $flush)))
