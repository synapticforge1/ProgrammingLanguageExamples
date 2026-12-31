;; Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; A triangle is six f64 values in memory: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7  iovec for fd_write     8..11  bytes written     512 "True"     520 "False"
  ;;   1024  triangle 1 (48 bytes)  1088  triangle 2         1280  the edge test triangle
  ;;   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 512) "True")
  (data (i32.const 520) "False")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_bool (param $b i32)
    (if (local.get $b)
      (then (call $put_str (i32.const 512) (i32.const 4)))
      (else (call $put_str (i32.const 520) (i32.const 5)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; element i (0..5) of the triangle at address o
  (func $ld (param $o i32) (param $i i32) (result f64)
    (f64.load (i32.add (local.get $o) (i32.shl (local.get $i) (i32.const 3)))))

  (func $st (param $o i32) (param $i i32) (param $v f64)
    (f64.store (i32.add (local.get $o) (i32.shl (local.get $i) (i32.const 3))) (local.get $v)))

  ;; t0*(t3-t5) + t2*(t5-t1) + t4*(t1-t3)
  (func $det2d (param $o i32) (result f64)
    (f64.add
      (f64.add
        (f64.mul (call $ld (local.get $o) (i32.const 0))
                 (f64.sub (call $ld (local.get $o) (i32.const 3)) (call $ld (local.get $o) (i32.const 5))))
        (f64.mul (call $ld (local.get $o) (i32.const 2))
                 (f64.sub (call $ld (local.get $o) (i32.const 5)) (call $ld (local.get $o) (i32.const 1)))))
      (f64.mul (call $ld (local.get $o) (i32.const 4))
               (f64.sub (call $ld (local.get $o) (i32.const 1)) (call $ld (local.get $o) (i32.const 3))))))

  ;; Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed, else fail (0)
  (func $check_winding (param $o i32) (param $rev i32) (result i32)
    (local $x f64) (local $y f64)
    (if (f64.lt (call $det2d (local.get $o)) (f64.const 0))
      (then
        (if (i32.eqz (local.get $rev)) (then (return (i32.const 0))))
        (local.set $x (call $ld (local.get $o) (i32.const 2)))
        (local.set $y (call $ld (local.get $o) (i32.const 3)))
        (call $st (local.get $o) (i32.const 2) (call $ld (local.get $o) (i32.const 4)))
        (call $st (local.get $o) (i32.const 3) (call $ld (local.get $o) (i32.const 5)))
        (call $st (local.get $o) (i32.const 4) (local.get $x))
        (call $st (local.get $o) (i32.const 5) (local.get $y))))
    (i32.const 1))

  ;; Points on the boundary are considered as colliding when on_boundary, else they are not (eps = 0)
  (func $chk_edge (param $on i32) (result i32)
    (if (result i32) (local.get $on)
      (then (f64.lt (call $det2d (i32.const 1280)) (f64.const 0)))
      (else (f64.le (call $det2d (i32.const 1280)) (f64.const 0)))))

  ;; do all of b's points lie on the external side of some edge of a?
  (func $separated (param $a i32) (param $b i32) (param $on i32) (result i32)
    (local $i i32) (local $j i32) (local $k i32) (local $all i32)
    (block $exit
      (loop $edges
        (br_if $exit (i32.ge_u (local.get $i) (i32.const 3)))
        (local.set $j (i32.rem_u (i32.add (local.get $i) (i32.const 1)) (i32.const 3)))
        (local.set $all (i32.const 1))
        (local.set $k (i32.const 0))
        (block $kdone
          (loop $points
            (br_if $kdone (i32.ge_u (local.get $k) (i32.const 3)))
            (call $st (i32.const 1280) (i32.const 0) (call $ld (local.get $a) (i32.shl (local.get $i) (i32.const 1))))
            (call $st (i32.const 1280) (i32.const 1) (call $ld (local.get $a) (i32.add (i32.shl (local.get $i) (i32.const 1)) (i32.const 1))))
            (call $st (i32.const 1280) (i32.const 2) (call $ld (local.get $a) (i32.shl (local.get $j) (i32.const 1))))
            (call $st (i32.const 1280) (i32.const 3) (call $ld (local.get $a) (i32.add (i32.shl (local.get $j) (i32.const 1)) (i32.const 1))))
            (call $st (i32.const 1280) (i32.const 4) (call $ld (local.get $b) (i32.shl (local.get $k) (i32.const 1))))
            (call $st (i32.const 1280) (i32.const 5) (call $ld (local.get $b) (i32.add (i32.shl (local.get $k) (i32.const 1)) (i32.const 1))))
            (if (i32.eqz (call $chk_edge (local.get $on))) (then (local.set $all (i32.const 0))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $points)))
        (if (local.get $all) (then (return (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $edges)))
    (i32.const 0))

  ;; the triangles are at 1024 and 1088; 1 when they overlap
  (func $tri_tri_2d (param $rev i32) (param $on i32) (result i32)
    (if (i32.eqz (call $check_winding (i32.const 1024) (local.get $rev))) (then (return (i32.const 0))))
    (if (i32.eqz (call $check_winding (i32.const 1088) (local.get $rev))) (then (return (i32.const 0))))
    ;; For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
    (if (call $separated (i32.const 1024) (i32.const 1088) (local.get $on)) (then (return (i32.const 0))))
    (if (call $separated (i32.const 1088) (i32.const 1024) (local.get $on)) (then (return (i32.const 0))))
    (i32.const 1))

  (func $case
    (param $a0 f64) (param $a1 f64) (param $a2 f64) (param $a3 f64) (param $a4 f64) (param $a5 f64)
    (param $b0 f64) (param $b1 f64) (param $b2 f64) (param $b3 f64) (param $b4 f64) (param $b5 f64)
    (param $rev i32) (param $on i32) (param $expected i32)
    (call $st (i32.const 1024) (i32.const 0) (local.get $a0))
    (call $st (i32.const 1024) (i32.const 1) (local.get $a1))
    (call $st (i32.const 1024) (i32.const 2) (local.get $a2))
    (call $st (i32.const 1024) (i32.const 3) (local.get $a3))
    (call $st (i32.const 1024) (i32.const 4) (local.get $a4))
    (call $st (i32.const 1024) (i32.const 5) (local.get $a5))
    (call $st (i32.const 1088) (i32.const 0) (local.get $b0))
    (call $st (i32.const 1088) (i32.const 1) (local.get $b1))
    (call $st (i32.const 1088) (i32.const 2) (local.get $b2))
    (call $st (i32.const 1088) (i32.const 3) (local.get $b3))
    (call $st (i32.const 1088) (i32.const 4) (local.get $b4))
    (call $st (i32.const 1088) (i32.const 5) (local.get $b5))
    (call $put_bool (call $tri_tri_2d (local.get $rev) (local.get $on)))
    (call $putc (i32.const 32))
    (call $put_bool (local.get $expected))
    (call $putc (i32.const 10)))

  (func (export "_start")
    ;; case 1
    (call $case (f64.const 0) (f64.const 0) (f64.const 5) (f64.const 0) (f64.const 0) (f64.const 5)
               (f64.const 0) (f64.const 0) (f64.const 5) (f64.const 0) (f64.const 0) (f64.const 6)
               (i32.const 0) (i32.const 1) (i32.const 1))
    ;; case 2
    (call $case (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 5) (f64.const 5) (f64.const 0)
               (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 6) (f64.const 5) (f64.const 0)
               (i32.const 1) (i32.const 1) (i32.const 1))
    ;; case 3
    (call $case (f64.const 0) (f64.const 0) (f64.const 5) (f64.const 0) (f64.const 0) (f64.const 5)
               (f64.const -10) (f64.const 0) (f64.const -5) (f64.const 0) (f64.const -1) (f64.const 6)
               (i32.const 0) (i32.const 1) (i32.const 0))
    ;; case 4
    (call $case (f64.const 0) (f64.const 0) (f64.const 5) (f64.const 0) (f64.const 2.5) (f64.const 5)
               (f64.const 0) (f64.const 4) (f64.const 2.5) (f64.const -1) (f64.const 5) (f64.const 4)
               (i32.const 0) (i32.const 1) (i32.const 1))
    ;; case 5
    (call $case (f64.const 0) (f64.const 0) (f64.const 1) (f64.const 1) (f64.const 0) (f64.const 2)
               (f64.const 2) (f64.const 1) (f64.const 3) (f64.const 0) (f64.const 3) (f64.const 2)
               (i32.const 0) (i32.const 1) (i32.const 0))
    ;; case 6
    (call $case (f64.const 0) (f64.const 0) (f64.const 1) (f64.const 1) (f64.const 0) (f64.const 2)
               (f64.const 2) (f64.const 1) (f64.const 3) (f64.const -2) (f64.const 3) (f64.const 4)
               (i32.const 0) (i32.const 1) (i32.const 0))
    ;; case 7
    (call $case (f64.const 0) (f64.const 0) (f64.const 1) (f64.const 0) (f64.const 0) (f64.const 1)
               (f64.const 1) (f64.const 0) (f64.const 2) (f64.const 0) (f64.const 1) (f64.const 1)
               (i32.const 0) (i32.const 1) (i32.const 1))
    ;; case 8
    (call $case (f64.const 0) (f64.const 0) (f64.const 1) (f64.const 0) (f64.const 0) (f64.const 1)
               (f64.const 1) (f64.const 0) (f64.const 2) (f64.const 0) (f64.const 1) (f64.const 1)
               (i32.const 0) (i32.const 0) (i32.const 0))
    (call $flush))
)
