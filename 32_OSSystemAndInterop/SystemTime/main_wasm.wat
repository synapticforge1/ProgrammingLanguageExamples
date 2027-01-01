;; Rosetta Code: System time - https://rosettacode.org/wiki/System_time
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
;; Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
;; WebAssembly text format using WASI preview 1: the realtime clock is read with clock_time_get, the date is computed from the days since 1970.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7  iovec for fd_write   8..11  bytes-written result   24..31  clock_time_get result
  ;;   32..63 scratch for int->text   2048.. label strings (data below)   4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 2048) "System time read: year >= 2025: ")   ;; 32 bytes
  (data (i32.const 2112) "true\n")                              ;; 5 bytes
  (data (i32.const 2128) "false\n")                             ;; 6 bytes
  (data (i32.const 2144) " UTC\n")                              ;; 5 bytes

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $end i32)
    (local.set $end (i32.add (local.get $p) (local.get $len)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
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

  ;; write the buffered text to file descriptor $fd and empty the buffer
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $is_leap (param $y i32) (result i32)
    (i32.or
      (i32.and (i32.eqz (i32.rem_u (local.get $y) (i32.const 4)))
               (i32.ne (i32.rem_u (local.get $y) (i32.const 100)) (i32.const 0)))
      (i32.eqz (i32.rem_u (local.get $y) (i32.const 400)))))

  ;; the year and the day of the year (from 0)
  (func $year_of_days (param $days i32) (result i32 i32) (local $y i32) (local $len i32)
    (local.set $y (i32.const 1970))
    (block $done
      (loop $next
        (local.set $len (select (i32.const 366) (i32.const 365) (call $is_leap (local.get $y))))
        (br_if $done (i32.lt_u (local.get $days) (local.get $len)))
        (local.set $days (i32.sub (local.get $days) (local.get $len)))
        (local.set $y (i32.add (local.get $y) (i32.const 1)))
        (br $next)))
    (local.get $y)
    (local.get $days))

  (func $month_length (param $y i32) (param $m i32) (result i32)
    (if (i32.eq (local.get $m) (i32.const 2))
      (then (return (select (i32.const 29) (i32.const 28) (call $is_leap (local.get $y))))))
    ;; April, June, September and November: bits 4, 6, 9 and 11
    (select (i32.const 30) (i32.const 31) (i32.and (i32.shr_u (i32.const 0xa50) (local.get $m)) (i32.const 1))))

  ;; two digits, with a leading zero
  (func $put_two (param $v i32)
    (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $v) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  (func $main (export "_start") (local $year i32) (local $days i32) (local $month i32) (local $secs i64) (local $time i32)
    (drop (call $clock_time_get (i32.const 0) (i64.const 1000) (i32.const 24)))
    (local.set $secs (i64.div_u (i64.load (i32.const 24)) (i64.const 1000000000)))
    (local.set $time (i32.wrap_i64 (i64.rem_u (local.get $secs) (i64.const 86400))))
    (call $year_of_days (i32.wrap_i64 (i64.div_u (local.get $secs) (i64.const 86400))))
    (local.set $days)
    (local.set $year)
    (local.set $month (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.lt_u (local.get $days) (call $month_length (local.get $year) (local.get $month))))
        (local.set $days (i32.sub (local.get $days) (call $month_length (local.get $year) (local.get $month))))
        (local.set $month (i32.add (local.get $month) (i32.const 1)))
        (br $next)))
    ;; stderr: the time as YYYY-MM-DD HH:MM:SS UTC
    (call $put_int (local.get $year))
    (call $putc (i32.const 45))
    (call $put_two (local.get $month))
    (call $putc (i32.const 45))
    (call $put_two (i32.add (local.get $days) (i32.const 1)))
    (call $putc (i32.const 32))
    (call $put_two (i32.div_u (local.get $time) (i32.const 3600)))
    (call $putc (i32.const 58))
    (call $put_two (i32.rem_u (i32.div_u (local.get $time) (i32.const 60)) (i32.const 60)))
    (call $putc (i32.const 58))
    (call $put_two (i32.rem_u (local.get $time) (i32.const 60)))
    (call $put_str (i32.const 2144) (i32.const 5))
    (call $flush (i32.const 2))
    ;; stdout: the check line
    (call $put_str (i32.const 2048) (i32.const 32))
    (if (i32.ge_u (local.get $year) (i32.const 2025))
      (then (call $put_str (i32.const 2112) (i32.const 5)))
      (else (call $put_str (i32.const 2128) (i32.const 6))))
    (call $flush (i32.const 1)))
)
