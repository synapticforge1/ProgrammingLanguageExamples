;; Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; All coordinates are whole numbers, so the vertices and axes are i32 pairs (x at +0, y at +4) and exact.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   64..    constant strings
  ;;   1024 polygon (5 vertices)        1100 rectangle as polygon (4 vertices)
  ;;   1200 axes of the polygon         1300 axes of the rectangle
  ;;   4096..   output buffer (flushed once at the end)
  (data (i32.const 64) "poly = ")                ;; 64, 7 bytes
  (data (i32.const 80) ",   rect")                ;; 80, 8 bytes
  (data (i32.const 96) " = ")                    ;; 96, 3 bytes
  (data (i32.const 100) "   =>   poly and rect") ;; 100, 21 bytes
  (data (i32.const 128) " overlap? ")            ;; 128, 10 bytes
  (data (i32.const 144) "True")                  ;; 144, 4 bytes
  (data (i32.const 152) "False")                 ;; 152, 5 bytes
  (data (i32.const 160) "{ ")                    ;; 160, 2 bytes
  (data (i32.const 164) " }")                    ;; 164, 2 bytes
  (data (i32.const 168) ", ")                    ;; 168, 2 bytes
  (data (i32.const 172) "{")                     ;; 172, 1 byte
  (data (i32.const 174) "}")                     ;; 174, 1 byte
  ;; the polygon { {0, 0}, {0, 2}, {1, 4}, {2, 2}, {2, 0} } as little-endian i32 values
  (data (i32.const 1024)
    "\00\00\00\00" "\00\00\00\00"
    "\00\00\00\00" "\02\00\00\00"
    "\01\00\00\00" "\04\00\00\00"
    "\02\00\00\00" "\02\00\00\00"
    "\02\00\00\00" "\00\00\00\00")

  (global $out (mut i32) (i32.const 4096))
  (global $lo (mut i32) (i32.const 0))
  (global $hi (mut i32) (i32.const 0))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; prints "{ {x, y}, {x, y}, ... }" for the n vertices at ptr
  (func $put_poly (param $ptr i32) (param $n i32) (local $i i32)
    (call $puts (i32.const 160) (i32.const 2))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $puts (i32.const 168) (i32.const 2))))
        (call $puts (i32.const 172) (i32.const 1))
        (call $put_int (i32.load (i32.add (local.get $ptr) (i32.shl (local.get $i) (i32.const 3)))))
        (call $puts (i32.const 168) (i32.const 2))
        (call $put_int (i32.load (i32.add (local.get $ptr) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4)))))
        (call $puts (i32.const 174) (i32.const 1))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $puts (i32.const 164) (i32.const 2)))

  ;; ---- the algorithm ----
  ;; the rectangle as a polygon at 1100: (x, y) (x, y+h) (x+w, y+h) (x+w, y)
  (func $rect_to_polygon (param $x i32) (param $y i32) (param $w i32) (param $h i32)
    (i32.store (i32.const 1100) (local.get $x))
    (i32.store (i32.const 1104) (local.get $y))
    (i32.store (i32.const 1108) (local.get $x))
    (i32.store (i32.const 1112) (i32.add (local.get $y) (local.get $h)))
    (i32.store (i32.const 1116) (i32.add (local.get $x) (local.get $w)))
    (i32.store (i32.const 1120) (i32.add (local.get $y) (local.get $h)))
    (i32.store (i32.const 1124) (i32.add (local.get $x) (local.get $w)))
    (i32.store (i32.const 1128) (local.get $y)))

  ;; axes[i] = (-edge.y, edge.x) where edge = vertex i - vertex i+1 (wrapping)
  (func $get_axes (param $poly i32) (param $n i32) (param $axes i32)
    (local $i i32) (local $j i32) (local $ex i32) (local $ey i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $j (i32.add (local.get $i) (i32.const 1)))
        (if (i32.eq (local.get $j) (local.get $n)) (then (local.set $j (i32.const 0))))
        (local.set $ex (i32.sub
          (i32.load (i32.add (local.get $poly) (i32.shl (local.get $i) (i32.const 3))))
          (i32.load (i32.add (local.get $poly) (i32.shl (local.get $j) (i32.const 3))))))
        (local.set $ey (i32.sub
          (i32.load (i32.add (local.get $poly) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4))))
          (i32.load (i32.add (local.get $poly) (i32.add (i32.shl (local.get $j) (i32.const 3)) (i32.const 4))))))
        (i32.store (i32.add (local.get $axes) (i32.shl (local.get $i) (i32.const 3)))
          (i32.sub (i32.const 0) (local.get $ey)))
        (i32.store (i32.add (local.get $axes) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4)))
          (local.get $ex))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; min and max of the dot products of the n vertices with the axis, into $lo and $hi
  (func $project (param $poly i32) (param $n i32) (param $ax i32) (param $ay i32)
    (local $i i32) (local $p i32)
    (global.set $lo (i32.add
      (i32.mul (local.get $ax) (i32.load (local.get $poly)))
      (i32.mul (local.get $ay) (i32.load (i32.add (local.get $poly) (i32.const 4))))))
    (global.set $hi (global.get $lo))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $p (i32.add
          (i32.mul (local.get $ax) (i32.load (i32.add (local.get $poly) (i32.shl (local.get $i) (i32.const 3)))))
          (i32.mul (local.get $ay) (i32.load (i32.add (local.get $poly) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4)))))))
        (if (i32.lt_s (local.get $p) (global.get $lo))
          (then (global.set $lo (local.get $p)))
          (else (if (i32.gt_s (local.get $p) (global.get $hi))
            (then (global.set $hi (local.get $p))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; 1 when the projections of both polygons overlap on every one of the na axes
  (func $check_axes (param $axes i32) (param $na i32) (result i32)
    (local $i i32) (local $ax i32) (local $ay i32) (local $lo1 i32) (local $hi1 i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $na)))
        (local.set $ax (i32.load (i32.add (local.get $axes) (i32.shl (local.get $i) (i32.const 3)))))
        (local.set $ay (i32.load (i32.add (local.get $axes) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4)))))
        (call $project (i32.const 1024) (i32.const 5) (local.get $ax) (local.get $ay))
        (local.set $lo1 (global.get $lo))
        (local.set $hi1 (global.get $hi))
        (call $project (i32.const 1100) (i32.const 4) (local.get $ax) (local.get $ay))
        (if (i32.or (i32.lt_s (local.get $hi1) (global.get $lo))
                    (i32.lt_s (global.get $hi) (local.get $lo1)))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; the rectangle polygon must already be at 1100
  (func $polygon_overlaps_rect (result i32)
    (call $get_axes (i32.const 1024) (i32.const 5) (i32.const 1200))
    (call $get_axes (i32.const 1100) (i32.const 4) (i32.const 1300))
    (if (i32.eqz (call $check_axes (i32.const 1200) (i32.const 5))) (then (return (i32.const 0))))
    (call $check_axes (i32.const 1300) (i32.const 4)))

  ;; one output line for rectangle number k
  (func $report (param $k i32) (param $x i32) (param $y i32) (param $w i32) (param $h i32)
    (call $rect_to_polygon (local.get $x) (local.get $y) (local.get $w) (local.get $h))
    (call $puts (i32.const 64) (i32.const 7))
    (call $put_poly (i32.const 1024) (i32.const 5))
    (call $puts (i32.const 80) (i32.const 8))
    (call $put_int (local.get $k))
    (call $puts (i32.const 96) (i32.const 3))
    (call $put_poly (i32.const 1100) (i32.const 4))
    (call $puts (i32.const 100) (i32.const 21))
    (call $put_int (local.get $k))
    (call $puts (i32.const 128) (i32.const 10))
    (if (call $polygon_overlaps_rect)
      (then (call $puts (i32.const 144) (i32.const 4)))
      (else (call $puts (i32.const 152) (i32.const 5))))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $report (i32.const 1) (i32.const 4) (i32.const 0) (i32.const 2) (i32.const 2))
    (call $report (i32.const 2) (i32.const 1) (i32.const 0) (i32.const 8) (i32.const 2))
    (call $flush)))
