;; Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
;; A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7    iovec for fd_write      8..11  bytes-written result
  ;;   16..25  one output line: "d.ddddddd\n"

  (global $state (mut i64) (i64.const 1))

  (func $coordinate (result i64)
    (global.set $state
      (i64.rem_s (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (i64.sub (i64.mul (i64.const 2) (global.get $state)) (i64.const 2147483647)))

  ;; Throws the points and returns how many fall inside the circle.
  (func $hits (param $throws i32) (result i32)
    (local $x i64) (local $y i64) (local $hit i32)
    (loop $next
      (local.set $x (call $coordinate))
      (local.set $y (call $coordinate))
      ;; 4611686014132420609 = 2147483647^2
      (local.set $hit
        (i32.add (local.get $hit)
          (i64.lt_s
            (i64.add (i64.mul (local.get $x) (local.get $x)) (i64.mul (local.get $y) (local.get $y)))
            (i64.const 4611686014132420609))))
      (local.set $throws (i32.sub (local.get $throws) (i32.const 1)))
      (br_if $next (local.get $throws)))
    (local.get $hit))

  ;; Prints 4 * hits / throws with 7 decimals, worked out as a count of 1e-7 steps.
  (func $estimate (param $throws i32) (local $v i32) (local $p i32)
    (local.set $v
      (i32.mul (i32.mul (i32.const 4) (call $hits (local.get $throws)))
        (i32.div_u (i32.const 10000000) (local.get $throws))))
    (i32.store8 (i32.const 25) (i32.const 10))
    (local.set $p (i32.const 24))
    (loop $digit
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (br_if $digit (i32.ge_u (local.get $p) (i32.const 18))))
    (i32.store8 (i32.const 17) (i32.const 46))
    (i32.store8 (i32.const 16) (i32.add (i32.const 48) (local.get $v)))
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 10))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func (export "_start")
    (call $estimate (i32.const 1000))
    (call $estimate (i32.const 1000000))
    (call $estimate (i32.const 10000000))))
