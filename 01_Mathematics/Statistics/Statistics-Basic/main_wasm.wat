;; Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 14)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write      8..11  bytes-written result
  ;;   16..63    scratch for int->text   64..103  the 10 bins of the histogram (i32)
  ;;   128..     texts                   4096..   output buffer (flushed after each sample size)
  ;;   65536..   the numbers (up to 100000 f64)
  (global $out (mut i32) (i32.const 4096))
  (global $numbers i32 (i32.const 65536))

  (data (i32.const 128) "\n##\n## \00")
  (data (i32.const 144) " numbers\n##\n\00")
  (data (i32.const 160) "  Naive  method: sd: \00")
  (data (i32.const 192) "  Second method: sd: \00")
  (data (i32.const 224) ", mean: \00")

  ;; ---- the shared generator ----
  (global $state (mut i64) (i64.const 1))

  (func $next_number (result f64)
    (global.set $state
      (i64.rem_u (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (f64.div (f64.convert_i64_u (global.get $state)) (f64.const 2147483647)))

  ;; address of number i
  (func $at (param $i i32) (result i32)
    (i32.add (global.get $numbers) (i32.mul (local.get $i) (i32.const 8))))

  ;; ---- the two methods: standard deviation and mean of the first count numbers (count > 0) ----
  (func $sd1 (param $count i32) (result f64 f64)
    (local $i i32) (local $n f64) (local $mean f64) (local $sum f64) (local $d f64)
    (local.set $n (f64.convert_i32_u (local.get $count)))
    (loop $add
      (local.set $sum (f64.add (local.get $sum) (f64.load (call $at (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $add (i32.lt_u (local.get $i) (local.get $count))))
    (local.set $mean (f64.div (local.get $sum) (local.get $n)))
    (local.set $sum (f64.const 0))
    (local.set $i (i32.const 0))
    (loop $square
      (local.set $d (f64.sub (f64.load (call $at (local.get $i))) (local.get $mean)))
      (local.set $sum (f64.add (local.get $sum) (f64.mul (local.get $d) (local.get $d))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $square (i32.lt_u (local.get $i) (local.get $count))))
    (f64.sqrt (f64.div (local.get $sum) (local.get $n)))
    (local.get $mean))

  (func $sd2 (param $count i32) (result f64 f64)
    (local $i i32) (local $n f64) (local $x f64) (local $sx f64) (local $sxx f64)
    (loop $add
      (local.set $x (f64.load (call $at (local.get $i))))
      (local.set $sx (f64.add (local.get $sx) (local.get $x)))
      (local.set $sxx (f64.add (local.get $sxx) (f64.mul (local.get $x) (local.get $x))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $add (i32.lt_u (local.get $i) (local.get $count))))
    (local.set $n (f64.convert_i32_u (local.get $count)))
    (f64.div
      (f64.sqrt
        (f64.sub
          (f64.mul (local.get $n) (local.get $sxx))
          (f64.mul (local.get $sx) (local.get $sx))))
      (local.get $n))
    (f64.div (local.get $sx) (local.get $n)))

  (func $histogram (param $count i32)
    (local $i i32) (local $bin i32) (local $mx i32) (local $bar i32)
    (memory.fill (i32.const 64) (i32.const 0) (i32.const 40))
    ;; the bin of a number is its first decimal
    (loop $next
      (local.set $bin
        (i32.add (i32.const 64)
          (i32.mul (i32.const 4)
            (i32.trunc_f64_u (f64.mul (f64.load (call $at (local.get $i))) (f64.const 10))))))
      (i32.store (local.get $bin) (i32.add (i32.load (local.get $bin)) (i32.const 1)))
      (if (i32.gt_u (i32.load (local.get $bin)) (local.get $mx))
        (then (local.set $mx (i32.load (local.get $bin)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (local.get $count))))
    (call $putc (i32.const 10))
    (local.set $i (i32.const 0))
    (loop $row
      (call $putc (i32.const 48)) (call $putc (i32.const 46)) ;; "0."
      (call $putc (i32.add (i32.const 48) (local.get $i)))
      (call $putc (i32.const 58)) (call $putc (i32.const 32)) ;; ": "
      ;; the longest bar has 50 characters
      (local.set $bar
        (i32.div_u
          (i32.mul
            (i32.load (i32.add (i32.const 64) (i32.mul (local.get $i) (i32.const 4))))
            (i32.const 50))
          (local.get $mx)))
      (block $end
        (loop $plus
          (br_if $end (i32.eqz (local.get $bar)))
          (call $putc (i32.const 43)) ;; '+'
          (local.set $bar (i32.sub (local.get $bar) (i32.const 1)))
          (br $plus)))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $row (i32.lt_u (local.get $i) (i32.const 10))))
    (call $putc (i32.const 10)))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; a text that ends with a zero byte
  (func $put_str (param $p i32)
    (block $end
      (loop $next
        (br_if $end (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  ;; v with at least width digits, filled up with zeros on the left
  (func $put_int (param $v i32) (param $width i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (local.set $width (i32.sub (local.get $width) (i32.const 1)))
      (br_if $digits (i32.or (i32.ne (local.get $v) (i32.const 0)) (i32.gt_s (local.get $width) (i32.const 0)))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; Note (WebAssembly): there is no float-to-text conversion, so x (0 <= x < 1) is rounded to a whole number of millionths.
  (func $put_fixed6 (param $x f64)
    (call $putc (i32.const 48)) (call $putc (i32.const 46)) ;; "0."
    (call $put_int
      (i32.trunc_f64_u (f64.nearest (f64.mul (local.get $x) (f64.const 1000000))))
      (i32.const 6)))

  (func $put_result (param $label i32) (param $sd f64) (param $mean f64)
    (call $put_str (local.get $label))
    (call $put_fixed6 (local.get $sd))
    (call $put_str (i32.const 224))
    (call $put_fixed6 (local.get $mean))
    (call $putc (i32.const 10)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $main (export "_start") (local $size i32) (local $i i32)
    (local.set $size (i32.const 10))
    (loop $sizes
      (local.set $i (i32.const 0))
      (loop $draw
        (f64.store (call $at (local.get $i)) (call $next_number))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $draw (i32.lt_u (local.get $i) (local.get $size))))
      (call $put_str (i32.const 128))
      (call $put_int (local.get $size) (i32.const 1))
      (call $put_str (i32.const 144))
      (call $put_result (i32.const 160) (call $sd1 (local.get $size)))
      (call $put_result (i32.const 192) (call $sd2 (local.get $size)))
      (call $histogram (local.get $size))
      (call $flush)
      (local.set $size (i32.mul (local.get $size) (i32.const 10)))
      (br_if $sizes (i32.le_u (local.get $size) (i32.const 100000)))))
)
