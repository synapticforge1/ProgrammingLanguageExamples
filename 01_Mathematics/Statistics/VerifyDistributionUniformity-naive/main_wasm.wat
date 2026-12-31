;; Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write      8..11   bytes-written result
  ;;   16..35    bins (one i32 per face, up to 5)
  ;;   64..79    digits of the number being printed
  ;;   256..511  strings, each closed by a zero byte
  ;;   1024..    output buffer
  (data (i32.const 256) "Repetitions = \00")
  (data (i32.const 272) ", Expected = \00")
  (data (i32.const 288) "\nTolerance = \00")
  (data (i32.const 304) "%, Max Error = \00")
  (data (i32.const 320) "\n\nInteger   Occurrences   Error  Acceptable\n\00")
  (data (i32.const 368) "        \00")
  (data (i32.const 384) "Yes\00")
  (data (i32.const 392) "No\00")
  (data (i32.const 400) "\nAcceptable overall: \00")

  (type $generator (func (result i32)))
  (table 1 funcref)
  (elem (i32.const 0) $rand5)

  (global $state (mut i64) (i64.const 1))
  (global $out (mut i32) (i32.const 1024))

  (func $rand5 (type $generator)
    (global.set $state
      (i64.rem_s (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (i32.add
      (i32.wrap_i64 (i64.div_s (i64.mul (global.get $state) (i64.const 5)) (i64.const 2147483647)))
      (i32.const 1)))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (local $c i32)
    (block $end
      (loop $next
        (local.set $c (i32.load8_u (local.get $p)))
        (br_if $end (i32.eqz (local.get $c)))
        (call $putc (local.get $c))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  ;; Prints n, padded with spaces on the left to the given width.
  (func $put_int (param $n i32) (param $width i32) (local $p i32)
    (local.set $p (i32.const 80))
    (loop $digit
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
      (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
      (br_if $digit (local.get $n)))
    (block $padded
      (loop $pad
        (br_if $padded (i32.le_s (local.get $width) (i32.sub (i32.const 80) (local.get $p))))
        (call $putc (i32.const 32))
        (local.set $width (i32.sub (local.get $width) (i32.const 1)))
        (br $pad)))
    (loop $copy
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $copy (i32.lt_u (local.get $p) (i32.const 80)))))

  (func $put_yes_no (param $yes i32)
    (call $put_str (select (i32.const 384) (i32.const 392) (local.get $yes))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; Assumes the generator (an index in the function table) returns a value from 1 to n.
  ;; The tolerance is in tenths of a percent, so that no float has to be printed.
  (func $check (param $gen i32) (param $n i32) (param $cnt i32) (param $tenths i32) (result i32)
    (local $i i32) (local $bin i32) (local $expected i32) (local $max_error i32)
    (local $error i32) (local $ok i32) (local $flat i32)
    (memory.fill (i32.const 16) (i32.const 0) (i32.mul (local.get $n) (i32.const 4)))
    (local.set $i (local.get $cnt))
    (loop $throw
      (local.set $bin
        (i32.add (i32.const 12) ;; 16 - 4, because the faces start at 1
          (i32.mul (call_indirect (type $generator) (local.get $gen)) (i32.const 4))))
      (i32.store (local.get $bin) (i32.add (i32.load (local.get $bin)) (i32.const 1)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $throw (local.get $i)))

    (local.set $expected (i32.div_s (local.get $cnt) (local.get $n)))
    (local.set $max_error
      (i32.div_s (i32.mul (local.get $expected) (local.get $tenths)) (i32.const 1000)))
    (call $put_str (i32.const 256))
    (call $put_int (local.get $cnt) (i32.const 0))
    (call $put_str (i32.const 272))
    (call $put_int (local.get $expected) (i32.const 0))
    (call $put_str (i32.const 288))
    (call $put_int (i32.div_s (local.get $tenths) (i32.const 10)) (i32.const 0))
    (call $putc (i32.const 46))
    (call $put_int (i32.rem_s (local.get $tenths) (i32.const 10)) (i32.const 0))
    (call $put_str (i32.const 304))
    (call $put_int (local.get $max_error) (i32.const 0))
    (call $put_str (i32.const 320))

    (local.set $flat (i32.const 1))
    (loop $face
      (local.set $bin
        (i32.load (i32.add (i32.const 16) (i32.mul (local.get $i) (i32.const 4)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (local.set $error (i32.sub (local.get $bin) (local.get $expected)))
      (if (i32.lt_s (local.get $error) (i32.const 0))
        (then (local.set $error (i32.sub (i32.const 0) (local.get $error)))))
      (local.set $ok (i32.le_s (local.get $error) (local.get $max_error)))
      (local.set $flat (i32.and (local.get $flat) (local.get $ok)))
      (call $put_str (i32.const 374)) ;; the last 2 of the 8 spaces
      (call $put_int (local.get $i) (i32.const 0))
      (call $put_str (i32.const 368))
      (call $put_int (local.get $bin) (i32.const 5))
      (call $put_str (i32.const 370)) ;; 6 spaces
      (call $put_int (local.get $error) (i32.const 5))
      (call $put_str (i32.const 371)) ;; 5 spaces
      (call $put_yes_no (local.get $ok))
      (call $putc (i32.const 10))
      (br_if $face (i32.lt_s (local.get $i) (local.get $n))))
    (local.get $flat))

  (func $report (param $flat i32)
    (call $put_str (i32.const 400))
    (call $put_yes_no (local.get $flat))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $report (call $check (i32.const 0) (i32.const 5) (i32.const 1000000) (i32.const 5)))
    (call $putc (i32.const 10))
    (call $report (call $check (i32.const 0) (i32.const 5) (i32.const 100000) (i32.const 5)))
    (call $flush)))
