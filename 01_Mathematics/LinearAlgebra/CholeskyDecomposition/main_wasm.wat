;; Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The test matrices are stored as 32-bit integers in data segments and converted to f64; "%9.5f" is written by hand
;; (scale by 100000, round, whole part, 5 fraction digits, padded to 9). f64.sqrt is a WebAssembly instruction.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result
  ;;   64.. constant strings     128 test 1 (9 i32)   192 test 2 (16 i32)
  ;;   512 A1   640 L1   768 A2   1024 L2 (f64 matrices, row-major)   4096.. output buffer (flushed once at the end)
  (data (i32.const 64) "Test ")             ;; 64, 5 bytes
  (data (i32.const 69) ": \0a")             ;; 69, 3 bytes
  (data (i32.const 72) "Lower Cholesky ")   ;; 72, 15 bytes
  (data (i32.const 88) ", ")                ;; 88, 2 bytes
  (data (i32.const 128) "\19\00\00\00\0f\00\00\00\fb\ff\ff\ff\0f\00\00\00\12\00\00\00\00\00\00\00\fb\ff\ff\ff\00\00\00\00\0b\00\00\00")
  (data (i32.const 192) "\12\00\00\00\16\00\00\00\36\00\00\00\2a\00\00\00\16\00\00\00\46\00\00\00\56\00\00\00\3e\00\00\00\36\00\00\00\56\00\00\00\ae\00\00\00\86\00\00\00\2a\00\00\00\3e\00\00\00\86\00\00\00\6a\00\00\00")
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $len i32)
    (local $i i32)
    (loop $next
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $len)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; the decimal digits of a non-negative value, zero-padded on the left to at least $min digits
  (func $put_digits (param $v i64) (param $min i32)
    (local $div i64) (local $cnt i32) (local $t i64)
    (local.set $div (i64.const 1))
    (local.set $cnt (i32.const 1))
    (local.set $t (local.get $v))
    (loop $count
      (if (i64.ge_u (local.get $t) (i64.const 10))
        (then
          (local.set $t (i64.div_u (local.get $t) (i64.const 10)))
          (local.set $div (i64.mul (local.get $div) (i64.const 10)))
          (local.set $cnt (i32.add (local.get $cnt) (i32.const 1)))
          (br $count))))
    (loop $pad
      (if (i32.lt_s (local.get $cnt) (local.get $min))
        (then
          (call $putc (i32.const 48))
          (local.set $min (i32.sub (local.get $min) (i32.const 1)))
          (br $pad))))
    (loop $digits
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $v) (local.get $div)) (i64.const 10)))))
      (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
      (br_if $digits (i64.gt_u (local.get $div) (i64.const 0)))))

  ;; "%9.5f"
  (func $put_f5 (param $x f64)
    (local $n i64) (local $ip i64) (local $t i64) (local $width i32) (local $neg i32)
    (local.set $neg (f64.lt (local.get $x) (f64.const 0)))
    (local.set $n (i64.trunc_f64_u (f64.floor (f64.add (f64.mul (f64.abs (local.get $x)) (f64.const 100000)) (f64.const 0.5)))))
    (local.set $ip (i64.div_u (local.get $n) (i64.const 100000)))
    ;; width of the text: sign, whole digits, point, 5 digits
    (local.set $width (i32.add (local.get $neg) (i32.const 7)))
    (local.set $t (local.get $ip))
    (loop $w
      (if (i64.ge_u (local.get $t) (i64.const 10))
        (then
          (local.set $t (i64.div_u (local.get $t) (i64.const 10)))
          (local.set $width (i32.add (local.get $width) (i32.const 1)))
          (br $w))))
    (loop $pad
      (if (i32.lt_s (local.get $width) (i32.const 9))
        (then
          (call $putc (i32.const 32))
          (local.set $width (i32.add (local.get $width) (i32.const 1)))
          (br $pad))))
    (if (local.get $neg) (then (call $putc (i32.const 45))))
    (call $put_digits (local.get $ip) (i32.const 1))
    (call $putc (i32.const 46))
    (call $put_digits (i64.rem_u (local.get $n) (i64.const 100000)) (i32.const 5)))

  ;; address of element (r, c) of an n-wide f64 matrix
  (func $at (param $m i32) (param $n i32) (param $r i32) (param $c i32) (result i32)
    (i32.add (local.get $m) (i32.shl (i32.add (i32.mul (local.get $r) (local.get $n)) (local.get $c)) (i32.const 3))))

  (func $put_matrix (param $m i32) (param $n i32)
    (local $r i32) (local $c i32)
    (loop $rows
      (local.set $c (i32.const 0))
      (loop $cols
        (if (i32.gt_s (local.get $c) (i32.const 0)) (then (call $puts (i32.const 88) (i32.const 2))))
        (call $put_f5 (f64.load (call $at (local.get $m) (local.get $n) (local.get $r) (local.get $c))))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $cols (i32.lt_s (local.get $c) (local.get $n))))
      (call $putc (i32.const 10))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $rows (i32.lt_s (local.get $r) (local.get $n)))))

  ;; i32 source (n*n values) to f64 matrix
  (func $load (param $src i32) (param $count i32) (param $dst i32)
    (local $i i32)
    (loop $l
      (f64.store (i32.add (local.get $dst) (i32.shl (local.get $i) (i32.const 3)))
        (f64.convert_i32_s (i32.load (i32.add (local.get $src) (i32.shl (local.get $i) (i32.const 2))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_s (local.get $i) (local.get $count)))))

  ;; lower Cholesky factor of the n x n matrix at $a into $l (zero-filled memory)
  (func $cholesky (param $a i32) (param $n i32) (param $l i32)
    (local $r i32) (local $c i32) (local $i i32) (local $s f64)
    (loop $rl
      (local.set $c (i32.const 0))
      (loop $cl
        (local.set $s (f64.const 0))
        (local.set $i (i32.const 0))
        (block $sd
          (loop $sl
            (br_if $sd (i32.ge_s (local.get $i) (local.get $c)))
            (local.set $s (f64.add (local.get $s)
              (f64.mul
                (f64.load (call $at (local.get $l) (local.get $n) (local.get $r) (local.get $i)))
                (f64.load (call $at (local.get $l) (local.get $n) (local.get $c) (local.get $i))))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $sl)))
        (if (i32.eq (local.get $c) (local.get $r))
          (then
            (f64.store (call $at (local.get $l) (local.get $n) (local.get $c) (local.get $c))
              (f64.sqrt (f64.sub (f64.load (call $at (local.get $a) (local.get $n) (local.get $c) (local.get $c))) (local.get $s)))))
          (else
            (f64.store (call $at (local.get $l) (local.get $n) (local.get $r) (local.get $c))
              (f64.div
                (f64.sub (f64.load (call $at (local.get $a) (local.get $n) (local.get $r) (local.get $c))) (local.get $s))
                (f64.load (call $at (local.get $l) (local.get $n) (local.get $c) (local.get $c)))))))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $cl (i32.le_s (local.get $c) (local.get $r))))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $rl (i32.lt_s (local.get $r) (local.get $n)))))

  ;; prints one test: heading, the matrix, its factor
  (func $demo (param $t i32) (param $a i32) (param $l i32) (param $n i32)
    (call $cholesky (local.get $a) (local.get $n) (local.get $l))
    (call $puts (i32.const 64) (i32.const 5))
    (call $putc (i32.add (i32.const 48) (local.get $t)))
    (call $puts (i32.const 69) (i32.const 3))
    (call $put_matrix (local.get $a) (local.get $n))
    (call $putc (i32.const 10))
    (call $puts (i32.const 72) (i32.const 15))
    (call $putc (i32.add (i32.const 48) (local.get $t)))
    (call $puts (i32.const 69) (i32.const 3))
    (call $put_matrix (local.get $l) (local.get $n)))

  (func (export "_start")
    (call $load (i32.const 128) (i32.const 9) (i32.const 512))
    (call $load (i32.const 192) (i32.const 16) (i32.const 768))
    (call $demo (i32.const 1) (i32.const 512) (i32.const 640) (i32.const 3))
    (call $putc (i32.const 10))
    (call $demo (i32.const 2) (i32.const 768) (i32.const 1024) (i32.const 4))
    (call $flush)))
