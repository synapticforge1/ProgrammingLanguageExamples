;; Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   256..    dir table: 4 pairs of little-endian i32 (dy, dx) = (0,-1) (-1,0) (0,1) (1,0)
  ;;   512..    next[4] as i32
  ;;   4096..   output buffer (flushed once at the end)
  ;;   8192..   the grid, one byte per point, (h+1)*(w+1) <= 100 bytes
  (global $out (mut i32) (i32.const 4096))
  (global $grid i32 (i32.const 8192))
  (global $w (mut i32) (i32.const 0))
  (global $h (mut i32) (i32.const 0))
  (global $len (mut i32) (i32.const 0))
  (global $cnt (mut i32) (i32.const 0))

  (data (i32.const 256)
    "\00\00\00\00" "\ff\ff\ff\ff"
    "\ff\ff\ff\ff" "\00\00\00\00"
    "\00\00\00\00" "\01\00\00\00"
    "\01\00\00\00" "\00\00\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  ;; ---- grid access ----
  (func $inc (param $i i32)
    (i32.store8 (i32.add (global.get $grid) (local.get $i))
      (i32.add (i32.load8_u (i32.add (global.get $grid) (local.get $i))) (i32.const 1))))

  (func $dec (param $i i32)
    (i32.store8 (i32.add (global.get $grid) (local.get $i))
      (i32.sub (i32.load8_u (i32.add (global.get $grid) (local.get $i))) (i32.const 1))))

  (func $get (param $i i32) (result i32)
    (i32.load8_u (i32.add (global.get $grid) (local.get $i))))

  ;; ---- the algorithm (from main_c.c) ----
  (func $walk (param $y i32) (param $x i32)
    (local $i i32) (local $t i32)
    (if (i32.or
          (i32.or (i32.eqz (local.get $y)) (i32.eq (local.get $y) (global.get $h)))
          (i32.or (i32.eqz (local.get $x)) (i32.eq (local.get $x) (global.get $w))))
      (then
        (global.set $cnt (i32.add (global.get $cnt) (i32.const 2)))
        (return)))

    (local.set $t
      (i32.add (i32.mul (local.get $y) (i32.add (global.get $w) (i32.const 1))) (local.get $x)))
    (call $inc (local.get $t))
    (call $inc (i32.sub (global.get $len) (local.get $t)))

    (loop $dirs
      (if (i32.eqz (call $get
            (i32.add (local.get $t)
              (i32.load (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2)))))))
        (then
          (call $walk
            (i32.add (local.get $y)
              (i32.load (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 3)))))
            (i32.add (local.get $x)
              (i32.load (i32.add (i32.const 260) (i32.shl (local.get $i) (i32.const 3))))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $dirs (i32.lt_u (local.get $i) (i32.const 4))))

    (call $dec (local.get $t))
    (call $dec (i32.sub (global.get $len) (local.get $t))))

  (func $solve (param $hh i32) (param $ww i32) (param $recur i32) (result i32)
    (local $t i32) (local $cy i32) (local $cx i32) (local $x i32) (local $n i32)
    (global.set $h (local.get $hh))
    (global.set $w (local.get $ww))

    (if (i32.and (global.get $h) (i32.const 1))
      (then
        (local.set $t (global.get $w))
        (global.set $w (global.get $h))
        (global.set $h (local.get $t))))
    (if (i32.and (global.get $h) (i32.const 1)) (then (return (i32.const 0))))
    (if (i32.eq (global.get $w) (i32.const 1)) (then (return (i32.const 1))))
    (if (i32.eq (global.get $w) (i32.const 2)) (then (return (global.get $h))))
    (if (i32.eq (global.get $h) (i32.const 2)) (then (return (global.get $w))))

    (local.set $cy (i32.shr_u (global.get $h) (i32.const 1)))
    (local.set $cx (i32.shr_u (global.get $w) (i32.const 1)))

    (global.set $len (i32.mul (i32.add (global.get $h) (i32.const 1)) (i32.add (global.get $w) (i32.const 1))))
    (memory.fill (global.get $grid) (i32.const 0) (global.get $len))
    (global.set $len (i32.sub (global.get $len) (i32.const 1)))

    (i32.store (i32.const 512) (i32.const -1))
    (i32.store (i32.const 516) (i32.sub (i32.const -1) (global.get $w)))
    (i32.store (i32.const 520) (i32.const 1))
    (i32.store (i32.const 524) (i32.add (global.get $w) (i32.const 1)))

    (if (local.get $recur) (then (global.set $cnt (i32.const 0))))
    (local.set $x (i32.add (local.get $cx) (i32.const 1)))
    (block $done
      (loop $cols
        (br_if $done (i32.ge_s (local.get $x) (global.get $w)))
        (local.set $t
          (i32.add (i32.mul (local.get $cy) (i32.add (global.get $w) (i32.const 1))) (local.get $x)))
        (i32.store8 (i32.add (global.get $grid) (local.get $t)) (i32.const 1))
        (i32.store8 (i32.add (global.get $grid) (i32.sub (global.get $len) (local.get $t))) (i32.const 1))
        (call $walk (i32.sub (local.get $cy) (i32.const 1)) (local.get $x))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br $cols)))
    (global.set $cnt (i32.add (global.get $cnt) (i32.const 1)))

    (if (i32.eq (global.get $h) (global.get $w))
      (then (global.set $cnt (i32.mul (global.get $cnt) (i32.const 2))))
      (else
        (if (i32.and
              (i32.eqz (i32.and (global.get $w) (i32.const 1)))
              (local.get $recur))
          (then
            (local.set $n (call $solve (global.get $w) (global.get $h) (i32.const 0)))))))

    (global.get $cnt))

  (func (export "_start")
    (local $y i32) (local $x i32)
    (local.set $y (i32.const 1))
    (loop $rows
      (local.set $x (i32.const 1))
      (loop $cols
        (if (i32.or
              (i32.eqz (i32.and (local.get $x) (i32.const 1)))
              (i32.eqz (i32.and (local.get $y) (i32.const 1))))
          (then
            (call $put_int (local.get $y))
            (call $putc (i32.const 32))
            (call $putc (i32.const 120)) ;; 'x'
            (call $putc (i32.const 32))
            (call $put_int (local.get $x))
            (call $putc (i32.const 58)) ;; ':'
            (call $putc (i32.const 32))
            (call $put_int (call $solve (local.get $y) (local.get $x) (i32.const 1)))
            (call $putc (i32.const 10))))
        (local.set $x (i32.add (local.get $x) (i32.const 1)))
        (br_if $cols (i32.le_u (local.get $x) (local.get $y))))
      (local.set $y (i32.add (local.get $y) (i32.const 1)))
      (br_if $rows (i32.le_u (local.get $y) (i32.const 9))))
    (call $flush)))
