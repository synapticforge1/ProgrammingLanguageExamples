;; Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
;; Transliterated from main_rs.rs (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. fixed data
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  ;; scores (i32 x 7) at 1024: 44, 42, 42, 41, 41, 41, 39
  (data (i32.const 1024) "\2c\00\00\00\2a\00\00\00\2a\00\00\00\29\00\00\00\29\00\00\00\29\00\00\00\27\00\00\00")
  ;; competitor names in 16-byte NUL-padded slots at 1088
  (data (i32.const 1088)
    ;; Solomon
    "\53\6f\6c\6f\6d\6f\6e\00\00\00\00\00\00\00\00\00"
    ;; Jason
    "\4a\61\73\6f\6e\00\00\00\00\00\00\00\00\00\00\00"
    ;; Errol
    "\45\72\72\6f\6c\00\00\00\00\00\00\00\00\00\00\00"
    ;; Garry
    "\47\61\72\72\79\00\00\00\00\00\00\00\00\00\00\00"
    ;; Bernard
    "\42\65\72\6e\61\72\64\00\00\00\00\00\00\00\00\00"
    ;; Barry
    "\42\61\72\72\79\00\00\00\00\00\00\00\00\00\00\00"
    ;; Stephen
    "\53\74\65\70\68\65\6e\00\00\00\00\00\00\00\00\00")
  ;; method names in 8-byte slots at 1216
  (data (i32.const 1216)
    ;; scRank
    "\73\63\52\61\6e\6b\00\00"
    ;; mcRank
    "\6d\63\52\61\6e\6b\00\00"
    ;; dRank
    "\64\52\61\6e\6b\00\00\00"
    ;; oRank
    "\6f\52\61\6e\6b\00\00\00"
    ;; fRank
    "\66\52\61\6e\6b\00\00\00")
  (data (i32.const 1280) "\0a\53\63\6f\72\65\73\20\74\6f\20\62\65\20\72\61\6e\6b\65\64\20\28\62\65\73\74\20\66\69\72\73\74\29\3a\0a\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 1328) "\20\20\20\20\20\20\20\20\00\00\00\00\00\00\00\00")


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

  (func $score (param $i i32) (result i32) (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))
  (func $spaces (param $n i32)
    (loop $l
      (call $putc (i32.const 32))
      (local.set $n (i32.sub (local.get $n) (i32.const 1)))
      (br_if $l (i32.gt_s (local.get $n) (i32.const 0)))))
  ;; prints "<score>, '<name>']" tail of a result line is "[44, 'Solomon']"
  (func $put_entry (param $i i32)
    (call $putc (i32.const 91)) ;; [
    (call $put_int (call $score (local.get $i)))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $putc (i32.const 39))
    (call $put_str (i32.add (i32.const 1088) (i32.mul (local.get $i) (i32.const 16))))
    (call $putc (i32.const 39)) (call $putc (i32.const 93)) (call $putc (i32.const 10)))

  (func (export "_start") (local $m i32) (local $i i32) (local $lo i32) (local $hi i32) (local $dense i32) (local $r i32)
    (call $put_str (i32.const 1280))
    (block $d0 (loop $l0
      (br_if $d0 (i32.ge_s (local.get $i) (i32.const 7)))
      (call $put_str (i32.const 1328))
      (call $put_int (call $score (local.get $i)))
      (call $putc (i32.const 32))
      (call $put_str (i32.add (i32.const 1088) (i32.mul (local.get $i) (i32.const 16))))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l0)))
    (block $dm (loop $lm
      (br_if $dm (i32.ge_s (local.get $m) (i32.const 5)))
      (call $putc (i32.const 10))
      (call $put_str (i32.add (i32.const 1216) (i32.mul (local.get $m) (i32.const 8))))
      (call $putc (i32.const 58)) (call $putc (i32.const 10))
      (local.set $dense (i32.const 0))
      (local.set $i (i32.const 0))
      (block $di (loop $li
        (br_if $di (i32.ge_s (local.get $i) (i32.const 7)))
        ;; tied run [lo, hi]
        (local.set $lo (local.get $i))
        (local.set $hi (local.get $i))
        (block $a (loop $la
          (br_if $a (i32.le_s (local.get $lo) (i32.const 0)))
          (br_if $a (i32.ne (call $score (i32.sub (local.get $lo) (i32.const 1))) (call $score (local.get $i))))
          (local.set $lo (i32.sub (local.get $lo) (i32.const 1)))
          (br $la)))
        (block $b (loop $lb
          (br_if $b (i32.ge_s (local.get $hi) (i32.const 6)))
          (br_if $b (i32.ne (call $score (i32.add (local.get $hi) (i32.const 1))) (call $score (local.get $i))))
          (local.set $hi (i32.add (local.get $hi) (i32.const 1)))
          (br $lb)))
        (if (i32.eq (local.get $i) (local.get $lo)) (then (local.set $dense (i32.add (local.get $dense) (i32.const 1)))))
        (if (i32.eq (local.get $m) (i32.const 4))
          (then
            ;; fractional: (lo + hi + 2) / 2 with .0 or .5
            (local.set $r (i32.add (i32.add (local.get $lo) (local.get $hi)) (i32.const 2)))
            (call $spaces (i32.const 2))
            (call $put_int (i32.shr_u (local.get $r) (i32.const 1)))
            (call $putc (i32.const 46))
            (call $putc (select (i32.const 53) (i32.const 48) (i32.and (local.get $r) (i32.const 1)))))
          (else
            (local.set $r (local.get $i))
            (if (i32.eq (local.get $m) (i32.const 0)) (then (local.set $r (local.get $lo))))
            (if (i32.eq (local.get $m) (i32.const 1)) (then (local.set $r (local.get $hi))))
            (if (i32.eq (local.get $m) (i32.const 2)) (then (local.set $r (i32.sub (local.get $dense) (i32.const 1)))))
            (call $spaces (i32.const 4))
            (call $put_int (i32.add (local.get $r) (i32.const 1)))))
        (call $putc (i32.const 44)) (call $putc (i32.const 32))
        (call $put_entry (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
      (local.set $m (i32.add (local.get $m) (i32.const 1)))
      (br $lm)))
    (call $flush)))
