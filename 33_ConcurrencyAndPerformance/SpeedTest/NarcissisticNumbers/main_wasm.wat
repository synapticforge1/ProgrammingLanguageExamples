;; Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
;; Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
;; The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
;; tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
;; narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
;; The results go to stdout, the times to stderr.
;; WebAssembly text format using WASI preview 1; text conversion, powers and sorting are written out.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7       iovec for fd_write        8..11      bytes-written result
  ;;   16..23     clock_time_get result     32..63     a number as text, right-aligned
  ;;   64..143    d ** length for the digits 0 to 9, i64 each
  ;;   256..      text pieces (data segments below)
  ;;   512..      the numbers found, i64 each (at most 64)
  ;;   1024..     output text
  ;;   8192..     the packed digit counts of 000 to 999, i64 each
  ;;   The fourth search has a row for each digit in its tables; a big number is four i64 of 15 digits, highest first:
  ;;   16384..    the sums so far           16704..    their upper limits     17024..    d ** length
  ;;   17344..    how often each digit was seen, 11 rows of 16 bytes          17520..    how often each digit is used, 1 byte each
  ;;   17600..    10^14 to 1, i64 each      17728..    the big number 0
  ;;   20480..    the numbers found as texts of 60 digits (at most 89)
  (global $count (mut i32) (i32.const 0))      ;; how many numbers were found
  (global $out (mut i32) (i32.const 1024))     ;; end of the output text
  (global $length (mut i32) (i32.const 0))     ;; number of digits that $extend works on

  (data (i32.const 256) "Every number, by division")   ;; 25 bytes
  (data (i32.const 288) "Every number, by text")       ;; 21 bytes
  (data (i32.const 320) "Each combination of digits")  ;; 26 bytes
  (data (i32.const 352) ", up to ")                    ;; 8 bytes
  (data (i32.const 368) " digits: ")                   ;; 9 bytes
  (data (i32.const 384) " found\n")                    ;; 7 bytes
  (data (i32.const 400) " ms\n")                       ;; 4 bytes
  (data (i32.const 416) "Combinations that still fit") ;; 27 bytes

  ;; ---- helpers ----
  (func $power (param $base i64) (param $exponent i32) (result i64)
    (local $result i64)
    (local.set $result (i64.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $exponent)))
        (local.set $result (i64.mul (local.get $result) (local.get $base)))
        (local.set $exponent (i32.sub (local.get $exponent) (i32.const 1)))
        (br $next)))
    (local.get $result))

  ;; Fills the table of d ** length.
  (func $set_powers (param $length i32)
    (local $d i32)
    (loop $next
      (i64.store offset=64 (i32.shl (local.get $d) (i32.const 3))
        (call $power (i64.extend_i32_u (local.get $d)) (local.get $length)))
      (local.set $d (i32.add (local.get $d) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $d) (i32.const 10)))))

  ;; Writes $n as text that ends at address 64 and returns where it starts.
  (func $to_text (param $n i64) (result i32)
    (local $p i32) (local $rest i64)
    (local.set $p (i32.const 64))
    (loop $next
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (local.set $rest (i64.div_u (local.get $n) (i64.const 10)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48)
          (i32.wrap_i64 (i64.sub (local.get $n) (i64.mul (local.get $rest) (i64.const 10))))))
      (local.set $n (local.get $rest))
      (br_if $next (i64.ne (local.get $n) (i64.const 0))))
    (local.get $p))

  (func $add_found (param $n i64)
    (i64.store offset=512 (i32.shl (global.get $count) (i32.const 3)) (local.get $n))
    (global.set $count (i32.add (global.get $count) (i32.const 1))))

  ;; ---- 1: tests every number; takes the digits off with division and looks their powers up in a table ----
  (func $by_division (param $max_len i32)
    (local $length i32) (local $n i64) (local $end i64) (local $rest i64) (local $quotient i64) (local $total i64)
    (local.set $length (i32.const 1))
    (loop $lengths
      (call $set_powers (local.get $length))
      (local.set $end (call $power (i64.const 10) (local.get $length)))
      ;; $n goes on where the shorter length stopped
      (loop $numbers
        (local.set $rest (local.get $n))
        (local.set $total (i64.const 0))
        (block $done
          (loop $digits
            (br_if $done (i64.eqz (local.get $rest)))
            (local.set $quotient (i64.div_u (local.get $rest) (i64.const 10)))
            (local.set $total (i64.add (local.get $total)
              (i64.load offset=64 (i32.shl
                (i32.wrap_i64 (i64.sub (local.get $rest) (i64.mul (local.get $quotient) (i64.const 10))))
                (i32.const 3)))))
            (local.set $rest (local.get $quotient))
            (br $digits)))
        (if (i64.eq (local.get $total) (local.get $n)) (then (call $add_found (local.get $n))))
        (local.set $n (i64.add (local.get $n) (i64.const 1)))
        (br_if $numbers (i64.lt_u (local.get $n) (local.get $end))))
      (local.set $length (i32.add (local.get $length) (i32.const 1)))
      (br_if $lengths (i32.le_u (local.get $length) (local.get $max_len)))))

  ;; ---- 2: tests every number; reads the digits from its text and computes each power again ----
  (func $by_text (param $max_len i32)
    (local $n i64) (local $end i64) (local $total i64) (local $p i32) (local $length i32)
    (local.set $end (call $power (i64.const 10) (local.get $max_len)))
    (loop $numbers
      (local.set $p (call $to_text (local.get $n)))
      (local.set $length (i32.sub (i32.const 64) (local.get $p)))
      (local.set $total (i64.const 0))
      (loop $digits
        (local.set $total (i64.add (local.get $total)
          (call $power (i64.sub (i64.load8_u (local.get $p)) (i64.const 48)) (local.get $length))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br_if $digits (i32.lt_u (local.get $p) (i32.const 64))))
      (if (i64.eq (local.get $total) (local.get $n)) (then (call $add_found (local.get $n))))
      (local.set $n (i64.add (local.get $n) (i64.const 1)))
      (br_if $numbers (i64.lt_u (local.get $n) (local.get $end)))))

  ;; ---- 3: tries each combination of digits once ----
  ;; A sum is narcissistic when its own digits are the combination that made it. Unlike Python, a step chooses how often one
  ;; digit occurs, and the ten digit counts are packed into one i64, 4 bits each. A table gives the packed counts of three
  ;; digits at once, so the check is a few additions and one comparison.

  ;; The packed count of one $digit: 1 << (4 * digit).
  (func $one (param $digit i32) (result i64)
    (i64.shl (i64.const 1) (i64.extend_i32_u (i32.shl (local.get $digit) (i32.const 2)))))

  (func $by_combinations (param $max_len i32)
    (local $i i32)
    (loop $table
      (i64.store offset=8192 (i32.shl (local.get $i) (i32.const 3))
        (i64.add
          (i64.add
            (call $one (i32.rem_u (local.get $i) (i32.const 10)))
            (call $one (i32.rem_u (i32.div_u (local.get $i) (i32.const 10)) (i32.const 10))))
          (call $one (i32.div_u (local.get $i) (i32.const 100)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $table (i32.lt_u (local.get $i) (i32.const 1000))))
    (global.set $length (i32.const 1))
    (loop $lengths
      (call $set_powers (global.get $length))
      ;; every sum is read as 15 digits, so the counts start with the zeros in front
      (call $extend (global.get $length) (i32.const 9) (i64.const 0)
        (i64.extend_i32_u (i32.sub (i32.const 15) (global.get $length))))
      (global.set $length (i32.add (global.get $length) (i32.const 1)))
      (br_if $lengths (i32.le_u (global.get $length) (local.get $max_len))))
    (call $sort))

  ;; Fills $places more places with the digits from $digit down to 0.
  ;; Note (wasmtime 51): calls cost time in a loop this small, so the check is written out inside. With a function for the
  ;; check and one for the table the search took 25 ms, now 11.
  (func $extend (param $places i32) (param $digit i32) (param $total i64) (param $counts i64)
    (local $power i64) (local $one i64) (local $high i32) (local $low i32) (local $thousands i32) (local $quotient i64)
    (local.set $power (i64.load offset=64 (i32.shl (local.get $digit) (i32.const 3))))
    (local.set $one (call $one (local.get $digit)))
    (loop $next
      (if (i32.ne (local.get $digit) (i32.const 1))
        (then
          (call $extend (local.get $places) (i32.sub (local.get $digit) (i32.const 1))
            (local.get $total) (local.get $counts)))
        (else
          ;; split the sum: $high and $low hold 9 digits each
          (local.set $quotient (i64.div_u (local.get $total) (i64.const 1000000000)))
          (local.set $high (i32.wrap_i64 (local.get $quotient)))
          (local.set $low (i32.wrap_i64
            (i64.sub (local.get $total) (i64.mul (local.get $quotient) (i64.const 1000000000)))))
          (local.set $thousands (i32.div_u (local.get $low) (i32.const 1000)))
          (if (i64.eq
                ;; the places that are left hold zeros, which add nothing to the sum
                (i64.add (local.get $counts) (i64.extend_i32_u (local.get $places)))
                (i64.add
                  (i64.add
                    (i64.add
                      (i64.load offset=8192 (i32.shl (i32.rem_u (local.get $low) (i32.const 1000)) (i32.const 3)))
                      (i64.load offset=8192 (i32.shl (i32.rem_u (local.get $thousands) (i32.const 1000)) (i32.const 3))))
                    (i64.load offset=8192 (i32.shl (i32.div_u (local.get $thousands) (i32.const 1000)) (i32.const 3))))
                  (i64.add
                    (i64.load offset=8192 (i32.shl (i32.rem_u (local.get $high) (i32.const 1000)) (i32.const 3)))
                    (i64.load offset=8192 (i32.shl
                      (i32.rem_u (i32.div_u (local.get $high) (i32.const 1000)) (i32.const 1000)) (i32.const 3))))))
            (then
              ;; the counts include the zeros in front, so the length is tested too
              (if (i32.eq (i32.sub (i32.const 64) (call $to_text (local.get $total))) (global.get $length))
                (then (call $add_found (local.get $total))))))))
      (local.set $total (i64.add (local.get $total) (local.get $power)))
      (local.set $counts (i64.add (local.get $counts) (local.get $one)))
      (local.set $places (i32.sub (local.get $places) (i32.const 1)))
      (br_if $next (i32.ge_s (local.get $places) (i32.const 0)))))

  ;; Insertion sort of the numbers found.
  (func $sort
    (local $i i32) (local $p i32) (local $number i64)
    (block $done
      (loop $next
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $done (i32.ge_u (local.get $i) (global.get $count)))
        (local.set $p (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 3))))
        (local.set $number (i64.load (local.get $p)))
        (block $placed
          (loop $shift
            (br_if $placed (i32.eq (local.get $p) (i32.const 512)))
            (br_if $placed (i64.le_u (i64.load (i32.sub (local.get $p) (i32.const 8))) (local.get $number)))
            (i64.store (local.get $p) (i64.load (i32.sub (local.get $p) (i32.const 8))))
            (local.set $p (i32.sub (local.get $p) (i32.const 8)))
            (br $shift)))
        (i64.store (local.get $p) (local.get $number))
        (br $next))))

  ;; ---- output ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (loop $next
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (local.set $n (i32.sub (local.get $n) (i32.const 1)))
      (br_if $next (local.get $n))))

  (func $put_int (param $n i64)
    (local $p i32)
    (local.set $p (call $to_text (local.get $n)))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  ;; "<name>, up to <max_len> digits: "
  (func $put_title (param $name i32) (param $name_len i32) (param $max_len i32)
    (call $put_str (local.get $name) (local.get $name_len))
    (call $put_str (i32.const 352) (i32.const 8))
    (call $put_int (i64.extend_i32_u (local.get $max_len)))
    (call $put_str (i32.const 368) (i32.const 9)))

  ;; Writes the output text to file descriptor $fd and empties it.
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 16)))  ;; monotonic clock, ns
    (i64.load (i32.const 16)))

  ;; ---- 4: tries each combination of digits that still fits ----
  ;; Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
  ;; next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
  ;; too, and those digits must fit the combination. That drops nearly all of the combinations early.
  ;; A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.

  ;; $result = $sum + $times * $power; all three are addresses of four i64.
  (func $add (param $sum i32) (param $power i32) (param $times i64) (param $result i32)
    (local $i i32) (local $value i64) (local $carry i64)
    (local.set $i (i32.const 24))
    (loop $next
      (local.set $value (i64.add (local.get $carry) (i64.add
        (i64.load (i32.add (local.get $sum) (local.get $i)))
        (i64.mul (i64.load (i32.add (local.get $power) (local.get $i))) (local.get $times)))))
      (local.set $carry (i64.div_u (local.get $value) (i64.const 1000000000000000)))
      (i64.store (i32.add (local.get $result) (local.get $i))
        (i64.sub (local.get $value) (i64.mul (local.get $carry) (i64.const 1000000000000000))))
      (local.set $i (i32.sub (local.get $i) (i32.const 8)))
      (br_if $next (i32.ge_s (local.get $i) (i32.const 0)))))

  (func $digit_at (param $sum i32) (param $place i32) (result i32)
    (i32.wrap_i64 (i64.rem_u
      (i64.div_u
        (i64.load (i32.add (local.get $sum) (i32.shl (i32.div_u (local.get $place) (i32.const 15)) (i32.const 3))))
        (i64.load offset=17600 (i32.shl (i32.rem_u (local.get $place) (i32.const 15)) (i32.const 3))))
      (i64.const 10))))

  ;; Fills $places more places with the digits from $digit down to 0. The first $fixed digits of the sum are known; the row of
  ;; $digit in the table of seen digits says how often each digit is among them, and $small how many of them are $digit or less.
  ;; The sum so far is in the row of $digit in the table of sums.
  (func $fill (param $digit i32) (param $places i32) (param $fixed i32) (param $small i32)
    (local $total i32) (local $top i32) (local $seen i32) (local $power i32) (local $first i32) (local $d i32) (local $now i32)
    (local $times i32)
    (local.set $total (i32.add (i32.const 16384) (i32.shl (local.get $digit) (i32.const 5))))
    (local.set $top (i32.add (i32.const 16704) (i32.shl (local.get $digit) (i32.const 5))))
    (local.set $power (i32.add (i32.const 17024) (i32.shl (local.get $digit) (i32.const 5))))
    (local.set $seen (i32.add (i32.const 17344) (i32.shl (local.get $digit) (i32.const 4))))
    (call $add (local.get $total) (local.get $power) (i64.extend_i32_u (local.get $places)) (local.get $top))
    ;; start with the row of the digit above
    (i64.store (local.get $seen) (i64.load offset=16 (local.get $seen)))
    (i64.store offset=8 (local.get $seen) (i64.load offset=24 (local.get $seen)))
    ;; the place of the first digit; those before it must stay 0
    (local.set $first (i32.sub (i32.const 60) (global.get $length)))
    (block $differs
      (loop $next
        (if (i32.eq (local.get $fixed) (i32.const 60))
          (then  ;; the limits are equal, and every digit fits
            (call $add_sum (local.get $total))
            (return)))
        (local.set $d (call $digit_at (local.get $total) (local.get $fixed)))
        (br_if $differs (i32.ne (local.get $d) (call $digit_at (local.get $top) (local.get $fixed))))
        (if (i32.lt_u (local.get $fixed) (local.get $first))
          (then (if (local.get $d) (then (return))))
          (else
            (if (i32.and (i32.eqz (local.get $d))
                  (i32.and (i32.eq (local.get $fixed) (local.get $first)) (i32.gt_u (global.get $length) (i32.const 1))))
              (then (return)))
            (local.set $now (i32.add (i32.load8_u (i32.add (local.get $seen) (local.get $d))) (i32.const 1)))
            (i32.store8 (i32.add (local.get $seen) (local.get $d)) (local.get $now))
            (if (i32.gt_u (local.get $d) (local.get $digit))
              (then (if (i32.gt_u (local.get $now) (i32.load8_u offset=17520 (local.get $d))) (then (return))))
              (else
                (local.set $small (i32.add (local.get $small) (i32.const 1)))
                (if (i32.gt_u (local.get $small) (local.get $places)) (then (return)))))))
        (local.set $fixed (i32.add (local.get $fixed) (i32.const 1)))
        (br $next)))
    (local.set $times (i32.load8_u (i32.add (local.get $seen) (local.get $digit))))
    (local.set $small (i32.sub (local.get $small) (local.get $times)))
    (block $done
      (loop $next
        (br_if $done (i32.gt_s (local.get $times) (i32.sub (local.get $places) (local.get $small))))
        (i32.store8 offset=17520 (local.get $digit) (local.get $times))
        (call $add (local.get $total) (local.get $power) (i64.extend_i32_u (local.get $times))
          (i32.sub (local.get $total) (i32.const 32)))
        (call $fill (i32.sub (local.get $digit) (i32.const 1)) (i32.sub (local.get $places) (local.get $times))
          (local.get $fixed) (local.get $small))
        (local.set $times (i32.add (local.get $times) (i32.const 1)))
        (br $next))))

  ;; Keeps a sum as a text of 60 digits, and keeps the texts in order: they are all equally long, so that is the order of
  ;; the numbers too.
  (func $add_sum (param $sum i32)
    (local $text i32) (local $i i32)
    (local.set $text (i32.add (i32.const 20480) (i32.mul (global.get $count) (i32.const 60))))
    (loop $digits
      (i32.store8 (i32.add (local.get $text) (local.get $i))
        (i32.add (i32.const 48) (call $digit_at (local.get $sum) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $digits (i32.lt_u (local.get $i) (i32.const 60))))
    (global.set $count (i32.add (global.get $count) (i32.const 1)))
    (block $placed
      (loop $shift
        (br_if $placed (i32.eq (local.get $text) (i32.const 20480)))
        (br_if $placed (i32.eqz (call $swap_if_less (local.get $text) (i32.sub (local.get $text) (i32.const 60)))))
        (local.set $text (i32.sub (local.get $text) (i32.const 60)))
        (br $shift))))

  ;; Swaps two texts when $a comes before $b, and returns whether it did.
  (func $swap_if_less (param $a i32) (param $b i32) (result i32)
    (local $i i32) (local $x i32) (local $y i32)
    (block $differs
      (loop $next
        (local.set $x (i32.load8_u (i32.add (local.get $a) (local.get $i))))
        (local.set $y (i32.load8_u (i32.add (local.get $b) (local.get $i))))
        (br_if $differs (i32.ne (local.get $x) (local.get $y)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $next (i32.lt_u (local.get $i) (i32.const 60)))))
    (if (i32.ge_u (local.get $x) (local.get $y)) (then (return (i32.const 0))))
    (loop $next
      (local.set $x (i32.load8_u (i32.add (local.get $a) (local.get $i))))
      (i32.store8 (i32.add (local.get $a) (local.get $i)) (i32.load8_u (i32.add (local.get $b) (local.get $i))))
      (i32.store8 (i32.add (local.get $b) (local.get $i)) (local.get $x))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 60))))
    (i32.const 1))

  (func $by_fitting (param $max_len i32)
    (local $i i32) (local $address i32)
    (loop $units
      (i64.store offset=17600 (i32.shl (local.get $i) (i32.const 3))
        (call $power (i64.const 10) (i32.sub (i32.const 14) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $units (i32.lt_u (local.get $i) (i32.const 15))))
    ;; every digit ** 0 is 1
    (memory.fill (i32.const 17024) (i32.const 0) (i32.const 320))
    (local.set $i (i32.const 0))
    (loop $powers
      (i64.store offset=17048 (i32.shl (local.get $i) (i32.const 5)) (i64.const 1))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $powers (i32.lt_u (local.get $i) (i32.const 10))))
    (global.set $length (i32.const 1))
    (loop $lengths
      ;; the powers of this length are those of the length before, times the digit
      (local.set $i (i32.const 0))
      (loop $powers
        (local.set $address (i32.add (i32.const 17024) (i32.shl (local.get $i) (i32.const 5))))
        (call $add (i32.const 17728) (local.get $address) (i64.extend_i32_u (local.get $i)) (local.get $address))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $powers (i32.lt_u (local.get $i) (i32.const 10))))
      (call $fill (i32.const 9) (global.get $length) (i32.const 0) (i32.const 0))
      (global.set $length (i32.add (global.get $length) (i32.const 1)))
      (br_if $lengths (i32.le_u (global.get $length) (local.get $max_len)))))

  ;; Writes text number $i without its zeros in front.
  (func $put_sum (param $i i32)
    (local $p i32) (local $last i32)
    (local.set $p (i32.add (i32.const 20480) (i32.mul (local.get $i) (i32.const 60))))
    (local.set $last (i32.add (local.get $p) (i32.const 59)))
    (block $done
      (loop $next
        (br_if $done (i32.eq (local.get $p) (local.get $last)))
        (br_if $done (i32.ne (i32.load8_u (local.get $p)) (i32.const 48)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next)))
    (call $put_str (local.get $p) (i32.add (i32.sub (local.get $last) (local.get $p)) (i32.const 1))))

  (type $search (func (param i32)))
  (table funcref (elem $by_division $by_text $by_combinations $by_fitting))

  (func $report (param $name i32) (param $name_len i32) (param $search i32) (param $max_len i32)
    (local $start i64) (local $us i64) (local $i i32)
    (global.set $count (i32.const 0))
    (local.set $start (call $now))
    (call_indirect (type $search) (local.get $max_len) (local.get $search))
    (local.set $us (i64.div_u (i64.sub (call $now) (local.get $start)) (i64.const 1000)))

    (call $put_title (local.get $name) (local.get $name_len) (local.get $max_len))
    (call $put_int (i64.extend_i32_u (global.get $count)))
    (call $put_str (i32.const 384) (i32.const 7))
    (loop $numbers
      (if (local.get $i) (then (call $putc (i32.const 32))))
      (if (i32.eq (local.get $search) (i32.const 3))
        (then (call $put_sum (local.get $i)))
        (else (call $put_int (i64.load offset=512 (i32.shl (local.get $i) (i32.const 3))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $numbers (i32.lt_u (local.get $i) (global.get $count))))
    (call $putc (i32.const 10))
    (call $flush (i32.const 1))

    ;; milliseconds with three decimals, from whole microseconds
    (call $put_title (local.get $name) (local.get $name_len) (local.get $max_len))
    (call $put_int (i64.div_u (local.get $us) (i64.const 1000)))
    (call $putc (i32.const 46))
    (local.set $us (i64.rem_u (local.get $us) (i64.const 1000)))
    (call $put_int (i64.div_u (local.get $us) (i64.const 100)))
    (call $put_int (i64.rem_u (i64.div_u (local.get $us) (i64.const 10)) (i64.const 10)))
    (call $put_int (i64.rem_u (local.get $us) (i64.const 10)))
    (call $put_str (i32.const 400) (i32.const 4))
    (call $flush (i32.const 2)))

  (func $main (export "_start")
    (call $report (i32.const 256) (i32.const 25) (i32.const 0) (i32.const 6))
    (call $report (i32.const 288) (i32.const 21) (i32.const 1) (i32.const 6))
    (call $report (i32.const 320) (i32.const 26) (i32.const 2) (i32.const 6))
    (call $report (i32.const 320) (i32.const 26) (i32.const 2) (i32.const 15))
    (call $report (i32.const 416) (i32.const 27) (i32.const 3) (i32.const 15))
    (call $report (i32.const 416) (i32.const 27) (i32.const 3) (i32.const 60)))
)
