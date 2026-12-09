;; Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Writes plot.svg through path_open on the preopened directory
;; (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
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
  ;;   2048..   the y values in tenths, as i32
  ;;   4096..   output buffer (the SVG, written to plot.svg in one fd_write)

  ;; SVG text pieces
  (data (i32.const 128)
    "<svg xmlns=\22http://www.w3.org/2000/svg\22 width=\22400\22 height=\22300\22 viewBox=\220 0 400 300\22>\0a"
    "<rect width=\22400\22 height=\22300\22 fill=\22white\22/>\0a"
    "<line x1=\2240\22 y1=\22260\22 x2=\22380\22 y2=\22260\22 stroke=\22black\22/>\0a"
    "<line x1=\2240\22 y1=\22260\22 x2=\2240\22 y2=\2220\22 stroke=\22black\22/>\0a\00")
  (data (i32.const 640) "<text x=\22\00")
  (data (i32.const 704) "\22 y=\22276\22 font-size=\2211\22 text-anchor=\22middle\22>\00")
  (data (i32.const 768) "</text>\0a\00")
  (data (i32.const 832) "<text x=\2234\22 y=\22\00")
  (data (i32.const 896) "\22 font-size=\2211\22 text-anchor=\22end\22>\00")
  (data (i32.const 960) "<polyline fill=\22none\22 stroke=\22blue\22 points=\22\00")
  (data (i32.const 1024) "\22/>\0a\00")
  (data (i32.const 1088) "<circle cx=\22\00")
  (data (i32.const 1152) "\22 cy=\22\00")
  (data (i32.const 1216) "\22 r=\223\22 fill=\22red\22/>\0a\00")
  (data (i32.const 1280) "</svg>\0a\00")
  (data (i32.const 1344) "plot.svg")
  (data (i32.const 1408) "Wrote plot.svg with 10 points\0a\00")

  ;; 27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800  (y in tenths) as little-endian i32 values
  (data (i32.const 2048)
    "\1b\00\00\00" "\1c\00\00\00" "\3a\01\00\00" "\7d\01\00\00" "\44\02\00\00"
    "\fa\02\00\00" "\ed\03\00\00" "\14\05\00\00" "\d5\05\00\00" "\08\07\00\00")

  (global $out (mut i32) (i32.const 4096))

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

  ;; ---- plot data ----
  (func $px (param $x i32) (result i32)
    (i32.add (i32.const 40) (i32.mul (i32.const 36) (local.get $x))))

  ;; 260 - (y10[i] * 12 + 50) / 100
  (func $py (param $i i32) (result i32)
    (i32.sub (i32.const 260)
      (i32.div_s
        (i32.add
          (i32.mul (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))) (i32.const 12))
          (i32.const 50))
        (i32.const 100))))

  ;; Build the SVG text in the output buffer.
  (func $plot (local $i i32) (local $v i32)
    (call $put_cstr (i32.const 128))
    ;; x axis labels 0..9
    (local.set $i (i32.const 0))
    (loop $xl
      (call $put_cstr (i32.const 640))
      (call $put_int (call $px (local.get $i)))
      (call $put_cstr (i32.const 704))
      (call $put_int (local.get $i))
      (call $put_cstr (i32.const 768))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $xl (i32.lt_s (local.get $i) (i32.const 10))))
    ;; y axis labels 0, 50, 100, 150, 200
    (local.set $v (i32.const 0))
    (loop $yl
      (call $put_cstr (i32.const 832))
      (call $put_int
        (i32.add
          (i32.sub (i32.const 260) (i32.div_s (i32.mul (local.get $v) (i32.const 12)) (i32.const 10)))
          (i32.const 4)))
      (call $put_cstr (i32.const 896))
      (call $put_int (local.get $v))
      (call $put_cstr (i32.const 768))
      (local.set $v (i32.add (local.get $v) (i32.const 50)))
      (br_if $yl (i32.le_s (local.get $v) (i32.const 200))))
    ;; polyline
    (call $put_cstr (i32.const 960))
    (local.set $i (i32.const 0))
    (loop $pl
      (if (i32.gt_s (local.get $i) (i32.const 0))
        (then (call $putc (i32.const 32)))) ;; ' '
      (call $put_int (call $px (local.get $i)))
      (call $putc (i32.const 44)) ;; ','
      (call $put_int (call $py (local.get $i)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pl (i32.lt_s (local.get $i) (i32.const 10))))
    (call $put_cstr (i32.const 1024))
    ;; circles
    (local.set $i (i32.const 0))
    (loop $ci
      (call $put_cstr (i32.const 1088))
      (call $put_int (call $px (local.get $i)))
      (call $put_cstr (i32.const 1152))
      (call $put_int (call $py (local.get $i)))
      (call $put_cstr (i32.const 1216))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $ci (i32.lt_s (local.get $i) (i32.const 10))))
    (call $put_cstr (i32.const 1280)))

  ;; Write the buffer to plot.svg (fd 3 is the preopened directory); O_CREAT|O_TRUNC = 9.
  (func $save (result i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 1344) (i32.const 8) (i32.const 9)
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
    (call $plot)
    (drop (call $save))
    (global.set $out (i32.const 4096))
    (call $put_cstr (i32.const 1408))
    (call $flush)))
