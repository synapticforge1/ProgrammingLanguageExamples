;; Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
;; Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
;; A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
;; extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
;; The results go to stdout, the times to stderr.
;; WebAssembly text format using WASI preview 1, with its 128-bit vector instructions; text conversion is written out.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 124)
  ;; Memory layout:
  ;;   0..7       iovec for fd_write        8..11      bytes-written result
  ;;   16..23     clock_time_get result     64..119    extrapolation table, 7 f64
  ;;   256..      text pieces, each ending in a zero byte (data segments below)
  ;;   1024..     output text
  ;;   65536..    the y values, f64 each: 1000001 points, or 1000 start values
  (global $out (mut i32) (i32.const 1024))     ;; end of the output text

  (data (i32.const 256) "One start value, ")
  (data (i32.const 288) "1000 start values, ")
  (data (i32.const 320) "general")
  (data (i32.const 336) "written out")
  (data (i32.const 352) "extrapolation")
  (data (i32.const 368) "one by one")
  (data (i32.const 384) "side by side")
  (data (i32.const 400) ", ")
  (data (i32.const 416) " steps: ")
  (data (i32.const 432) "y(10) = ")
  (data (i32.const 448) ", off by ")
  (data (i32.const 464) " units in the last place\n")
  (data (i32.const 496) "sum of y(10) = ")
  (data (i32.const 512) " ms\n")

  (type $slope (func (param f64 f64) (result f64)))
  (type $solve_one (func (param i32) (result f64)))
  (type $solve_many (func (param i32)))
  (table funcref (elem $slope $run_general $run_written_out $run_extrapolation $one_by_one $side_by_side))

  (func $slope (param $t f64) (param $y f64) (result f64)
    (f64.mul (local.get $t) (f64.sqrt (local.get $y))))

  ;; h = 10 / steps
  (func $step_size (param $steps i32) (result f64)
    (f64.div (f64.const 10) (f64.convert_i32_s (local.get $steps))))

  ;; The textbook form: works for any slope function (an index into the table) and keeps every point.
  (func $general (param $f i32) (param $steps i32) (result f64)
    (local $h f64) (local $half f64) (local $i i32) (local $p i32) (local $t f64) (local $y f64)
    (local $k1 f64) (local $k2 f64) (local $k3 f64) (local $k4 f64)
    (local.set $h (call $step_size (local.get $steps)))
    (local.set $half (f64.div (local.get $h) (f64.const 2)))
    (local.set $p (i32.const 65536))
    (f64.store (local.get $p) (f64.const 1))
    (loop $next
      (local.set $t (f64.mul (f64.convert_i32_s (local.get $i)) (local.get $h)))
      (local.set $y (f64.load (local.get $p)))
      (local.set $k1 (f64.mul (local.get $h)
        (call_indirect (type $slope) (local.get $t) (local.get $y) (local.get $f))))
      (local.set $k2 (f64.mul (local.get $h)
        (call_indirect (type $slope) (f64.add (local.get $t) (local.get $half))
          (f64.add (local.get $y) (f64.div (local.get $k1) (f64.const 2))) (local.get $f))))
      (local.set $k3 (f64.mul (local.get $h)
        (call_indirect (type $slope) (f64.add (local.get $t) (local.get $half))
          (f64.add (local.get $y) (f64.div (local.get $k2) (f64.const 2))) (local.get $f))))
      (local.set $k4 (f64.mul (local.get $h)
        (call_indirect (type $slope) (f64.add (local.get $t) (local.get $h))
          (f64.add (local.get $y) (local.get $k3)) (local.get $f))))
      ;; y + (k1 + 2 * k2 + 2 * k3 + k4) / 6
      (local.set $p (i32.add (local.get $p) (i32.const 8)))
      (f64.store (local.get $p)
        (f64.add (local.get $y)
          (f64.div
            (f64.add
              (f64.add
                (f64.add (local.get $k1) (f64.mul (f64.const 2) (local.get $k2)))
                (f64.mul (f64.const 2) (local.get $k3)))
              (local.get $k4))
            (f64.const 6))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (local.get $steps))))
    (f64.load (local.get $p)))

  ;; The same method with the slope written into the loop, and only the last point kept.
  (func $written_out (param $y f64) (param $steps i32) (result f64)
    (local $h f64) (local $half f64) (local $sixth f64) (local $i i32) (local $t f64) (local $mid f64)
    (local $a f64) (local $b f64) (local $c f64) (local $d f64)
    (local.set $h (call $step_size (local.get $steps)))
    (local.set $half (f64.div (local.get $h) (f64.const 2)))
    (local.set $sixth (f64.div (local.get $h) (f64.const 6)))
    (loop $next
      (local.set $t (f64.mul (f64.convert_i32_s (local.get $i)) (local.get $h)))
      (local.set $mid (f64.add (local.get $t) (local.get $half)))
      (local.set $a (f64.mul (local.get $t) (f64.sqrt (local.get $y))))
      (local.set $b (f64.mul (local.get $mid)
        (f64.sqrt (f64.add (local.get $y) (f64.mul (local.get $half) (local.get $a))))))
      (local.set $c (f64.mul (local.get $mid)
        (f64.sqrt (f64.add (local.get $y) (f64.mul (local.get $half) (local.get $b))))))
      (local.set $d (f64.mul (f64.add (local.get $t) (local.get $h))
        (f64.sqrt (f64.add (local.get $y) (f64.mul (local.get $h) (local.get $c))))))
      ;; y + sixth * (a + 2 * (b + c) + d)
      (local.set $y (f64.add (local.get $y)
        (f64.mul (local.get $sixth)
          (f64.add
            (f64.add (local.get $a) (f64.mul (f64.const 2) (f64.add (local.get $b) (local.get $c))))
            (local.get $d)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (local.get $steps))))
    (local.get $y))

  ;; Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
  (func $extrapolation (param $f i32) (param $steps i32) (result f64)
    (local $h f64) (local $y f64) (local $i i32) (local $t f64) (local $first f64) (local $k i32) (local $parts i32)
    (local $part f64) (local $before f64) (local $now f64) (local $next f64) (local $s i32) (local $j i32) (local $p i32)
    (local $ratio f64)
    (local.set $h (call $step_size (local.get $steps)))
    (local.set $y (f64.const 1))
    (loop $large_step
      (local.set $t (f64.mul (f64.convert_i32_s (local.get $i)) (local.get $h)))
      (local.set $first (call_indirect (type $slope) (local.get $t) (local.get $y) (local.get $f)))
      (local.set $k (i32.const 0))
      (loop $crossing
        (local.set $parts (i32.mul (i32.const 2) (i32.add (local.get $k) (i32.const 1))))
        (local.set $part (f64.div (local.get $h) (f64.convert_i32_s (local.get $parts))))
        (local.set $before (local.get $y))
        (local.set $now (f64.add (local.get $y) (f64.mul (local.get $part) (local.get $first))))
        (local.set $s (i32.const 1))
        (loop $one_part
          (local.set $next (f64.add (local.get $before)
            (f64.mul (f64.mul (f64.const 2) (local.get $part))
              (call_indirect (type $slope)
                (f64.add (local.get $t) (f64.mul (f64.convert_i32_s (local.get $s)) (local.get $part)))
                (local.get $now) (local.get $f)))))
          (local.set $before (local.get $now))
          (local.set $now (local.get $next))
          (local.set $s (i32.add (local.get $s) (i32.const 1)))
          (br_if $one_part (i32.lt_s (local.get $s) (local.get $parts))))
        ;; table[k] = (before + now + part * f(t + h, now)) / 2
        (f64.store offset=64 (i32.shl (local.get $k) (i32.const 3))
          (f64.div
            (f64.add (f64.add (local.get $before) (local.get $now))
              (f64.mul (local.get $part)
                (call_indirect (type $slope) (f64.add (local.get $t) (local.get $h)) (local.get $now) (local.get $f))))
            (f64.const 2)))
        (local.set $j (i32.sub (local.get $k) (i32.const 1)))
        (block $done
          (loop $entry
            (br_if $done (i32.lt_s (local.get $j) (i32.const 0)))
            (local.set $ratio (f64.div (f64.convert_i32_s (local.get $parts))
              (f64.convert_i32_s (i32.mul (i32.const 2) (i32.add (local.get $j) (i32.const 1))))))
            ;; table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1); table[j + 1] is at offset 72
            (local.set $p (i32.shl (local.get $j) (i32.const 3)))
            (f64.store offset=64 (local.get $p)
              (f64.add (f64.load offset=72 (local.get $p))
                (f64.div
                  (f64.sub (f64.load offset=72 (local.get $p)) (f64.load offset=64 (local.get $p)))
                  (f64.sub (f64.mul (local.get $ratio) (local.get $ratio)) (f64.const 1)))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $entry)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br_if $crossing (i32.lt_s (local.get $k) (i32.const 7))))
      (local.set $y (f64.load (i32.const 64)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $large_step (i32.lt_s (local.get $i) (local.get $steps))))
    (local.get $y))

  ;; Finishes one start value before it begins the next.
  (func $one_by_one (param $steps i32)
    (local $p i32)
    (local.set $p (i32.const 65536))
    (loop $next
      (f64.store (local.get $p) (call $written_out (f64.load (local.get $p)) (local.get $steps)))
      (local.set $p (i32.add (local.get $p) (i32.const 8)))
      (br_if $next (i32.lt_u (local.get $p) (i32.const 73536)))))

  ;; Takes every start value one step further, then does the next step. The values do not depend on each other, so an f64x2
  ;; vector works on two of them at once.
  (func $side_by_side (param $steps i32)
    (local $step i32) (local $p i32) (local $t f64) (local $size f64)
    (local $h v128) (local $half v128) (local $sixth v128) (local $two v128) (local $start v128) (local $mid v128) (local $end v128)
    (local $y v128) (local $a v128) (local $b v128) (local $c v128) (local $d v128)
    (local.set $size (call $step_size (local.get $steps)))
    (local.set $h (f64x2.splat (local.get $size)))
    (local.set $half (f64x2.splat (f64.div (local.get $size) (f64.const 2))))
    (local.set $sixth (f64x2.splat (f64.div (local.get $size) (f64.const 6))))
    (local.set $two (v128.const f64x2 2 2))
    (loop $next_step
      (local.set $t (f64.mul (f64.convert_i32_s (local.get $step)) (local.get $size)))
      (local.set $start (f64x2.splat (local.get $t)))
      (local.set $mid (f64x2.add (local.get $start) (local.get $half)))
      (local.set $end (f64x2.add (local.get $start) (local.get $h)))
      (local.set $p (i32.const 65536))
      (loop $next_pair
        (local.set $y (v128.load (local.get $p)))
        (local.set $a (f64x2.mul (local.get $start) (f64x2.sqrt (local.get $y))))
        (local.set $b (f64x2.mul (local.get $mid)
          (f64x2.sqrt (f64x2.add (local.get $y) (f64x2.mul (local.get $half) (local.get $a))))))
        (local.set $c (f64x2.mul (local.get $mid)
          (f64x2.sqrt (f64x2.add (local.get $y) (f64x2.mul (local.get $half) (local.get $b))))))
        (local.set $d (f64x2.mul (local.get $end)
          (f64x2.sqrt (f64x2.add (local.get $y) (f64x2.mul (local.get $h) (local.get $c))))))
        (v128.store (local.get $p) (f64x2.add (local.get $y)
          (f64x2.mul (local.get $sixth)
            (f64x2.add
              (f64x2.add (local.get $a) (f64x2.mul (local.get $two) (f64x2.add (local.get $b) (local.get $c))))
              (local.get $d)))))
        (local.set $p (i32.add (local.get $p) (i32.const 16)))
        (br_if $next_pair (i32.lt_u (local.get $p) (i32.const 73536))))
      (local.set $step (i32.add (local.get $step) (i32.const 1)))
      (br_if $next_step (i32.lt_u (local.get $step) (local.get $steps)))))

  (func $run_general (param $steps i32) (result f64) (call $general (i32.const 0) (local.get $steps)))
  (func $run_written_out (param $steps i32) (result f64) (call $written_out (f64.const 1) (local.get $steps)))
  (func $run_extrapolation (param $steps i32) (result f64) (call $extrapolation (i32.const 0) (local.get $steps)))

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

  ;; Writes a positive number with six decimals.
  (func $put_float (param $x f64)
    (call $put_decimals (i64.trunc_f64_u (f64.nearest (f64.mul (local.get $x) (f64.const 1000000)))) (i64.const 1000000)))

  ;; "<values><name>, <steps> steps: "
  (func $put_title (param $values i32) (param $name i32) (param $steps i32)
    (call $put_str (local.get $values))
    (call $put_str (local.get $name))
    (call $put_str (i32.const 400))
    (call $put_int (i64.extend_i32_u (local.get $steps)))
    (call $put_str (i32.const 416)))

  ;; Writes the output text to file descriptor $fd and empties it.
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 16)))  ;; monotonic clock, ns
    (i64.load (i32.const 16)))

  ;; Writes the title and the time since $start to stderr.
  (func $put_time (param $values i32) (param $name i32) (param $steps i32) (param $ns i64)
    (call $put_title (local.get $values) (local.get $name) (local.get $steps))
    (call $put_decimals (i64.div_u (local.get $ns) (i64.const 1000)) (i64.const 1000))
    (call $put_str (i32.const 512))
    (call $flush (i32.const 2)))

  (func $report_one (param $name i32) (param $steps i32) (param $solve i32)
    (local $start i64) (local $ns i64) (local $y f64)
    (local.set $start (call $now))
    (local.set $y (call_indirect (type $solve_one) (local.get $steps) (local.get $solve)))
    (local.set $ns (i64.sub (call $now) (local.get $start)))
    (call $put_title (i32.const 256) (local.get $name) (local.get $steps))
    (call $put_str (i32.const 432))
    (call $put_float (local.get $y))
    (call $put_str (i32.const 448))
    ;; Neighbouring floats near 676 are 2^-43 apart, so this is a whole number. Here y is never below 676.
    (call $put_int (i64.trunc_f64_u (f64.mul (f64.sub (local.get $y) (f64.const 676)) (f64.const 0x1p43))))
    (call $put_str (i32.const 464))
    (call $flush (i32.const 1))
    (call $put_time (i32.const 256) (local.get $name) (local.get $steps) (local.get $ns)))

  (func $report_many (param $name i32) (param $steps i32) (param $solve i32)
    (local $start i64) (local $ns i64) (local $i i32) (local $total f64)
    (loop $fill
      (f64.store offset=65536 (i32.shl (local.get $i) (i32.const 3))
        (f64.add (f64.const 1) (f64.div (f64.convert_i32_s (local.get $i)) (f64.const 100))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $fill (i32.lt_u (local.get $i) (i32.const 1000))))
    (local.set $start (call $now))
    (call_indirect (type $solve_many) (local.get $steps) (local.get $solve))
    (local.set $ns (i64.sub (call $now) (local.get $start)))
    (local.set $i (i32.const 0))
    (loop $add
      (local.set $total (f64.add (local.get $total) (f64.load offset=65536 (i32.shl (local.get $i) (i32.const 3)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $add (i32.lt_u (local.get $i) (i32.const 1000))))
    (call $put_title (i32.const 288) (local.get $name) (local.get $steps))
    (call $put_str (i32.const 496))
    (call $put_float (local.get $total))
    (call $putc (i32.const 10))
    (call $flush (i32.const 1))
    (call $put_time (i32.const 288) (local.get $name) (local.get $steps) (local.get $ns)))

  (func $main (export "_start")
    (call $report_one (i32.const 320) (i32.const 1000000) (i32.const 1))
    (call $report_one (i32.const 336) (i32.const 1000000) (i32.const 2))
    (call $report_one (i32.const 352) (i32.const 10) (i32.const 3))
    (call $report_many (i32.const 368) (i32.const 1000) (i32.const 4))
    (call $report_many (i32.const 384) (i32.const 1000) (i32.const 5)))
)
