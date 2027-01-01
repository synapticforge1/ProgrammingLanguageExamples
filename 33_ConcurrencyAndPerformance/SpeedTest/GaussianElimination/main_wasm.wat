;; Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
;; Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
;; The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
;; best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
;; The results go to stdout, the times to stderr.
;; WebAssembly text format using WASI preview 1, with its 128-bit vector instructions; text conversion is written out.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 32)
  ;; Memory layout:
  ;;   0..7       iovec for fd_write        8..11      bytes-written result
  ;;   16..23     clock_time_get result
  ;;   256..      text pieces, each ending in a zero byte (data segments below)
  ;;   1024..     output text
  ;;   8192..     the answers, 500 f64
  ;;   16384..    the equations: 500 rows of 501 f64, 4008 bytes each
  (global $out (mut i32) (i32.const 1024))     ;; end of the output text

  (data (i32.const 256) "Row by row")
  (data (i32.const 272) "Fastest form")
  (data (i32.const 288) ", 500 equations: ")
  (data (i32.const 320) "sum of the answers = ")
  (data (i32.const 352) ", largest error ")
  (data (i32.const 384) "NOT below")
  (data (i32.const 400) " 0.000000001\n")
  (data (i32.const 416) " ms\n")

  (type $eliminate (func))
  (table funcref (elem $row_by_row $eight_columns))

  ;; The address of the number in row $i and column $j.
  (func $at (param $i i32) (param $j i32) (result i32)
    (i32.add (i32.const 16384)
      (i32.add (i32.mul (local.get $i) (i32.const 4008)) (i32.shl (local.get $j) (i32.const 3)))))

  ;; Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
  (func $equations
    (local $i i32) (local $j i32) (local $p i32) (local $seed i64) (local $number i64) (local $total i64)
    (local.set $seed (i64.const 1))
    (local.set $p (i32.const 16384))
    (loop $row
      (local.set $total (i64.const 0))
      (local.set $j (i32.const 0))
      (loop $column
        (local.set $seed (i64.rem_s (i64.mul (local.get $seed) (i64.const 48271)) (i64.const 2147483647)))
        (local.set $number (i64.sub (i64.rem_s (local.get $seed) (i64.const 2001)) (i64.const 1000)))
        (f64.store (local.get $p) (f64.convert_i64_s (local.get $number)))
        (local.set $total (i64.add (local.get $total) (i64.mul (local.get $number)
          (i64.extend_i32_u (i32.add (i32.rem_u (local.get $j) (i32.const 10)) (i32.const 1))))))
        (local.set $p (i32.add (local.get $p) (i32.const 8)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $column (i32.lt_u (local.get $j) (i32.const 500))))
      (f64.store (local.get $p) (f64.convert_i64_s (local.get $total)))
      (local.set $p (i32.add (local.get $p) (i32.const 8)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $row (i32.lt_u (local.get $i) (i32.const 500)))))

  ;; Moves the row with the largest number in column $k up to row $k, from column $from on. This keeps rounding errors small.
  (func $pivot (param $k i32) (param $from i32)
    (local $i i32) (local $best i32) (local $most f64) (local $number f64) (local $a i32) (local $b i32) (local $end i32)
    (local.set $best (local.get $k))
    (local.set $most (f64.abs (f64.load (call $at (local.get $k) (local.get $k)))))
    (local.set $i (i32.add (local.get $k) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 500)))
        (local.set $number (f64.abs (f64.load (call $at (local.get $i) (local.get $k)))))
        (if (f64.gt (local.get $number) (local.get $most))
          (then (local.set $most (local.get $number)) (local.set $best (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.eq (local.get $best) (local.get $k)) (then (return)))
    (local.set $a (call $at (local.get $k) (local.get $from)))
    (local.set $b (call $at (local.get $best) (local.get $from)))
    (local.set $end (call $at (local.get $k) (i32.const 501)))
    (loop $swap
      (local.set $number (f64.load (local.get $a)))
      (f64.store (local.get $a) (f64.load (local.get $b)))
      (f64.store (local.get $b) (local.get $number))
      (local.set $a (i32.add (local.get $a) (i32.const 8)))
      (local.set $b (i32.add (local.get $b) (i32.const 8)))
      (br_if $swap (i32.lt_u (local.get $a) (local.get $end)))))

  ;; Finds the answers from the last one to the first.
  (func $answers
    (local $i i32) (local $j i32) (local $rest f64)
    (local.set $i (i32.const 499))
    (loop $row
      (local.set $rest (f64.load (call $at (local.get $i) (i32.const 500))))
      (local.set $j (i32.add (local.get $i) (i32.const 1)))
      (block $done
        (loop $column
          (br_if $done (i32.ge_u (local.get $j) (i32.const 500)))
          (local.set $rest (f64.sub (local.get $rest)
            (f64.mul (f64.load (call $at (local.get $i) (local.get $j)))
              (f64.load offset=8192 (i32.shl (local.get $j) (i32.const 3))))))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br $column)))
      (f64.store offset=8192 (i32.shl (local.get $i) (i32.const 3))
        (f64.div (local.get $rest) (f64.load (call $at (local.get $i) (local.get $i)))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $row (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; row -= factor * top, for the numbers from $row to before $end
  (func $subtract (param $row i32) (param $top i32) (param $factor f64) (param $end i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $row) (local.get $end)))
        (f64.store (local.get $row) (f64.sub (f64.load (local.get $row))
          (f64.mul (local.get $factor) (f64.load (local.get $top)))))
        (local.set $row (i32.add (local.get $row) (i32.const 8)))
        (local.set $top (i32.add (local.get $top) (i32.const 8)))
        (br $next))))

  ;; Clears one column at a time.
  (func $row_by_row
    (local $k i32) (local $i i32)
    (loop $column
      (call $pivot (local.get $k) (local.get $k))
      (local.set $i (i32.add (local.get $k) (i32.const 1)))
      (block $done
        (loop $row
          (br_if $done (i32.ge_u (local.get $i) (i32.const 500)))
          (call $subtract
            (call $at (local.get $i) (i32.add (local.get $k) (i32.const 1)))
            (call $at (local.get $k) (i32.add (local.get $k) (i32.const 1)))
            (f64.div (f64.load (call $at (local.get $i) (local.get $k))) (f64.load (call $at (local.get $k) (local.get $k))))
            (call $at (local.get $i) (i32.const 501)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $row)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $column (i32.lt_u (local.get $k) (i32.const 500)))))

  ;; Takes eight rows from row $i, each times its factor in the columns from $first on. An f64x2 vector holds two numbers. The
  ;; eight rows lie one after another, so their offsets are fixed: 4008, 8016, ... bytes.
  (func $subtract_eight (param $i i32) (param $first i32)
    (local $row i32) (local $top i32) (local $end i32) (local $f i32) (local $m i32)
    (local $f0 v128) (local $f1 v128) (local $f2 v128) (local $f3 v128)
    (local $f4 v128) (local $f5 v128) (local $f6 v128) (local $f7 v128)
    (local.set $f (call $at (local.get $i) (local.get $first)))
    (local.set $f0 (v128.load64_splat (local.get $f)))
    (local.set $f1 (v128.load64_splat offset=8 (local.get $f)))
    (local.set $f2 (v128.load64_splat offset=16 (local.get $f)))
    (local.set $f3 (v128.load64_splat offset=24 (local.get $f)))
    (local.set $f4 (v128.load64_splat offset=32 (local.get $f)))
    (local.set $f5 (v128.load64_splat offset=40 (local.get $f)))
    (local.set $f6 (v128.load64_splat offset=48 (local.get $f)))
    (local.set $f7 (v128.load64_splat offset=56 (local.get $f)))
    (local.set $row (i32.add (local.get $f) (i32.const 64)))
    (local.set $top (call $at (local.get $first) (i32.add (local.get $first) (i32.const 8))))
    (local.set $end (call $at (local.get $i) (i32.const 500)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $row) (local.get $end)))
        (v128.store (local.get $row)
          (f64x2.sub (f64x2.sub (f64x2.sub (f64x2.sub (f64x2.sub (f64x2.sub (f64x2.sub (f64x2.sub
            (v128.load (local.get $row))
            (f64x2.mul (local.get $f0) (v128.load (local.get $top))))
            (f64x2.mul (local.get $f1) (v128.load offset=4008 (local.get $top))))
            (f64x2.mul (local.get $f2) (v128.load offset=8016 (local.get $top))))
            (f64x2.mul (local.get $f3) (v128.load offset=12024 (local.get $top))))
            (f64x2.mul (local.get $f4) (v128.load offset=16032 (local.get $top))))
            (f64x2.mul (local.get $f5) (v128.load offset=20040 (local.get $top))))
            (f64x2.mul (local.get $f6) (v128.load offset=24048 (local.get $top))))
            (f64x2.mul (local.get $f7) (v128.load offset=28056 (local.get $top)))))
        (local.set $row (i32.add (local.get $row) (i32.const 16)))
        (local.set $top (i32.add (local.get $top) (i32.const 16)))
        (br $next)))
    ;; The number of columns left is odd, so the last one goes by itself.
    (loop $one
      (f64.store (local.get $end) (f64.sub (f64.load (local.get $end))
        (f64.mul
          (f64.load (i32.add (local.get $f) (i32.shl (local.get $m) (i32.const 3))))
          (f64.load (call $at (i32.add (local.get $first) (local.get $m)) (i32.const 500))))))
      (local.set $m (i32.add (local.get $m) (i32.const 1)))
      (br_if $one (i32.lt_u (local.get $m) (i32.const 8)))))

  ;; Clears eight columns at a time.
  (func $eight_columns
    (local $first i32) (local $last i32) (local $k i32) (local $i i32) (local $p i32) (local $factor f64)
    (loop $block
      (local.set $last (i32.add (local.get $first) (i32.const 8)))
      (if (i32.gt_u (local.get $last) (i32.const 500)) (then (local.set $last (i32.const 500))))
      ;; Clear the eight columns by themselves, and keep each factor in the place that it cleared.
      (local.set $k (local.get $first))
      (loop $column
        (call $pivot (local.get $k) (local.get $first))
        (local.set $i (i32.add (local.get $k) (i32.const 1)))
        (block $done
          (loop $row
            (br_if $done (i32.ge_u (local.get $i) (i32.const 500)))
            (local.set $p (call $at (local.get $i) (local.get $k)))
            (local.set $factor (f64.div (f64.load (local.get $p)) (f64.load (call $at (local.get $k) (local.get $k)))))
            (f64.store (local.get $p) (local.get $factor))
            (call $subtract
              (i32.add (local.get $p) (i32.const 8))
              (call $at (local.get $k) (i32.add (local.get $k) (i32.const 1)))
              (local.get $factor)
              (call $at (local.get $i) (local.get $last)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $row)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br_if $column (i32.lt_u (local.get $k) (local.get $last))))
      ;; Bring the rest of the eight rows up to date, then subtract all eight from each row below.
      (local.set $i (i32.add (local.get $first) (i32.const 1)))
      (loop $row
        (local.set $k (local.get $first))
        (loop $above
          (call $subtract
            (call $at (local.get $i) (local.get $last))
            (call $at (local.get $k) (local.get $last))
            (f64.load (call $at (local.get $i) (local.get $k)))
            (call $at (local.get $i) (i32.const 501)))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $above (i32.lt_u (local.get $k) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $row (i32.lt_u (local.get $i) (local.get $last))))
      (block $done
        (loop $below
          (br_if $done (i32.ge_u (local.get $i) (i32.const 500)))
          (call $subtract_eight (local.get $i) (local.get $first))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $below)))
      (local.set $first (local.get $last))
      (br_if $block (i32.lt_u (local.get $first) (i32.const 500)))))

  ;; ---- output ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; Writes the text at $p up to its zero byte.
  (func $put_str (param $p i32)
    (loop $next
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $next (i32.load8_u (local.get $p)))))

  (func $put_int (param $n i64)
    (if (i64.ge_u (local.get $n) (i64.const 10))
      (then (call $put_int (i64.div_u (local.get $n) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))

  ;; Writes $n / $scale with its decimals; $scale is a power of ten.
  (func $put_decimals (param $n i64) (param $scale i64)
    (call $put_int (i64.div_u (local.get $n) (local.get $scale)))
    (call $putc (i32.const 46))
    (loop $next
      (local.set $n (i64.rem_u (local.get $n) (local.get $scale)))
      (local.set $scale (i64.div_u (local.get $scale) (i64.const 10)))
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $n) (local.get $scale)))))
      (br_if $next (i64.gt_u (local.get $scale) (i64.const 1)))))

  ;; Writes the output text to file descriptor $fd and empties it.
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 16)))  ;; monotonic clock, ns
    (i64.load (i32.const 16)))

  (func $report (param $name i32) (param $eliminate i32)
    (local $start i64) (local $ns i64) (local $i i32) (local $x f64) (local $total f64) (local $worst f64)
    (call $equations)
    (local.set $start (call $now))
    (call_indirect (type $eliminate) (local.get $eliminate))
    (call $answers)
    (local.set $ns (i64.sub (call $now) (local.get $start)))
    (loop $next
      (local.set $x (f64.load offset=8192 (i32.shl (local.get $i) (i32.const 3))))
      (local.set $total (f64.add (local.get $total) (local.get $x)))
      (local.set $worst (f64.max (local.get $worst) (f64.abs (f64.sub (local.get $x)
        (f64.convert_i32_u (i32.add (i32.rem_u (local.get $i) (i32.const 10)) (i32.const 1)))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 500))))
    (call $put_str (local.get $name))
    (call $put_str (i32.const 288))
    (call $put_str (i32.const 320))
    (call $put_decimals (i64.trunc_f64_u (f64.nearest (f64.mul (local.get $total) (f64.const 1000000)))) (i64.const 1000000))
    (call $put_str (i32.const 352))
    (call $put_str (select (i32.const 388) (i32.const 384) (f64.lt (local.get $worst) (f64.const 1e-9))))  ;; 388: "below"
    (call $put_str (i32.const 400))
    (call $flush (i32.const 1))
    (call $put_str (local.get $name))
    (call $put_str (i32.const 288))
    (call $put_decimals (i64.div_u (local.get $ns) (i64.const 1000)) (i64.const 1000))
    (call $put_str (i32.const 416))
    (call $flush (i32.const 2)))

  (func $main (export "_start")
    (call $report (i32.const 256) (i32.const 0))
    (call $report (i32.const 272) (i32.const 1)))
)
