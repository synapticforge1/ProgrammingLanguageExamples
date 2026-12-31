;; Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647,
;; index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm through path_open on the preopened
;; directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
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
  ;;   2048..   x of the ring points (i32)     4096..  y of the ring points (i32)
  ;;   6144..   the 31x31 cells, one byte each
  ;;   8192..   output buffer (the PPM, written to circle.ppm in one fd_write)
  (data (i32.const 128) "P3\0a31 31\0a255\0a\00")
  (data (i32.const 256) "255 0 255\00")
  (data (i32.const 320) "0 0 0\00")
  (data (i32.const 384) "circle.ppm")
  (data (i32.const 448) "Wrote circle.ppm with \00")
  (data (i32.const 512) " distinct points\0a\00")

  (global $out (mut i32) (i32.const 8192))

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

  ;; Fill the grid from the minstd points; returns the number of distinct cells.
  (func $build (result i32)
    (local $n i32) (local $x i32) (local $y i32) (local $r2 i32)
    (local $state i64) (local $i i32) (local $k i32) (local $cell i32) (local $count i32)
    ;; ring points, y outer, x inner
    (local.set $y (i32.const -15))
    (loop $ly
      (local.set $x (i32.const -15))
      (loop $lx
        (local.set $r2 (i32.add (i32.mul (local.get $x) (local.get $x)) (i32.mul (local.get $y) (local.get $y))))
        (if (i32.and (i32.ge_s (local.get $r2) (i32.const 100)) (i32.le_s (local.get $r2) (i32.const 225)))
          (then
            (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $n) (i32.const 2))) (local.get $x))
            (i32.store (i32.add (i32.const 4096) (i32.shl (local.get $n) (i32.const 2))) (local.get $y))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br_if $lx (i32.le_s (local.get $x) (i32.const 15))))
      (local.set $y (i32.add (local.get $y) (i32.const 1)))
      (br_if $ly (i32.le_s (local.get $y) (i32.const 15))))
    ;; 100 draws
    (local.set $state (i64.const 1))
    (loop $draw
      (local.set $state
        (i64.rem_u (i64.mul (local.get $state) (i64.const 48271)) (i64.const 2147483647)))
      (local.set $k (i32.wrap_i64 (i64.rem_u (local.get $state) (i64.extend_i32_u (local.get $n)))))
      (local.set $cell
        (i32.add (i32.const 6144)
          (i32.add
            (i32.mul (i32.add (i32.load (i32.add (i32.const 4096) (i32.shl (local.get $k) (i32.const 2)))) (i32.const 15)) (i32.const 31))
            (i32.add (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $k) (i32.const 2)))) (i32.const 15)))))
      (i32.store8 (local.get $cell) (i32.const 1))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $draw (i32.lt_s (local.get $i) (i32.const 100))))
    ;; count
    (local.set $i (i32.const 0))
    (loop $cnt
      (local.set $count (i32.add (local.get $count) (i32.load8_u (i32.add (i32.const 6144) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $cnt (i32.lt_s (local.get $i) (i32.const 961))))
    (local.get $count))

  ;; Build the PPM text in the output buffer.
  (func $ppm (local $r i32) (local $c i32)
    (call $put_cstr (i32.const 128))
    (local.set $r (i32.const 0))
    (loop $lr
      (local.set $c (i32.const 0))
      (loop $lc
        (if (i32.gt_s (local.get $c) (i32.const 0))
          (then (call $putc (i32.const 32))))
        (if (i32.load8_u (i32.add (i32.const 6144) (i32.add (i32.mul (local.get $r) (i32.const 31)) (local.get $c))))
          (then (call $put_cstr (i32.const 256)))
          (else (call $put_cstr (i32.const 320))))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $lc (i32.lt_s (local.get $c) (i32.const 31))))
      (call $putc (i32.const 10))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $lr (i32.lt_s (local.get $r) (i32.const 31)))))

  ;; Write the buffer to circle.ppm (fd 3 is the preopened directory); O_CREAT|O_TRUNC = 9.
  (func $save (result i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 384) (i32.const 10) (i32.const 9)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 1))))
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.load (i32.const 12)) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (i32.load (i32.const 12))))
    (i32.const 0))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  (func (export "_start") (local $count i32)
    (local.set $count (call $build))
    (call $ppm)
    (drop (call $save))
    (global.set $out (i32.const 8192))
    (call $put_cstr (i32.const 448))
    (call $put_int (local.get $count))
    (call $put_cstr (i32.const 512))
    (call $flush)))
