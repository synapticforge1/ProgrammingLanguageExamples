;; Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod
;; 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance,
;; ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm through path_open on the
;; preopened directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result   12..15  opened fd
  ;;   16..63   scratch for int->text
  ;;   128..    NUL-terminated text pieces
  ;;   1024..   nx (12 x i32)   1088 ny   1152 nr   1216 ng   1280 nb
  ;;   4096..   output buffer (the PPM, written to voronoi.ppm in one fd_write)
  (data (i32.const 128) "P3\0a60 60\0a255\0a\00")
  (data (i32.const 384) "voronoi.ppm")
  (data (i32.const 448) "Wrote voronoi.ppm with 12 sites\0a\00")

  (global $out (mut i32) (i32.const 4096))
  (global $state (mut i64) (i64.const 1))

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

  ;; Next minstd value reduced to 0..limit-1.
  (func $next (param $limit i32) (result i32)
    (global.set $state
      (i64.rem_u (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (i32.wrap_i64 (i64.rem_u (global.get $state) (i64.extend_i32_u (local.get $limit)))))

  ;; Draw the 12 sites: x, y, r, g, b each.
  (func $sites (local $i i32) (local $o i32)
    (loop $l
      (local.set $o (i32.shl (local.get $i) (i32.const 2)))
      (i32.store (i32.add (i32.const 1024) (local.get $o)) (call $next (i32.const 60)))
      (i32.store (i32.add (i32.const 1088) (local.get $o)) (call $next (i32.const 60)))
      (i32.store (i32.add (i32.const 1152) (local.get $o)) (call $next (i32.const 256)))
      (i32.store (i32.add (i32.const 1216) (local.get $o)) (call $next (i32.const 256)))
      (i32.store (i32.add (i32.const 1280) (local.get $o)) (call $next (i32.const 256)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_s (local.get $i) (i32.const 12)))))

  ;; Squared distance from site $i to pixel ($x, $y).
  (func $dist (param $i i32) (param $x i32) (param $y i32) (result i32)
    (local $dx i32) (local $dy i32) (local $o i32)
    (local.set $o (i32.shl (local.get $i) (i32.const 2)))
    (local.set $dx (i32.sub (i32.load (i32.add (i32.const 1024) (local.get $o))) (local.get $x)))
    (local.set $dy (i32.sub (i32.load (i32.add (i32.const 1088) (local.get $o))) (local.get $y)))
    (i32.add (i32.mul (local.get $dx) (local.get $dx)) (i32.mul (local.get $dy) (local.get $dy))))

  ;; Build the PPM text in the output buffer.
  (func $ppm (local $x i32) (local $y i32) (local $i i32) (local $j i32) (local $dmin i32) (local $d i32) (local $o i32)
    (call $put_cstr (i32.const 128))
    (loop $ly
      (local.set $x (i32.const 0))
      (loop $lx
        (local.set $dmin (call $dist (i32.const 0) (local.get $x) (local.get $y)))
        (local.set $j (i32.const 0))
        (local.set $i (i32.const 1))
        (loop $ls
          (local.set $d (call $dist (local.get $i) (local.get $x) (local.get $y)))
          (if (i32.lt_s (local.get $d) (local.get $dmin))
            (then (local.set $dmin (local.get $d)) (local.set $j (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $ls (i32.lt_s (local.get $i) (i32.const 12))))
        (if (i32.gt_s (local.get $x) (i32.const 0))
          (then (call $putc (i32.const 32))))
        (local.set $o (i32.shl (local.get $j) (i32.const 2)))
        (call $put_int (i32.load (i32.add (i32.const 1152) (local.get $o))))
        (call $putc (i32.const 32))
        (call $put_int (i32.load (i32.add (i32.const 1216) (local.get $o))))
        (call $putc (i32.const 32))
        (call $put_int (i32.load (i32.add (i32.const 1280) (local.get $o))))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br_if $lx (i32.lt_s (local.get $x) (i32.const 60))))
      (call $putc (i32.const 10))
      (local.set $y (i32.add (local.get $y) (i32.const 1)))
      (br_if $ly (i32.lt_s (local.get $y) (i32.const 60)))))

  ;; Write the buffer to voronoi.ppm (fd 3 is the preopened directory); O_CREAT|O_TRUNC = 9.
  (func $save (result i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 384) (i32.const 11) (i32.const 9)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 1))))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.load (i32.const 12)) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (i32.load (i32.const 12))))
    (i32.const 0))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func (export "_start")
    (call $sites)
    (call $ppm)
    (drop (call $save))
    (global.set $out (i32.const 4096))
    (call $put_cstr (i32.const 448))
    (call $flush)))
