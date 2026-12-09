;; Original benchmark from this collection (not a Rosetta Code task): Calc_N
;; Transliterated from main_rs.rs.
;; WASI preview 1 has no threads, so this version computes sequentially (the other languages use all cores).
;; Output goes through fd_write (the answer to stdout, the timing to stderr); clock_time_get measures the time.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..71   scratch for int->text   72..79 clock_time_get result
  ;;   4096..   output buffer (flushed after each line)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "n = ")
  (data (i32.const 1032) ", ans = ")
  (data (i32.const 1040) ", cost = ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $src i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; prints a non-negative i64
  (func $put_int (param $v i64) (local $p i32)
    (local.set $p (i32.const 72))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 72)))))

  ;; prints microseconds as seconds with 6 decimals
  (func $put_seconds (param $us i64) (local $d i64) (local $frac i64)
    (call $put_int (i64.div_u (local.get $us) (i64.const 1000000)))
    (call $putc (i32.const 46)) ;; '.'
    (local.set $frac (i64.rem_u (local.get $us) (i64.const 1000000)))
    (local.set $d (i64.const 100000))
    (loop $pad
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $frac) (local.get $d)))))
      (local.set $frac (i64.rem_u (local.get $frac) (local.get $d)))
      (local.set $d (i64.div_u (local.get $d) (i64.const 10)))
      (br_if $pad (i64.ne (local.get $d) (i64.const 0)))))

  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $now_ns (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 72)))
    (i64.load (i32.const 72)))

  ;; ---- the algorithm: the sum for one a1 ----
  (func $partial (param $n i64) (param $a1 i64) (result i64)
    (local $acc i64)
    (local $r1 i64) (local $r2 i64) (local $r3 i64) (local $r4 i64) (local $r5 i64) (local $r6 i64)
    (local $x2 i64) (local $x3 i64) (local $x4 i64) (local $x5 i64) (local $x6 i64)
    (local $a2 i64) (local $a3 i64) (local $a4 i64) (local $a5 i64) (local $a6 i64) (local $a7 i64)
    (local.set $r1 (i64.sub (local.get $n) (local.get $a1)))
    (local.set $a2 (local.get $a1))
    (block $e2 (loop $l2
      (br_if $e2 (i64.gt_s (local.get $a2) (i64.div_s (local.get $r1) (i64.const 7))))
      (local.set $r2 (i64.sub (local.get $r1) (local.get $a2)))
      (local.set $x2 (i64.xor (local.get $a1) (local.get $a2)))
      (local.set $a3 (local.get $a2))
      (block $e3 (loop $l3
        (br_if $e3 (i64.gt_s (local.get $a3) (i64.div_s (local.get $r2) (i64.const 6))))
        (local.set $r3 (i64.sub (local.get $r2) (local.get $a3)))
        (local.set $x3 (i64.xor (local.get $x2) (local.get $a3)))
        (local.set $a4 (local.get $a3))
        (block $e4 (loop $l4
          (br_if $e4 (i64.gt_s (local.get $a4) (i64.div_s (local.get $r3) (i64.const 5))))
          (local.set $r4 (i64.sub (local.get $r3) (local.get $a4)))
          (local.set $x4 (i64.xor (local.get $x3) (local.get $a4)))
          (local.set $a5 (local.get $a4))
          (block $e5 (loop $l5
            (br_if $e5 (i64.gt_s (local.get $a5) (i64.div_s (local.get $r4) (i64.const 4))))
            (local.set $r5 (i64.sub (local.get $r4) (local.get $a5)))
            (local.set $x5 (i64.xor (local.get $x4) (local.get $a5)))
            (local.set $a6 (local.get $a5))
            (block $e6 (loop $l6
              (br_if $e6 (i64.gt_s (local.get $a6) (i64.div_s (local.get $r5) (i64.const 3))))
              (local.set $r6 (i64.sub (local.get $r5) (local.get $a6)))
              (local.set $x6 (i64.xor (local.get $x5) (local.get $a6)))
              (local.set $a7 (local.get $a6))
              (block $e7 (loop $l7
                (br_if $e7 (i64.gt_s (local.get $a7) (i64.shr_s (local.get $r6) (i64.const 1))))
                ;; a8 = r6 - a7
                (local.set $acc (i64.add (local.get $acc)
                  (i64.xor (i64.xor (local.get $x6) (local.get $a7))
                           (i64.sub (local.get $r6) (local.get $a7)))))
                (local.set $a7 (i64.add (local.get $a7) (i64.const 1)))
                (br $l7)))
              (local.set $a6 (i64.add (local.get $a6) (i64.const 1)))
              (br $l6)))
            (local.set $a5 (i64.add (local.get $a5) (i64.const 1)))
            (br $l5)))
          (local.set $a4 (i64.add (local.get $a4) (i64.const 1)))
          (br $l4)))
        (local.set $a3 (i64.add (local.get $a3) (i64.const 1)))
        (br $l3)))
      (local.set $a2 (i64.add (local.get $a2) (i64.const 1)))
      (br $l2)))
    (local.get $acc))

  (func $calc_n (param $n i64) (local $t1 i64) (local $a1 i64) (local $total i64)
    (local.set $t1 (call $now_ns))
    (local.set $a1 (i64.const 1))
    (block $done
      (loop $next
        (br_if $done (i64.gt_s (local.get $a1) (i64.div_s (local.get $n) (i64.const 8))))
        (local.set $total (i64.add (local.get $total) (call $partial (local.get $n) (local.get $a1))))
        (local.set $a1 (i64.add (local.get $a1) (i64.const 1)))
        (br $next)))
    (call $put_str (i32.const 1024) (i32.const 4))
    (call $put_int (local.get $n))
    (call $put_str (i32.const 1032) (i32.const 8))
    (call $put_int (local.get $total))
    (call $putc (i32.const 10))
    (call $flush (i32.const 1))
    ;; the time goes to stderr
    (call $put_str (i32.const 1024) (i32.const 4))
    (call $put_int (local.get $n))
    (call $put_str (i32.const 1040) (i32.const 9))
    (call $put_seconds (i64.div_u (i64.sub (call $now_ns) (local.get $t1)) (i64.const 1000)))
    (call $putc (i32.const 115)) ;; 's'
    (call $putc (i32.const 10))
    (call $flush (i32.const 2)))

  (func (export "_start")
    (call $calc_n (i64.const 100))
    (call $calc_n (i64.const 160))
    (call $calc_n (i64.const 300))
    (call $calc_n (i64.const 400))
    (call $calc_n (i64.const 500))
    (call $calc_n (i64.const 600))))
