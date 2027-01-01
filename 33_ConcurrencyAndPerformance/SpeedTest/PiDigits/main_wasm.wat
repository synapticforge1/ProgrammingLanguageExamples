;; Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
;; Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
;; whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
;; The results go to stdout, the times to stderr.
;; WebAssembly text format using WASI preview 1. Large whole numbers are written out here: a number is the address of its length (i32),
;; and its words of 64 bits follow 8 bytes later, the lowest first. i64.mul_wide_u and i64.add128 calculate with 128 bits.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 64)
  ;; Memory layout:
  ;;   0..7       iovec for fd_write        8..11      bytes-written result
  ;;   16..23     clock_time_get result
  ;;   256..      text pieces, each ending in a zero byte (data segments below)
  ;;   1024..     output text
  ;;   4096..     the digits of pi
  ;;   16384..    memory that $allocate hands out; each report starts again at the beginning
  (global $out (mut i32) (i32.const 1024))     ;; end of the output text
  (global $digits i32 (i32.const 4096))
  (global $free (mut i32) (i32.const 16384))

  (data (i32.const 256) "One digit at a time")
  (data (i32.const 288) "Nine digits at a time")
  (data (i32.const 320) "All at once")
  (data (i32.const 336) ", ")
  (data (i32.const 344) " digits: ")
  (data (i32.const 360) "ends in ")
  (data (i32.const 376) ", sum of the digits = ")
  (data (i32.const 408) " ms\n")

  (type $pi_digits (func (param i32)))
  (table funcref (elem $one_digit_at_a_time $nine_digits_at_a_time $all_at_once))

  (func $allocate (param $bytes i32) (result i32)
    (global.get $free)
    (global.set $free (i32.and (i32.add (i32.add (global.get $free) (local.get $bytes)) (i32.const 7)) (i32.const -8))))

  ;; An array of $count 32-bit numbers that are all 2.
  (func $twos (param $count i32) (result i32) (local $p i32) (local $end i32)
    (local.set $p (call $allocate (i32.shl (local.get $count) (i32.const 2))))
    (local.set $end (i32.add (local.get $p) (i32.shl (local.get $count) (i32.const 2))))
    (local.get $p)
    (loop $next
      (i32.store (local.get $p) (i32.const 2))
      (local.set $p (i32.add (local.get $p) (i32.const 4)))
      (br_if $next (i32.lt_u (local.get $p) (local.get $end)))))

  ;; The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
  ;; all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
  ;; of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
  (func $one_digit_at_a_time (param $n i32)
    (local $places i32) (local $rest i32) (local $p i32) (local $i i32) (local $odd i32) (local $number i32) (local $carry i32)
    (local $digit i32) (local $end i32)
    (local.set $places (i32.add (i32.div_u (i32.mul (i32.add (local.get $n) (i32.const 10)) (i32.const 10)) (i32.const 3)) (i32.const 10)))
    (local.set $rest (call $twos (local.get $places)))
    (local.set $end (global.get $digits))
    (loop $digits
      (local.set $carry (i32.const 0))
      (local.set $i (i32.sub (local.get $places) (i32.const 1)))
      (loop $place
        (local.set $p (i32.add (local.get $rest) (i32.shl (local.get $i) (i32.const 2))))
        (local.set $odd (i32.add (i32.shl (local.get $i) (i32.const 1)) (i32.const 1)))
        (local.set $number (i32.add (i32.mul (i32.load (local.get $p)) (i32.const 10)) (local.get $carry)))
        (i32.store (local.get $p) (i32.rem_u (local.get $number) (local.get $odd)))
        (local.set $carry (i32.mul (i32.div_u (local.get $number) (local.get $odd)) (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br_if $place (local.get $i)))
      (local.set $number (i32.add (i32.mul (i32.load (local.get $rest)) (i32.const 10)) (local.get $carry)))
      (local.set $digit (i32.div_u (local.get $number) (i32.const 10)))
      (i32.store (local.get $rest) (i32.rem_u (local.get $number) (i32.const 10)))
      ;; A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
      (if (i32.eq (local.get $digit) (i32.const 10))
        (then
          (local.set $digit (i32.const 0))
          (local.set $p (i32.sub (local.get $end) (i32.const 1)))
          (block $done
            (loop $nines
              (br_if $done (i32.ne (i32.load8_u (local.get $p)) (i32.const 57)))
              (i32.store8 (local.get $p) (i32.const 48))
              (local.set $p (i32.sub (local.get $p) (i32.const 1)))
              (br $nines)))
          (i32.store8 (local.get $p) (i32.add (i32.load8_u (local.get $p)) (i32.const 1)))))
      (i32.store8 (local.get $end) (i32.add (i32.const 48) (local.get $digit)))
      (local.set $end (i32.add (local.get $end) (i32.const 1)))
      (br_if $digits (i32.lt_u (local.get $end) (i32.add (global.get $digits) (i32.add (local.get $n) (i32.const 10)))))))

  ;; The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
  ;; leave out the last 30 places of the one before. The last group is a spare one.
  (func $nine_digits_at_a_time (param $n i32)
    (local $passes i32) (local $done i32) (local $rest i32) (local $groups i32) (local $p i32) (local $i i64) (local $odd i64)
    (local $number i64) (local $whole i64) (local $carry i64) (local $end i32)
    (local.set $passes (i32.add (i32.div_u (i32.add (local.get $n) (i32.const 7)) (i32.const 9)) (i32.const 1)))
    (local.set $rest (call $twos (i32.add (i32.mul (local.get $passes) (i32.const 30)) (i32.const 10))))
    (local.set $groups (call $allocate (i32.shl (local.get $passes) (i32.const 3))))
    (loop $pass
      (local.set $carry (i64.const 0))
      (local.set $i (i64.extend_i32_u
        (i32.add (i32.mul (i32.sub (local.get $passes) (local.get $done)) (i32.const 30)) (i32.const 9))))
      (local.set $p (i32.add (local.get $rest) (i32.shl (i32.wrap_i64 (local.get $i)) (i32.const 2))))
      (loop $place
        (local.set $odd (i64.add (i64.shl (local.get $i) (i64.const 1)) (i64.const 1)))
        (local.set $number (i64.add (i64.mul (i64.load32_u (local.get $p)) (i64.const 1000000000)) (local.get $carry)))
        (local.set $whole (i64.div_u (local.get $number) (local.get $odd)))
        (i64.store32 (local.get $p) (i64.sub (local.get $number) (i64.mul (local.get $whole) (local.get $odd))))
        (local.set $carry (i64.mul (local.get $whole) (local.get $i)))
        (local.set $p (i32.sub (local.get $p) (i32.const 4)))
        (local.set $i (i64.sub (local.get $i) (i64.const 1)))
        (br_if $place (i64.ne (local.get $i) (i64.const 0))))
      (local.set $p (i32.add (local.get $groups) (i32.shl (local.get $done) (i32.const 3))))
      (if (i32.eqz (local.get $done))
        (then (local.set $carry (i64.add (local.get $carry) (i64.const 2000000000))))  ;; the first group is 3141592653
        (else
          (if (i64.ge_u (local.get $carry) (i64.const 1000000000))
            (then
              (local.set $carry (i64.sub (local.get $carry) (i64.const 1000000000)))
              (local.set $end (i32.sub (local.get $p) (i32.const 8)))
              (block $found
                (loop $nines
                  (br_if $found (i64.ne (i64.load (local.get $end)) (i64.const 999999999)))
                  (i64.store (local.get $end) (i64.const 0))
                  (local.set $end (i32.sub (local.get $end) (i32.const 8)))
                  (br $nines)))
              (i64.store (local.get $end) (i64.add (i64.load (local.get $end)) (i64.const 1)))))))
      (i64.store (local.get $p) (local.get $carry))
      (local.set $done (i32.add (local.get $done) (i32.const 1)))
      (br_if $pass (i32.lt_u (local.get $done) (local.get $passes))))
    ;; The first group has ten digits and the others nine.
    (local.set $end (global.get $digits))
    (local.set $done (i32.const 10))
    (loop $group
      (call $digits_of (i64.load (local.get $groups)) (local.get $end) (local.get $done))
      (local.set $end (i32.add (local.get $end) (local.get $done)))
      (local.set $done (i32.const 9))
      (local.set $groups (i32.add (local.get $groups) (i32.const 8)))
      (br_if $group (i32.lt_u (local.get $groups) (i32.add (local.get $p) (i32.const 8))))))

  ;; Writes the last $count digits of $number at $p.
  (func $digits_of (param $number i64) (param $p i32) (param $count i32)
    (loop $next
      (local.set $count (i32.sub (local.get $count) (i32.const 1)))
      (i64.store8 (i32.add (local.get $p) (local.get $count))
        (i64.add (i64.const 48) (i64.rem_u (local.get $number) (i64.const 10))))
      (local.set $number (i64.div_u (local.get $number) (i64.const 10)))
      (br_if $next (local.get $count))))

  ;; ---- large whole numbers ----
  (func $word (param $number i32) (param $i i32) (result i32)  ;; the address of word $i
    (i32.add (i32.add (local.get $number) (i32.const 8)) (i32.shl (local.get $i) (i32.const 3))))

  ;; A number with room for $length words and one more.
  (func $new (param $length i32) (result i32) (local $number i32)
    (local.set $number (call $allocate (i32.add (i32.shl (local.get $length) (i32.const 3)) (i32.const 16))))
    (i32.store (local.get $number) (local.get $length))
    (local.get $number))

  ;; The same number without zero words at the top.
  (func $trim (param $number i32) (result i32) (local $length i32)
    (local.set $length (i32.load (local.get $number)))
    (loop $next
      (if (i64.eqz (i64.load (call $word (local.get $number) (i32.sub (local.get $length) (i32.const 1)))))
        (then
          (local.set $length (i32.sub (local.get $length) (i32.const 1)))
          (br_if $next (local.get $length)))))
    (i32.store (local.get $number) (local.get $length))
    (local.get $number))

  (func $small (param $value i64) (result i32) (local $number i32)
    (local.set $number (call $new (i32.const 1)))
    (i64.store offset=8 (local.get $number) (local.get $value))
    (local.get $number))

  ;; to[0..length-1] = from[..] * $by + to[..] + carry; returns the last carry.
  (func $multiply_add (param $to i32) (param $from i32) (param $length i32) (param $by i64) (result i64)
    (local $end i32) (local $carry i64) (local $low i64)
    (local.set $end (i32.add (local.get $from) (i32.shl (local.get $length) (i32.const 3))))
    (loop $next
      (local.set $low (local.set $carry
        (i64.add128
          (i64.add128 (i64.mul_wide_u (local.get $by) (i64.load (local.get $from))) (local.get $carry) (i64.const 0))
          (i64.load (local.get $to)) (i64.const 0))))
      (i64.store (local.get $to) (local.get $low))
      (local.set $to (i32.add (local.get $to) (i32.const 8)))
      (local.set $from (i32.add (local.get $from) (i32.const 8)))
      (br_if $next (i32.lt_u (local.get $from) (local.get $end))))
    (local.get $carry))

  (func $mul (param $a i32) (param $b i32) (result i32) (local $number i32) (local $i i32) (local $length i32)
    (local.set $length (i32.load (local.get $b)))
    (local.set $number (call $new (i32.add (i32.load (local.get $a)) (local.get $length))))
    (memory.fill (call $word (local.get $number) (i32.const 0)) (i32.const 0) (i32.shl (i32.load (local.get $number)) (i32.const 3)))
    (loop $next
      (i64.store (call $word (local.get $number) (i32.add (local.get $i) (local.get $length)))
        (call $multiply_add
          (call $word (local.get $number) (local.get $i))
          (call $word (local.get $b) (i32.const 0))
          (local.get $length)
          (i64.load (call $word (local.get $a) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.load (local.get $a)))))
    (call $trim (local.get $number)))

  ;; a + b, or a - b when $subtract is 1; a must be the larger one.
  (func $add (param $a i32) (param $b i32) (param $subtract i32) (result i32)
    (local $number i32) (local $i i32) (local $x i64) (local $low i64) (local $carry i64)
    (if (i32.lt_u (i32.load (local.get $a)) (i32.load (local.get $b)))
      (then (return (call $add (local.get $b) (local.get $a) (local.get $subtract)))))
    (local.set $number (call $new (i32.add (i32.load (local.get $a)) (i32.const 1))))
    (loop $next
      (local.set $x (i64.const 0))
      (if (i32.lt_u (local.get $i) (i32.load (local.get $b)))
        (then (local.set $x (i64.load (call $word (local.get $b) (local.get $i))))))
      (if (local.get $subtract)
        (then
          (local.set $low (local.set $carry (i64.sub128
            (i64.sub128 (i64.load (call $word (local.get $a) (local.get $i))) (i64.const 0) (local.get $x) (i64.const 0))
            (i64.and (local.get $carry) (i64.const 1)) (i64.const 0)))))
        (else
          (local.set $low (local.set $carry (i64.add128
            (i64.add128 (i64.load (call $word (local.get $a) (local.get $i))) (i64.const 0) (local.get $x) (i64.const 0))
            (local.get $carry) (i64.const 0))))))
      (i64.store (call $word (local.get $number) (local.get $i)) (local.get $low))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.load (local.get $a)))))
    (i64.store (call $word (local.get $number) (local.get $i))
      (select (i64.const 0) (local.get $carry) (local.get $subtract)))
    (call $trim (local.get $number)))

  ;; Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
  ;; have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
  ;; The signs of the terms alternate, so t is negative when a is odd; this returns its size without the sign.
  (func $add_terms (param $a i32) (param $b i32) (result i32 i32 i32)
    (local $k i64) (local $middle i32) (local $p i32) (local $q i32) (local $t i32) (local $p2 i32) (local $q2 i32) (local $t2 i32)
    (if (i32.eq (i32.sub (local.get $b) (local.get $a)) (i32.const 1))
      (then
        (if (i32.eqz (local.get $a))
          (then (return (call $small (i64.const 1)) (call $small (i64.const 1)) (call $small (i64.const 13591409)))))
        (local.set $k (i64.extend_i32_u (local.get $a)))
        (local.set $p (call $small (i64.mul
          (i64.sub (i64.mul (local.get $k) (i64.const 6)) (i64.const 5))
          (i64.mul
            (i64.sub (i64.mul (local.get $k) (i64.const 2)) (i64.const 1))
            (i64.sub (i64.mul (local.get $k) (i64.const 6)) (i64.const 1))))))
        (return
          (local.get $p)
          (call $mul
            (call $small (i64.mul (local.get $k) (i64.mul (local.get $k) (local.get $k))))
            (call $small (i64.const 10939058860032000)))
          (call $mul (local.get $p)
            (call $small (i64.add (i64.mul (local.get $k) (i64.const 545140134)) (i64.const 13591409)))))))
    (local.set $middle (i32.shr_u (i32.add (local.get $a) (local.get $b)) (i32.const 1)))
    (local.set $p (local.set $q (local.set $t (call $add_terms (local.get $a) (local.get $middle)))))
    (local.set $p2 (local.set $q2 (local.set $t2 (call $add_terms (local.get $middle) (local.get $b)))))
    (call $mul (local.get $p) (local.get $p2))
    (call $mul (local.get $q) (local.get $q2))
    (call $add
      (call $mul (local.get $t) (local.get $q2))
      (call $mul (local.get $p) (local.get $t2))
      (i32.and (i32.xor (local.get $a) (local.get $middle)) (i32.const 1))))

  ;; The words of $number from word $from on, shifted left by $shift bits, as a number with $zeros zero words below them and one
  ;; word more at the top.
  (func $shifted (param $number i32) (param $from i32) (param $shift i64) (param $zeros i32) (result i32)
    (local $result i32) (local $i i32) (local $count i32) (local $word i64) (local $before i64)
    (local.set $count (i32.sub (i32.load (local.get $number)) (local.get $from)))
    (local.set $result (call $new (i32.add (i32.add (local.get $count) (local.get $zeros)) (i32.const 1))))
    (memory.fill (call $word (local.get $result) (i32.const 0)) (i32.const 0) (i32.shl (local.get $zeros) (i32.const 3)))
    (loop $next
      (local.set $word (i64.const 0))
      (if (i32.lt_u (local.get $i) (local.get $count))
        (then (local.set $word (i64.load (call $word (local.get $number) (i32.add (local.get $from) (local.get $i)))))))
      (i64.store (call $word (local.get $result) (i32.add (local.get $i) (local.get $zeros)))
        (i64.or
          (i64.shl (local.get $word) (local.get $shift))
          (i64.shr_u (i64.shr_u (local.get $before) (i64.const 1)) (i64.sub (i64.const 63) (local.get $shift)))))
      (local.set $before (local.get $word))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.le_u (local.get $i) (local.get $count))))
    (local.get $result))

  ;; (2 ** 128 - 1) / d - 2 ** 64, for a d whose top bit is 1. Multiplying by it replaces dividing by d.
  (func $reciprocal (param $d i64) (result i64) (local $high i64) (local $low i64) (local $i i32) (local $top i64)
    (local.set $high (i64.xor (local.get $d) (i64.const -1)))
    (local.set $low (i64.const -1))
    (loop $bit
      (local.set $top (i64.shr_u (local.get $high) (i64.const 63)))
      (local.set $high (i64.or (i64.shl (local.get $high) (i64.const 1)) (i64.shr_u (local.get $low) (i64.const 63))))
      (local.set $low (i64.shl (local.get $low) (i64.const 1)))
      (if (i32.or (i64.ne (local.get $top) (i64.const 0)) (i64.ge_u (local.get $high) (local.get $d)))
        (then
          (local.set $high (i64.sub (local.get $high) (local.get $d)))
          (local.set $low (i64.or (local.get $low) (i64.const 1)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $bit (i32.lt_u (local.get $i) (i32.const 64))))
    (local.get $low))

  ;; (high, low) / d, where high < d and $v is the reciprocal of d. By Niels Moller and Torbjorn Granlund.
  (func $divide_word (param $high i64) (param $low i64) (param $d i64) (param $v i64) (result i64)
    (local $q i64) (local $q0 i64) (local $r i64)
    (local.set $q0 (local.set $q (i64.add128
      (i64.mul_wide_u (local.get $v) (local.get $high)) (local.get $low) (local.get $high))))
    (local.set $q (i64.add (local.get $q) (i64.const 1)))
    (local.set $r (i64.sub (local.get $low) (i64.mul (local.get $q) (local.get $d))))
    (if (i64.gt_u (local.get $r) (local.get $q0))
      (then
        (local.set $q (i64.sub (local.get $q) (i64.const 1)))
        (local.set $r (i64.add (local.get $r) (local.get $d)))))
    (i64.add (local.get $q) (i64.extend_i32_u (i64.ge_u (local.get $r) (local.get $d)))))

  ;; a * 2 ** (64 * $zeros) / b as a number of $zeros + 1 words, by long division. Only the first $zeros + 3 words of b matter for it.
  (func $divide (param $a i32) (param $b i32) (param $zeros i32) (result i32)
    (local $cut i32) (local $shift i64) (local $length i32) (local $i i32) (local $top i32) (local $d i64) (local $v i64)
    (local $q i64) (local $result i32) (local $row i32) (local $j i32) (local $low i64) (local $carry i64) (local $borrow i64)
    (local.set $length (i32.load (local.get $b)))
    (local.set $cut (i32.sub (local.get $length) (i32.add (local.get $zeros) (i32.const 3))))
    (if (i32.lt_s (local.get $cut) (i32.const 0)) (then (local.set $cut (i32.const 0))))
    (local.set $length (i32.sub (local.get $length) (local.get $cut)))
    (local.set $shift (i64.clz (i64.load (call $word (local.get $b) (i32.sub (i32.load (local.get $b)) (i32.const 1))))))
    (local.set $a (call $shifted (local.get $a) (local.get $cut) (local.get $shift) (local.get $zeros)))
    (local.set $b (call $shifted (local.get $b) (local.get $cut) (local.get $shift) (i32.const 0)))
    (local.set $d (i64.load (call $word (local.get $b) (i32.sub (local.get $length) (i32.const 1)))))
    (local.set $v (call $reciprocal (local.get $d)))
    (local.set $i (i32.sub (i32.sub (i32.load (local.get $a)) (local.get $length)) (i32.const 1)))
    (local.set $result (call $new (i32.add (local.get $i) (i32.const 1))))
    (loop $next
      ;; The next word of the result, from the first two words of what is left of a. It is at most 2 too high.
      (local.set $top (call $word (local.get $a) (i32.add (local.get $i) (local.get $length))))
      (local.set $q (i64.const -1))
      (if (i64.lt_u (i64.load (local.get $top)) (local.get $d))
        (then (local.set $q (call $divide_word
          (i64.load (local.get $top)) (i64.load (i32.sub (local.get $top) (i32.const 8))) (local.get $d) (local.get $v)))))
      ;; Subtract that many times b.
      (local.set $row (call $word (local.get $a) (local.get $i)))
      (local.set $j (call $word (local.get $b) (i32.const 0)))
      (local.set $carry (i64.const 0))
      (loop $subtract
        (local.set $low (local.set $carry (i64.add128
          (i64.mul_wide_u (local.get $q) (i64.load (local.get $j))) (local.get $carry) (i64.const 0))))
        (local.set $low (local.set $borrow (i64.sub128
          (i64.load (local.get $row)) (i64.const 0) (local.get $low) (i64.const 0))))
        (i64.store (local.get $row) (local.get $low))
        (local.set $carry (i64.sub (local.get $carry) (local.get $borrow)))
        (local.set $j (i32.add (local.get $j) (i32.const 8)))
        (local.set $row (i32.add (local.get $row) (i32.const 8)))
        (br_if $subtract (i32.lt_u (local.get $row) (local.get $top))))
      (local.set $low (i64.sub (i64.load (local.get $top)) (local.get $carry)))
      ;; While that was too much, add b back once.
      (block $done
        (loop $add_back
          (br_if $done (i64.eqz (local.get $low)))
          (local.set $q (i64.sub (local.get $q) (i64.const 1)))
          (local.set $low (i64.add (local.get $low) (call $multiply_add
            (call $word (local.get $a) (local.get $i)) (call $word (local.get $b) (i32.const 0)) (local.get $length) (i64.const 1))))
          (br $add_back)))
      (i64.store (call $word (local.get $result) (local.get $i)) (local.get $q))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $next (i32.ge_s (local.get $i) (i32.const 0))))
    (local.get $result))

  ;; Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum. The fraction x / y is very close to
  ;; sqrt(10005) when x * x - 10005 * y * y = 1, as for 4001 / 40. Each step doubles the number of correct digits.
  (func $all_at_once (param $n i32)
    (local $p i32) (local $q i32) (local $t i32) (local $x i32) (local $y i32) (local $exact i32) (local $zeros i32) (local $pi i32)
    (local $i i32) (local $end i32) (local $carry i64) (local $low i64)
    (local.set $p (local.set $q (local.set $t
      (call $add_terms (i32.const 0) (i32.add (i32.div_u (local.get $n) (i32.const 14)) (i32.const 2))))))
    (local.set $x (call $small (i64.const 4001)))
    (local.set $y (call $small (i64.const 40)))
    (local.set $exact (i32.const 7))
    (loop $double
      (local.set $y (call $mul (local.get $x) (local.get $y)))
      (local.set $y (call $add (local.get $y) (local.get $y) (i32.const 0)))
      (local.set $x (call $mul (local.get $x) (local.get $x)))
      (local.set $x (call $add (call $add (local.get $x) (local.get $x) (i32.const 0)) (call $small (i64.const 1)) (i32.const 1)))
      (local.set $exact (i32.shl (local.get $exact) (i32.const 1)))
      (br_if $double (i32.lt_u (local.get $exact) (i32.add (local.get $n) (i32.const 10)))))
    ;; Pi with $zeros words after the point; a word holds 19.26 digits. Multiplying those by 10 ** 18 brings out 18 digits, and then
    ;; fewer words are needed for the rest.
    (local.set $zeros (i32.add (i32.div_u (local.get $n) (i32.const 19)) (i32.const 2)))
    (local.set $pi (call $divide
      (call $mul (call $mul (local.get $x) (local.get $q)) (call $small (i64.const 426880)))
      (call $mul (local.get $y) (local.get $t))
      (local.get $zeros)))
    (i32.store8 (global.get $digits) (i32.const 51))  ;; the 3 before the point
    (local.set $end (i32.add (global.get $digits) (i32.const 1)))
    (loop $group
      (local.set $carry (i64.const 0))
      (loop $word
        (local.set $low (local.set $carry (i64.add128
          (i64.mul_wide_u (i64.load (call $word (local.get $pi) (local.get $i))) (i64.const 1000000000000000000))
          (local.get $carry) (i64.const 0))))
        (i64.store (call $word (local.get $pi) (local.get $i)) (local.get $low))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $word (i32.lt_u (local.get $i) (local.get $zeros))))
      (call $digits_of (local.get $carry) (local.get $end) (i32.const 18))
      (local.set $end (i32.add (local.get $end) (i32.const 18)))
      (local.set $exact (i32.sub (i32.add (global.get $digits) (local.get $n)) (local.get $end)))
      (if (i32.gt_s (local.get $exact) (i32.const 0))
        (then
          (local.set $i (i32.sub (local.get $zeros) (i32.add (i32.div_u (local.get $exact) (i32.const 19)) (i32.const 2))))
          (if (i32.lt_s (local.get $i) (i32.const 0)) (then (local.set $i (i32.const 0))))
          (br $group)))))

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

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; Writes the output text to file descriptor $fd and empties it.
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 16)))  ;; monotonic clock, ns
    (i64.load (i32.const 16)))

  (func $title (param $name i32) (param $n i32)
    (call $put_str (local.get $name))
    (call $put_str (i32.const 336))
    (call $put_int (local.get $n))
    (call $put_str (i32.const 344)))

  (func $report (param $name i32) (param $n i32) (param $pi_digits i32)
    (local $start i64) (local $us i32) (local $i i32) (local $sum i32)
    (global.set $free (i32.const 16384))
    (local.set $start (call $now))
    (call_indirect (type $pi_digits) (local.get $n) (local.get $pi_digits))
    (local.set $us (i32.wrap_i64 (i64.div_u (i64.sub (call $now) (local.get $start)) (i64.const 1000))))
    (loop $next
      (local.set $sum (i32.add (local.get $sum)
        (i32.sub (i32.load8_u (i32.add (global.get $digits) (local.get $i))) (i32.const 48))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (local.get $n))))
    (call $title (local.get $name) (local.get $n))
    (call $put_str (i32.const 360))
    (local.set $i (i32.sub (local.get $n) (i32.const 10)))
    (loop $last
      (call $putc (i32.load8_u (i32.add (global.get $digits) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $last (i32.lt_u (local.get $i) (local.get $n))))
    (call $put_str (i32.const 376))
    (call $put_int (local.get $sum))
    (call $putc (i32.const 10))
    (call $flush (i32.const 1))
    (call $title (local.get $name) (local.get $n))
    (call $put_int (i32.div_u (local.get $us) (i32.const 1000)))
    (call $putc (i32.const 46))
    (call $digits_of (i64.extend_i32_u (local.get $us)) (global.get $out) (i32.const 3))
    (global.set $out (i32.add (global.get $out) (i32.const 3)))
    (call $put_str (i32.const 408))
    (call $flush (i32.const 2)))

  (func $main (export "_start")
    (call $report (i32.const 256) (i32.const 1000) (i32.const 0))
    (call $report (i32.const 288) (i32.const 1000) (i32.const 1))
    (call $report (i32.const 320) (i32.const 1000) (i32.const 2))
    (call $report (i32.const 320) (i32.const 10000) (i32.const 2)))
)
