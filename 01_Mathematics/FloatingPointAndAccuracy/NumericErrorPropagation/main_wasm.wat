;; Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; An uncertain number I is 16 bytes in linear memory (value f64, delta f64); each operation takes the addresses of its
;; operands and of the result. Plain-number operands are the *_c functions. WASM has no pow, so $i_pow handles the
;; exponents the task uses (0.5 by f64.sqrt, and small non-negative integers by repeated multiplication) and traps otherwise.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   256..415 the I values (x1 y1 x2 y2 dx dy t1 t2 sum d, 16 bytes each)
  ;;   1024..   text constants (below)  4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "Distance between points\n")  ;; 24 bytes
  (data (i32.const 1056) "  p1: (")                    ;; 7 bytes
  (data (i32.const 1088) "  and p2: (")                ;; 11 bytes
  (data (i32.const 1120) "  = ")                       ;; 4 bytes
  (data (i32.const 1152) "I(value=")                   ;; 8 bytes
  (data (i32.const 1184) ", delta=")                   ;; 8 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_u64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; x (> 0) rounded to 14 significant digits (D74), an exact tie going to the even digit, in the shortest form with
  ;; at least one decimal (Python's repr): scale by powers of ten (exact) until the value has 14 digits before the
  ;; point, round half even, print the integer q as digits with the point after the first (14 - scale) of them.
  (func $put_g14 (param $x f64)
    (local $s f64) (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $k i32) (local $dec i32)
    (local $div i64) (local $ip i64) (local $frac i64) (local $len i32) (local $start i32) (local $i i32)
    (local.set $s (f64.const 1))
    (loop $up
      (if (f64.lt (f64.mul (local.get $x) (local.get $s)) (f64.const 1e13))
        (then (local.set $s (f64.mul (local.get $s) (f64.const 10))) (local.set $k (i32.add (local.get $k) (i32.const 1))) (br $up))))
    (loop $down
      (if (f64.ge (f64.mul (local.get $x) (local.get $s)) (f64.const 1e14))
        (then (local.set $s (f64.div (local.get $s) (f64.const 10))) (local.set $k (i32.sub (local.get $k) (i32.const 1))) (br $down))))
    ;; k = number of decimals the 14 digits carry (scale 10^k); 0 <= k <= 13 for the values 1 <= x < 1e14
    (local.set $v (f64.mul (local.get $x) (local.get $s)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; div = 10^k
    (local.set $div (i64.const 1))
    (local.set $dec (local.get $k))
    (loop $pw
      (if (i32.gt_s (local.get $dec) (i32.const 0))
        (then (local.set $div (i64.mul (local.get $div) (i64.const 10))) (local.set $dec (i32.sub (local.get $dec) (i32.const 1))) (br $pw))))
    (local.set $ip (i64.div_u (local.get $q) (local.get $div)))
    (local.set $frac (i64.rem_u (local.get $q) (local.get $div)))
    (call $put_u64 (local.get $ip))
    (call $putc (i32.const 46)) ;; '.'
    (if (i32.eqz (local.get $k))
      (then (call $putc (i32.const 48)))  ;; whole number: ".0"
      (else
        ;; the k fraction digits (with leading zeros), then trailing zeros dropped, keeping at least one digit
        (local.set $start (global.get $out))
        (global.set $out (i32.add (global.get $out) (local.get $k)))
        (local.set $i (i32.sub (local.get $k) (i32.const 1)))
        (loop $digits
          (i32.store8 (i32.add (local.get $start) (local.get $i))
            (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $frac) (i64.const 10)))))
          (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
          (local.set $i (i32.sub (local.get $i) (i32.const 1)))
          (br_if $digits (i32.ge_s (local.get $i) (i32.const 0))))
        (local.set $len (local.get $k))
        (loop $trim
          (if (i32.and (i32.gt_s (local.get $len) (i32.const 1))
                       (i32.eq (i32.load8_u (i32.add (local.get $start) (i32.sub (local.get $len) (i32.const 1)))) (i32.const 48)))
            (then (local.set $len (i32.sub (local.get $len) (i32.const 1))) (br $trim))))
        (global.set $out (i32.add (local.get $start) (local.get $len))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; each value rounded to 14 significant digits (D74): the last digits of the full values depend on the math library
  (func $put_i (param $a i32)
    (call $put_str (i32.const 1152) (i32.const 8))
    (call $put_g14 (f64.load (local.get $a)))
    (call $put_str (i32.const 1184) (i32.const 8))
    (call $put_g14 (f64.load offset=8 (local.get $a)))
    (call $putc (i32.const 41))) ;; ')'

  ;; ---- the uncertain number type ----
  (func $i_make (param $r i32) (param $value f64) (param $delta f64)
    (f64.store (local.get $r) (local.get $value))
    (f64.store offset=8 (local.get $r) (f64.abs (local.get $delta))))

  (func $i_reciprocal (param $a i32) (param $r i32) (local $v f64)
    (local.set $v (f64.load (local.get $a)))
    (call $i_make (local.get $r) (f64.div (f64.const 1) (local.get $v))
      (f64.div (f64.load offset=8 (local.get $a)) (f64.mul (local.get $v) (local.get $v)))))

  (func $i_neg (param $a i32) (param $r i32)
    (call $i_make (local.get $r) (f64.neg (f64.load (local.get $a))) (f64.load offset=8 (local.get $a))))

  (func $i_add (param $a i32) (param $b i32) (param $r i32) (local $da f64) (local $db f64)
    (local.set $da (f64.load offset=8 (local.get $a)))
    (local.set $db (f64.load offset=8 (local.get $b)))
    (call $i_make (local.get $r) (f64.add (f64.load (local.get $a)) (f64.load (local.get $b)))
      (f64.sqrt (f64.add (f64.mul (local.get $da) (local.get $da)) (f64.mul (local.get $db) (local.get $db))))))

  (func $i_add_c (param $a i32) (param $c f64) (param $r i32)
    (call $i_make (local.get $r) (f64.add (f64.load (local.get $a)) (local.get $c)) (f64.load offset=8 (local.get $a))))

  ;; a - b = a + (-b); the negated b goes to scratch slot 416
  (func $i_sub (param $a i32) (param $b i32) (param $r i32)
    (call $i_neg (local.get $b) (i32.const 416))
    (call $i_add (local.get $a) (i32.const 416) (local.get $r)))

  (func $i_sub_c (param $a i32) (param $c f64) (param $r i32)
    (call $i_add_c (local.get $a) (f64.neg (local.get $c)) (local.get $r)))

  (func $i_mul (param $a i32) (param $b i32) (param $r i32) (local $f f64) (local $p f64) (local $q f64)
    (local.set $f (f64.mul (f64.load (local.get $a)) (f64.load (local.get $b))))
    (local.set $p (f64.div (f64.load offset=8 (local.get $a)) (f64.load (local.get $a))))
    (local.set $q (f64.div (f64.load offset=8 (local.get $b)) (f64.load (local.get $b))))
    (call $i_make (local.get $r) (local.get $f)
      (f64.mul (local.get $f)
        (f64.sqrt (f64.add (f64.mul (local.get $p) (local.get $p)) (f64.mul (local.get $q) (local.get $q)))))))

  (func $i_mul_c (param $a i32) (param $c f64) (param $r i32)
    (call $i_make (local.get $r) (f64.mul (f64.load (local.get $a)) (local.get $c))
      (f64.mul (f64.load offset=8 (local.get $a)) (local.get $c))))

  ;; a / b = a * (1 / b); the reciprocal goes to scratch slot 432
  (func $i_div (param $a i32) (param $b i32) (param $r i32)
    (call $i_reciprocal (local.get $b) (i32.const 432))
    (call $i_mul (local.get $a) (i32.const 432) (local.get $r)))

  (func $i_div_c (param $a i32) (param $c f64) (param $r i32)
    (call $i_make (local.get $r) (f64.div (f64.load (local.get $a)) (local.get $c))
      (f64.div (f64.load offset=8 (local.get $a)) (local.get $c))))

  ;; x ** c for c = 0.5 or a small non-negative integer
  (func $pow (param $x f64) (param $c f64) (result f64) (local $r f64) (local $n i32)
    (if (f64.eq (local.get $c) (f64.const 0.5))
      (then (return (f64.sqrt (local.get $x)))))
    (if (i32.eqz (f64.eq (local.get $c) (f64.trunc (local.get $c))))
      (then unreachable))
    (local.set $r (f64.const 1))
    (local.set $n (i32.trunc_f64_s (local.get $c)))
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (local.set $r (f64.mul (local.get $r) (local.get $x)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $r))

  (func $i_pow (param $a i32) (param $c f64) (param $r i32) (local $f f64)
    (local.set $f (call $pow (f64.load (local.get $a)) (local.get $c)))
    (call $i_make (local.get $r) (local.get $f)
      (f64.mul (f64.mul (local.get $f) (local.get $c))
        (f64.div (f64.load offset=8 (local.get $a)) (f64.load (local.get $a))))))

  ;; distance between p1 = (x1 y1) and p2 = (x2 y2): ((x1 - x2)**2 + (y1 - y2)**2)**0.5
  (func $distance (param $x1 i32) (param $y1 i32) (param $x2 i32) (param $y2 i32) (param $r i32)
    (call $i_sub (local.get $x1) (local.get $x2) (i32.const 320))   ;; dx
    (call $i_sub (local.get $y1) (local.get $y2) (i32.const 336))   ;; dy
    (call $i_pow (i32.const 320) (f64.const 2) (i32.const 352))
    (call $i_pow (i32.const 336) (f64.const 2) (i32.const 368))
    (call $i_add (i32.const 352) (i32.const 368) (i32.const 384))
    (call $i_pow (i32.const 384) (f64.const 0.5) (local.get $r)))

  (func $main (export "_start")
    (call $i_make (i32.const 256) (f64.const 100) (f64.const 1.1))  ;; x1
    (call $i_make (i32.const 272) (f64.const 50) (f64.const 1.2))   ;; y1
    (call $i_make (i32.const 288) (f64.const 200) (f64.const 2.2))  ;; x2
    (call $i_make (i32.const 304) (f64.const 100) (f64.const 2.3))  ;; y2
    (call $distance (i32.const 256) (i32.const 272) (i32.const 288) (i32.const 304) (i32.const 400))

    (call $put_str (i32.const 1024) (i32.const 24))
    (call $put_str (i32.const 1056) (i32.const 7))
    (call $put_i (i32.const 256))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_i (i32.const 272))
    (call $putc (i32.const 41)) (call $putc (i32.const 10))
    (call $put_str (i32.const 1088) (i32.const 11))
    (call $put_i (i32.const 288))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_i (i32.const 304))
    (call $putc (i32.const 41)) (call $putc (i32.const 10))
    (call $put_str (i32.const 1120) (i32.const 4))
    (call $put_i (i32.const 400))
    (call $putc (i32.const 10))
    (call $flush))
)
