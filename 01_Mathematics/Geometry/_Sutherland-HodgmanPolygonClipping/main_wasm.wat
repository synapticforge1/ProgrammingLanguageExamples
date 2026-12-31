;; Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Prints the clipped polygon and writes plot.svg through path_open on the
;; preopened directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
;; Vertices print rounded to 14 significant digits (D74, an exact tie to the even digit, ".0" on a whole number); the printer
;; handles 1e-1 <= x < 1e9, which covers every coordinate here.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result   12..15  opened fd
  ;;   16..63   scratch for int->text
  ;;   128..    NUL-terminated text pieces
  ;;   1024..   subject polygon (9 points of two f64)    1280..  clip polygon (4 points)
  ;;   2048..   ring buffer X (32 points)                2560..  ring buffer Y
  ;;   4096..   output buffer (flushed or saved in one fd_write)

  (data (i32.const 128)
    "<svg xmlns=\22http://www.w3.org/2000/svg\22 width=\22400\22 height=\22400\22 viewBox=\220 0 400 400\22>\0a"
    "<rect width=\22400\22 height=\22400\22 fill=\22white\22/>\0a"
    "<path d=\22\00")
  (data (i32.const 320) "\22 fill=\22none\22 stroke=\22blue\22 stroke-width=\222\22/>\0a<path d=\22\00")
  (data (i32.const 448) "\22 fill=\22none\22 stroke=\22red\22 stroke-width=\222\22/>\0a<path d=\22\00")
  (data (i32.const 576) "\22 fill=\22green\22 fill-opacity=\220.4\22 stroke=\22green\22 stroke-width=\221\22/>\0a</svg>\0a\00")
  (data (i32.const 704) "plot.svg")
  (data (i32.const 768) "Clipped polygon:\0a\00")
  (data (i32.const 832) "Wrote plot.svg\0a\00")

  (global $out (mut i32) (i32.const 4096))
  (global $cur (mut i32) (i32.const 2048))
  (global $curn (mut i32) (i32.const 0))
  (global $rb (mut i32) (i32.const 0))
  (global $rn (mut i32) (i32.const 0))
  (global $ix (mut f64) (f64.const 0))
  (global $iy (mut f64) (f64.const 0))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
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

  ;; x in hundredths as "int.dd" (x > 0): 116.67
  (func $put_hund (param $x f64) (local $n i32) (local $r i32)
    (local.set $n (i32.trunc_f64_s (f64.floor (f64.add (f64.mul (local.get $x) (f64.const 100)) (f64.const 0.5)))))
    (call $put_int (i32.div_u (local.get $n) (i32.const 100)))
    (call $putc (i32.const 46))
    (local.set $r (i32.rem_u (local.get $n) (i32.const 100)))
    (if (i32.lt_u (local.get $r) (i32.const 10)) (then (call $putc (i32.const 48))))
    (call $put_int (local.get $r)))

  ;; x (> 0) rounded to 14 significant digits, an exact tie going to the even digit, then in its shortest form
  (func $put_g14 (param $x f64)
    (local $s f64) (local $k i32) (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $p i64)
    (local $frac i64) (local $len i32) (local $i i32) (local $start i32)
    (local.set $s (f64.const 1))
    (block $b1 (loop $l1
      (br_if $b1 (f64.ge (f64.mul (local.get $x) (local.get $s)) (f64.const 1e13)))
      (local.set $s (f64.mul (local.get $s) (f64.const 10)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br $l1)))
    (block $b2 (loop $l2
      (br_if $b2 (f64.lt (f64.mul (local.get $x) (local.get $s)) (f64.const 1e14)))
      (local.set $s (f64.div (local.get $s) (f64.const 10)))
      (local.set $k (i32.sub (local.get $k) (i32.const 1)))
      (br $l2)))
    (local.set $v (f64.mul (local.get $x) (local.get $s)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; p = 10^k
    (local.set $p (i64.const 1))
    (local.set $i (i32.const 0))
    (block $b3 (loop $l3
      (br_if $b3 (i32.ge_s (local.get $i) (local.get $k)))
      (local.set $p (i64.mul (local.get $p) (i64.const 10)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l3)))
    (call $put_int (i32.wrap_i64 (i64.div_u (local.get $q) (local.get $p))))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $q) (local.get $p)))
    ;; drop trailing zeros, keep at least one digit
    (local.set $len (local.get $k))
    (loop $trim
      (if (i32.and (i32.gt_s (local.get $len) (i32.const 1))
                   (i64.eqz (i64.rem_u (local.get $frac) (i64.const 10))))
        (then
          (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $trim))))
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (local.get $len)))
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    (loop $digits
      (i32.store8 (i32.add (local.get $start) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $frac) (i64.const 10)))))
      (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $digits (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; ---- the polygon data ----
  (func $setpt (param $base i32) (param $i i32) (param $x f64) (param $y f64)
    (f64.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 4))) (local.get $x))
    (f64.store offset=8 (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 4))) (local.get $y)))

  (func $px (param $base i32) (param $i i32) (result f64)
    (f64.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 4)))))

  (func $py (param $base i32) (param $i i32) (result f64)
    (f64.load offset=8 (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 4)))))

  (func $init
    (call $setpt (i32.const 1024) (i32.const 0) (f64.const 50) (f64.const 150))
    (call $setpt (i32.const 1024) (i32.const 1) (f64.const 200) (f64.const 50))
    (call $setpt (i32.const 1024) (i32.const 2) (f64.const 350) (f64.const 150))
    (call $setpt (i32.const 1024) (i32.const 3) (f64.const 350) (f64.const 300))
    (call $setpt (i32.const 1024) (i32.const 4) (f64.const 250) (f64.const 300))
    (call $setpt (i32.const 1024) (i32.const 5) (f64.const 200) (f64.const 250))
    (call $setpt (i32.const 1024) (i32.const 6) (f64.const 150) (f64.const 350))
    (call $setpt (i32.const 1024) (i32.const 7) (f64.const 100) (f64.const 250))
    (call $setpt (i32.const 1024) (i32.const 8) (f64.const 100) (f64.const 200))
    (call $setpt (i32.const 1280) (i32.const 0) (f64.const 100) (f64.const 100))
    (call $setpt (i32.const 1280) (i32.const 1) (f64.const 300) (f64.const 100))
    (call $setpt (i32.const 1280) (i32.const 2) (f64.const 300) (f64.const 300))
    (call $setpt (i32.const 1280) (i32.const 3) (f64.const 100) (f64.const 300)))

  ;; ---- clipping ----
  (func $inside (param $ax f64) (param $ay f64) (param $bx f64) (param $by f64) (param $cx f64) (param $cy f64) (result i32)
    (f64.gt
      (f64.mul (f64.sub (local.get $bx) (local.get $ax)) (f64.sub (local.get $cy) (local.get $ay)))
      (f64.mul (f64.sub (local.get $by) (local.get $ay)) (f64.sub (local.get $cx) (local.get $ax)))))

  ;; the intersection into $ix, $iy
  (func $intersect (param $ax f64) (param $ay f64) (param $bx f64) (param $by f64) (param $px f64) (param $py f64) (param $qx f64) (param $qy f64)
    (local $a1 f64) (local $b1 f64) (local $c1 f64) (local $a2 f64) (local $b2 f64) (local $c2 f64) (local $d f64)
    (local.set $a1 (f64.sub (local.get $by) (local.get $ay)))
    (local.set $b1 (f64.sub (local.get $ax) (local.get $bx)))
    (local.set $c1 (f64.add (f64.mul (local.get $a1) (local.get $ax)) (f64.mul (local.get $b1) (local.get $ay))))
    (local.set $a2 (f64.sub (local.get $qy) (local.get $py)))
    (local.set $b2 (f64.sub (local.get $px) (local.get $qx)))
    (local.set $c2 (f64.add (f64.mul (local.get $a2) (local.get $px)) (f64.mul (local.get $b2) (local.get $py))))
    (local.set $d (f64.sub (f64.mul (local.get $a1) (local.get $b2)) (f64.mul (local.get $a2) (local.get $b1))))
    (global.set $ix (f64.div
      (f64.sub (f64.mul (local.get $b2) (local.get $c1)) (f64.mul (local.get $b1) (local.get $c2)))
      (local.get $d)))
    (global.set $iy (f64.div
      (f64.sub (f64.mul (local.get $a1) (local.get $c2)) (f64.mul (local.get $a2) (local.get $c1)))
      (local.get $d))))

  (func $emit (param $x f64) (param $y f64)
    (call $setpt (global.get $rb) (global.get $rn) (local.get $x) (local.get $y))
    (global.set $rn (i32.add (global.get $rn) (i32.const 1))))

  ;; clips the subject (at 1024) by the clip polygon (at 1280); the result is $cur with $curn points
  (func $clip
    (local $i i32) (local $j i32) (local $ia i32) (local $pj i32)
    (local $ax f64) (local $ay f64) (local $bx f64) (local $by f64)
    (local $pxv f64) (local $pyv f64) (local $qx f64) (local $qy f64)
    (local $pin i32) (local $qin i32)
    ;; the ring starts as a copy of the subject in buffer X
    (local.set $j (i32.const 0))
    (loop $copy
      (call $setpt (i32.const 2048) (local.get $j) (call $px (i32.const 1024) (local.get $j)) (call $py (i32.const 1024) (local.get $j)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $copy (i32.lt_s (local.get $j) (i32.const 9))))
    (global.set $cur (i32.const 2048))
    (global.set $curn (i32.const 9))
    (local.set $i (i32.const 0))
    (loop $edges
      (global.set $rb (select (i32.const 2560) (i32.const 2048) (i32.eq (global.get $cur) (i32.const 2048))))
      (global.set $rn (i32.const 0))
      (local.set $ia (i32.rem_u (i32.add (local.get $i) (i32.const 3)) (i32.const 4)))
      (local.set $ax (call $px (i32.const 1280) (local.get $ia)))
      (local.set $ay (call $py (i32.const 1280) (local.get $ia)))
      (local.set $bx (call $px (i32.const 1280) (local.get $i)))
      (local.set $by (call $py (i32.const 1280) (local.get $i)))
      (local.set $j (i32.const 0))
      (loop $verts
        (local.set $pj (i32.rem_u (i32.add (local.get $j) (i32.sub (global.get $curn) (i32.const 1))) (global.get $curn)))
        (local.set $pxv (call $px (global.get $cur) (local.get $pj)))
        (local.set $pyv (call $py (global.get $cur) (local.get $pj)))
        (local.set $qx (call $px (global.get $cur) (local.get $j)))
        (local.set $qy (call $py (global.get $cur) (local.get $j)))
        (local.set $pin (call $inside (local.get $ax) (local.get $ay) (local.get $bx) (local.get $by) (local.get $pxv) (local.get $pyv)))
        (local.set $qin (call $inside (local.get $ax) (local.get $ay) (local.get $bx) (local.get $by) (local.get $qx) (local.get $qy)))
        (if (local.get $qin)
          (then
            (if (i32.eqz (local.get $pin))
              (then
                (call $intersect (local.get $ax) (local.get $ay) (local.get $bx) (local.get $by) (local.get $pxv) (local.get $pyv) (local.get $qx) (local.get $qy))
                (call $emit (global.get $ix) (global.get $iy))))
            (call $emit (local.get $qx) (local.get $qy)))
          (else
            (if (local.get $pin)
              (then
                (call $intersect (local.get $ax) (local.get $ay) (local.get $bx) (local.get $by) (local.get $pxv) (local.get $pyv) (local.get $qx) (local.get $qy))
                (call $emit (global.get $ix) (global.get $iy))))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $verts (i32.lt_s (local.get $j) (global.get $curn))))
      (global.set $cur (global.get $rb))
      (global.set $curn (global.get $rn))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $edges (i32.lt_s (local.get $i) (i32.const 4)))))

  ;; "M x y L x y ... Z" for n points at base
  (func $put_path (param $base i32) (param $n i32) (local $i i32)
    (loop $pts
      (call $putc (select (i32.const 77) (i32.const 76) (i32.eqz (local.get $i))))
      (call $putc (i32.const 32))
      (call $put_hund (call $px (local.get $base) (local.get $i)))
      (call $putc (i32.const 32))
      (call $put_hund (call $py (local.get $base) (local.get $i)))
      (call $putc (i32.const 32))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pts (i32.lt_s (local.get $i) (local.get $n))))
    (call $putc (i32.const 90)))

  (func $build_svg
    (call $put_cstr (i32.const 128))
    (call $put_path (i32.const 1024) (i32.const 9))
    (call $put_cstr (i32.const 320))
    (call $put_path (i32.const 1280) (i32.const 4))
    (call $put_cstr (i32.const 448))
    (call $put_path (global.get $cur) (global.get $curn))
    (call $put_cstr (i32.const 576)))

  ;; Write the buffer to plot.svg (fd 3 is the preopened directory); O_CREAT|O_TRUNC = 9.
  (func $save (result i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 704) (i32.const 8) (i32.const 9)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 1))))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.load (i32.const 12)) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (i32.load (i32.const 12))))
    (i32.const 0))

  (func (export "_start")
    (local $i i32)
    (call $init)
    (call $clip)
    (call $put_cstr (i32.const 768))
    (loop $vert
      (call $putc (i32.const 40))
      (call $put_g14 (call $px (global.get $cur) (local.get $i)))
      (call $putc (i32.const 44))
      (call $putc (i32.const 32))
      (call $put_g14 (call $py (global.get $cur) (local.get $i)))
      (call $putc (i32.const 41))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $vert (i32.lt_s (local.get $i) (global.get $curn))))
    (call $flush)
    (call $build_svg)
    (drop (call $save))
    (global.set $out (i32.const 4096))
    (call $put_cstr (i32.const 832))
    (call $flush)))
