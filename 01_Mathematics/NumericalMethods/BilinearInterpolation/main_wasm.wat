;; Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
;; The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
;; WASI preview 1: run it with the folder preopened (fd 3), wasmtime run --dir . main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  ;; Memory layout:
  ;;   0..7    iovec    8..11 byte-count result    12..15 opened fd
  ;;   128..   NUL-terminated text pieces and the two file names
  ;;   4096..  input pixels, 3 bytes each (up to 100 x 100)
  ;;   36864.. output pixels, 3 bytes each (up to 160 x 160)
  ;;   131072.. the input file text (up to 128 KB)
  ;;   262144.. output buffer (the new PPM, then the printed line)
  (memory (export "memory") 12)
  (data (i32.const 128) "rsc/test_image.ppm")            ;; 18 bytes
  (data (i32.const 160) "test_image_larger.ppm")         ;; 21 bytes
  (data (i32.const 192) "P3\0a\00")
  (data (i32.const 200) "\0a255\0a\00")
  (data (i32.const 208) "Wrote test_image_larger.ppm: \00")
  (data (i32.const 240) ", checksum \00")

  (global $pixels i32 (i32.const 4096))
  (global $new_pixels i32 (i32.const 36864))
  (global $in (mut i32) (i32.const 131072))
  (global $out (mut i32) (i32.const 262144))
  (global $width (mut i32) (i32.const 0))
  (global $height (mut i32) (i32.const 0))
  (global $new_width (mut i32) (i32.const 0))
  (global $new_height (mut i32) (i32.const 0))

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

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; Write the output buffer to a file descriptor and empty it.
  (func $flush (param $fd i32)
    (i32.store (i32.const 0) (i32.const 262144))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 262144)))
    (if (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8))
      (then (unreachable)))
    (global.set $out (i32.const 262144)))

  ;; Open a file in the preopened directory; $oflags 0 opens an existing file, 9 creates or empties it.
  (func $open (param $name i32) (param $len i32) (param $oflags i32) (param $rights i64) (result i32)
    (if (call $path_open (i32.const 3) (i32.const 0) (local.get $name) (local.get $len) (local.get $oflags)
          (local.get $rights) (i64.const 0) (i32.const 0) (i32.const 12))
      (then (unreachable)))
    (i32.load (i32.const 12)))

  ;; The next whole number in the input text; anything that is not a digit separates numbers.
  (func $next_int (result i32) (local $n i32) (local $c i32)
    (loop $skip
      (local.set $c (i32.load8_u (global.get $in)))
      (if (i32.eqz (local.get $c)) (then (unreachable)))   ;; end of the text
      (if (i32.gt_u (i32.sub (local.get $c) (i32.const 48)) (i32.const 9))
        (then
          (global.set $in (i32.add (global.get $in) (i32.const 1)))
          (br $skip))))
    (loop $digits
      (local.set $n (i32.add (i32.mul (local.get $n) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
      (global.set $in (i32.add (global.get $in) (i32.const 1)))
      (local.set $c (i32.load8_u (global.get $in)))
      (br_if $digits (i32.le_u (i32.sub (local.get $c) (i32.const 48)) (i32.const 9))))
    (local.get $n))

  ;; A plain-text PPM: P3, width, height, 255, then r g b per pixel.
  (func $open_image (local $fd i32) (local $end i32) (local $i i32)
    (local.set $fd (call $open (i32.const 128) (i32.const 18) (i32.const 0) (i64.const 2)))  ;; right fd_read
    (local.set $end (global.get $in))
    (loop $read
      (i32.store (i32.const 0) (local.get $end))
      (i32.store (i32.const 4) (i32.sub (i32.const 262143) (local.get $end)))
      (if (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8))
        (then (unreachable)))
      (local.set $end (i32.add (local.get $end) (i32.load (i32.const 8))))
      (br_if $read (i32.load (i32.const 8))))
    (drop (call $fd_close (local.get $fd)))
    (drop (call $next_int))                          ;; the 3 of "P3"
    (global.set $width (call $next_int))
    (global.set $height (call $next_int))
    (drop (call $next_int))                          ;; 255
    (loop $values
      (i32.store8 (i32.add (global.get $pixels) (local.get $i)) (call $next_int))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $values (i32.lt_u (local.get $i)
        (i32.mul (i32.const 3) (i32.mul (global.get $width) (global.get $height)))))))

  ;; Colour $i of input pixel ($x, $y), as a float.
  (func $get_pixel (param $x i32) (param $y i32) (param $i i32) (result f64)
    (f64.convert_i32_u (i32.load8_u
      (i32.add (i32.add (global.get $pixels) (local.get $i))
        (i32.mul (i32.const 3) (i32.add (i32.mul (local.get $y) (global.get $width)) (local.get $x)))))))

  (func $min (param $a i32) (param $b i32) (result i32)
    (select (local.get $a) (local.get $b) (i32.lt_s (local.get $a) (local.get $b))))

  (func $lerp (param $s f64) (param $e f64) (param $t f64) (result f64)
    (f64.add (local.get $s) (f64.mul (f64.sub (local.get $e) (local.get $s)) (local.get $t))))

  (func $blerp (param $c00 f64) (param $c10 f64) (param $c01 f64) (param $c11 f64) (param $tx f64) (param $ty f64) (result f64)
    (call $lerp
      (call $lerp (local.get $c00) (local.get $c10) (local.get $tx))
      (call $lerp (local.get $c01) (local.get $c11) (local.get $tx))
      (local.get $ty)))

  ;; n / new_size * (size - 1): the place of output column or row $n in the input image
  (func $source (param $n i32) (param $new_size i32) (param $size i32) (result f64)
    (f64.mul
      (f64.div (f64.convert_i32_u (local.get $n)) (f64.convert_i32_u (local.get $new_size)))
      (f64.convert_i32_u (i32.sub (local.get $size) (i32.const 1)))))

  (func $scale (param $scale_x f64) (param $scale_y f64)
    (local $x i32) (local $y i32) (local $i i32) (local $gx f64) (local $gy f64)
    (local $gxi i32) (local $gyi i32) (local $gxn i32) (local $gyn i32)
    (global.set $new_width (i32.trunc_f64_u (f64.mul (f64.convert_i32_u (global.get $width)) (local.get $scale_x))))
    (global.set $new_height (i32.trunc_f64_u (f64.mul (f64.convert_i32_u (global.get $height)) (local.get $scale_y))))
    (loop $columns
      (local.set $y (i32.const 0))
      (loop $rows
        (local.set $gx (call $source (local.get $x) (global.get $new_width) (global.get $width)))
        (local.set $gy (call $source (local.get $y) (global.get $new_height) (global.get $height)))
        (local.set $gxi (i32.trunc_f64_u (local.get $gx)))
        (local.set $gyi (i32.trunc_f64_u (local.get $gy)))
        (local.set $gxn (call $min (i32.add (local.get $gxi) (i32.const 1)) (i32.sub (global.get $width) (i32.const 1))))
        (local.set $gyn (call $min (i32.add (local.get $gyi) (i32.const 1)) (i32.sub (global.get $height) (i32.const 1))))
        (local.set $i (i32.const 0))
        (loop $colours
          (i32.store8
            (i32.add (i32.add (global.get $new_pixels) (local.get $i))
              (i32.mul (i32.const 3) (i32.add (i32.mul (local.get $y) (global.get $new_width)) (local.get $x))))
            (i32.trunc_f64_u (call $blerp
              (call $get_pixel (local.get $gxi) (local.get $gyi) (local.get $i))
              (call $get_pixel (local.get $gxn) (local.get $gyi) (local.get $i))
              (call $get_pixel (local.get $gxi) (local.get $gyn) (local.get $i))
              (call $get_pixel (local.get $gxn) (local.get $gyn) (local.get $i))
              (f64.sub (local.get $gx) (f64.convert_i32_u (local.get $gxi)))
              (f64.sub (local.get $gy) (f64.convert_i32_u (local.get $gyi))))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $colours (i32.lt_u (local.get $i) (i32.const 3))))
        (local.set $y (i32.add (local.get $y) (i32.const 1)))
        (br_if $rows (i32.lt_u (local.get $y) (global.get $new_height))))
      (local.set $x (i32.add (local.get $x) (i32.const 1)))
      (br_if $columns (i32.lt_u (local.get $x) (global.get $new_width)))))

  ;; Write the new image as a PPM and return the checksum of its values.
  (func $save (result i32) (local $i i32) (local $v i32) (local $total i32) (local $row i32) (local $fd i32)
    (call $put_cstr (i32.const 192))
    (call $put_int (global.get $new_width))
    (call $putc (i32.const 32))
    (call $put_int (global.get $new_height))
    (call $put_cstr (i32.const 200))
    (local.set $row (i32.mul (i32.const 3) (global.get $new_width)))
    (loop $values
      (local.set $v (i32.load8_u (i32.add (global.get $new_pixels) (local.get $i))))
      (call $put_int (local.get $v))
      (local.set $total (i32.rem_u
        (i32.add (i32.mul (local.get $total) (i32.const 31)) (local.get $v))
        (i32.const 1000003)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      ;; a line break after each row, a space between values
      (call $putc (select (i32.const 32) (i32.const 10) (i32.rem_u (local.get $i) (local.get $row))))
      (br_if $values (i32.lt_u (local.get $i) (i32.mul (local.get $row) (global.get $new_height)))))
    (local.set $fd (call $open (i32.const 160) (i32.const 21) (i32.const 9) (i64.const 64)))  ;; right fd_write
    (call $flush (local.get $fd))
    (drop (call $fd_close (local.get $fd)))
    (local.get $total))

  (func (export "_start") (local $checksum i32)
    (call $open_image)
    (call $scale (f64.const 1.6) (f64.const 1.6))
    (local.set $checksum (call $save))
    (call $put_cstr (i32.const 208))
    (call $put_int (global.get $new_width))
    (call $putc (i32.const 120))                     ;; x
    (call $put_int (global.get $new_height))
    (call $put_cstr (i32.const 240))
    (call $put_int (local.get $checksum))
    (call $putc (i32.const 10))
    (call $flush (i32.const 1))))
