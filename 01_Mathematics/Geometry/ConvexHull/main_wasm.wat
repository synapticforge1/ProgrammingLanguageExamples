;; Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Monotone chain on point indices: the points sit in linear memory as two i32 arrays (xs, ys); an index array is
;; sorted by x only (stable insertion sort, as main_py.py's list.sort), and the hull is a second index array.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7  iovec for fd_write      8..11  bytes written      64.. constant strings      4096..  output buffer
  ;;   256.. xs (20 x i32)   336.. ys (20 x i32)   416.. ord (20 x i32)   512.. hull (64 x i32)
  (data (i32.const 64) "Convex Hull: [")   ;; 64, 14 bytes
  (data (i32.const 80) ", ")               ;; 80, 2 bytes
  (data (i32.const 84) "]\n")               ;; 84, 2 bytes
  (data (i32.const 256) "\10\00\00\00\0c\00\00\00\00\00\00\00\fc\ff\ff\ff\10\00\00\00\10\00\00\00\10\00\00\00\11\00\00\00\05\00\00\00\13\00\00\00\03\00\00\00\0c\00\00\00\03\00\00\00\11\00\00\00\fd\ff\ff\ff\fd\ff\ff\ff\00\00\00\00\f7\ff\ff\ff\fc\ff\ff\ff\0c\00\00\00")
  (data (i32.const 336) "\03\00\00\00\11\00\00\00\06\00\00\00\fa\ff\ff\ff\06\00\00\00\f9\ff\ff\ff\fd\ff\ff\ff\fc\ff\ff\ff\13\00\00\00\f8\ff\ff\ff\10\00\00\00\0d\00\00\00\fc\ff\ff\ff\05\00\00\00\0f\00\00\00\f7\ff\ff\ff\0b\00\00\00\fd\ff\ff\ff\fe\ff\ff\ff\0a\00\00\00")
  (global $out (mut i32) (i32.const 4096))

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

  ;; decimal digits of a non-negative integer
  (func $put_u (param $v i32)
    (if (i32.ge_u (local.get $v) (i32.const 10))
      (then (call $put_u (i32.div_u (local.get $v) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  (func $put_i (param $v i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then (call $putc (i32.const 45)) (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (call $put_u (local.get $v)))

  (func $x (param $i i32) (result i32) (i32.load (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 2)))))
  (func $y (param $i i32) (result i32) (i32.load (i32.add (i32.const 336) (i32.shl (local.get $i) (i32.const 2)))))
  (func $ord (param $i i32) (result i32) (i32.load (i32.add (i32.const 416) (i32.shl (local.get $i) (i32.const 2)))))
  (func $set_ord (param $i i32) (param $v i32) (i32.store (i32.add (i32.const 416) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))
  (func $hull (param $i i32) (result i32) (i32.load (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2)))))
  (func $set_hull (param $i i32) (param $v i32) (i32.store (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; true if the three points (indices) make a counter-clockwise turn
  (func $ccw (param $a i32) (param $b i32) (param $c i32) (result i32)
    (i32.gt_s
      (i32.mul (i32.sub (call $x (local.get $b)) (call $x (local.get $a)))
               (i32.sub (call $y (local.get $c)) (call $y (local.get $a))))
      (i32.mul (i32.sub (call $y (local.get $b)) (call $y (local.get $a)))
               (i32.sub (call $x (local.get $c)) (call $x (local.get $a))))))

  (func $main (export "_start")
    (local $n i32) (local $i i32) (local $j i32) (local $key i32) (local $size i32) (local $t i32) (local $pt i32)
    (local.set $n (i32.const 20))

    ;; ord = 0..n-1, then stable insertion sort by x
    (loop $init
      (call $set_ord (local.get $i) (local.get $i))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $init (i32.lt_s (local.get $i) (local.get $n))))
    (local.set $i (i32.const 1))
    (block $sorted
      (loop $outer
        (br_if $sorted (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $key (call $ord (local.get $i)))
        (local.set $j (i32.sub (local.get $i) (i32.const 1)))
        (block $placed
          (loop $shift
            (br_if $placed (i32.lt_s (local.get $j) (i32.const 0)))
            (br_if $placed (i32.le_s (call $x (call $ord (local.get $j))) (call $x (local.get $key))))
            (call $set_ord (i32.add (local.get $j) (i32.const 1)) (call $ord (local.get $j)))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $shift)))
        (call $set_ord (i32.add (local.get $j) (i32.const 1)) (local.get $key))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer)))

    ;; lower hull
    (local.set $i (i32.const 0))
    (loop $lower
      (local.set $pt (call $ord (local.get $i)))
      (block $popped
        (loop $pop
          (br_if $popped (i32.lt_s (local.get $size) (i32.const 2)))
          (br_if $popped (call $ccw (call $hull (i32.sub (local.get $size) (i32.const 2)))
                                    (call $hull (i32.sub (local.get $size) (i32.const 1)))
                                    (local.get $pt)))
          (local.set $size (i32.sub (local.get $size) (i32.const 1)))
          (br $pop)))
      (call $set_hull (local.get $size) (local.get $pt))
      (local.set $size (i32.add (local.get $size) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $lower (i32.lt_s (local.get $i) (local.get $n))))

    ;; upper hull
    (local.set $t (i32.add (local.get $size) (i32.const 1)))
    (local.set $i (i32.sub (local.get $n) (i32.const 2)))
    (loop $upper
      (local.set $pt (call $ord (local.get $i)))
      (block $popped2
        (loop $pop2
          (br_if $popped2 (i32.lt_s (local.get $size) (local.get $t)))
          (br_if $popped2 (call $ccw (call $hull (i32.sub (local.get $size) (i32.const 2)))
                                     (call $hull (i32.sub (local.get $size) (i32.const 1)))
                                     (local.get $pt)))
          (local.set $size (i32.sub (local.get $size) (i32.const 1)))
          (br $pop2)))
      (call $set_hull (local.get $size) (local.get $pt))
      (local.set $size (i32.add (local.get $size) (i32.const 1)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $upper (i32.ge_s (local.get $i) (i32.const 0))))
    (local.set $size (i32.sub (local.get $size) (i32.const 1)))

    ;; print
    (call $puts (i32.const 64) (i32.const 14))
    (local.set $i (i32.const 0))
    (loop $print
      (if (i32.gt_s (local.get $i) (i32.const 0)) (then (call $puts (i32.const 80) (i32.const 2))))
      (call $putc (i32.const 40))
      (call $put_i (call $x (call $hull (local.get $i))))
      (call $puts (i32.const 80) (i32.const 2))
      (call $put_i (call $y (call $hull (local.get $i))))
      (call $putc (i32.const 41))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $print (i32.lt_s (local.get $i) (local.get $size))))
    (call $puts (i32.const 84) (i32.const 2))
    (call $flush))
)
