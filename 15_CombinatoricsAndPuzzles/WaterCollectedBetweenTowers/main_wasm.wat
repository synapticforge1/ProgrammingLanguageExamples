;; Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024 highest_left, 1152 highest_right, 1280 water_level (16 i32 each)
  ;;   2048..   the seven towers: count, then the heights (i32 little-endian)
  ;;   3072..   the five 16-byte labels
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $hl i32 (i32.const 1024))
  (global $hr i32 (i32.const 1152))
  (global $wl i32 (i32.const 1280))

  ;; towers: [1,5,3,7,2] [5,3,7,2,6,4,5,9,1,2] [2,6,3,5,2,8,1,4,2,2,5,3,5,7,4,1]
  ;;         [5,5,5,5] [5,6,7,8] [8,7,7,6] [6,7,10,7,6]
  (data (i32.const 2048)
    "\05\00\00\00" "\01\00\00\00" "\05\00\00\00" "\03\00\00\00" "\07\00\00\00" "\02\00\00\00" 
    "\0a\00\00\00" "\05\00\00\00" "\03\00\00\00" "\07\00\00\00" "\02\00\00\00" "\06\00\00\00" "\04\00\00\00" "\05\00\00\00" "\09\00\00\00" "\01\00\00\00" "\02\00\00\00" 
    "\10\00\00\00" "\02\00\00\00" "\06\00\00\00" "\03\00\00\00" "\05\00\00\00" "\02\00\00\00" "\08\00\00\00" "\01\00\00\00" "\04\00\00\00" "\02\00\00\00" "\02\00\00\00" "\05\00\00\00" "\03\00\00\00" "\05\00\00\00" "\07\00\00\00" "\04\00\00\00" "\01\00\00\00" 
    "\04\00\00\00" "\05\00\00\00" "\05\00\00\00" "\05\00\00\00" "\05\00\00\00" 
    "\04\00\00\00" "\05\00\00\00" "\06\00\00\00" "\07\00\00\00" "\08\00\00\00" 
    "\04\00\00\00" "\08\00\00\00" "\07\00\00\00" "\07\00\00\00" "\06\00\00\00" 
    "\05\00\00\00" "\06\00\00\00" "\07\00\00\00" "\0a\00\00\00" "\07\00\00\00" "\06\00\00\00" 
  )
  (data (i32.const 3072) "highest_left:   " "highest_right:  " "water_level:    " "tower_level:    " "total_water:    ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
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

  ;; label k (0..4), then "[a, b, c]\n" for the n i32 values at arr
  (func $put_list (param $label i32) (param $arr i32) (param $n i32) (local $i i32)
    (call $put_str (i32.add (i32.const 3072) (i32.shl (local.get $label) (i32.const 4))) (i32.const 16))
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ', '
        (call $put_int (i32.load (i32.add (local.get $arr) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10)))

  (func $max (param $a i32) (param $b i32) (result i32)
    (select (local.get $a) (local.get $b) (i32.gt_s (local.get $a) (local.get $b))))
  (func $min (param $a i32) (param $b i32) (result i32)
    (select (local.get $a) (local.get $b) (i32.lt_s (local.get $a) (local.get $b))))

  ;; heights at t (n values): the arrays, water levels, and the report
  (func $water_collected (param $t i32) (param $n i32) (result i32)
    (local $i i32) (local $w i32) (local $total i32)
    ;; highest_left[i] = max(highest_left[i-1], tower[i-1]), 0 for i = 0
    (local.set $i (i32.const 1))
    (block $ld
      (loop $l
        (br_if $ld (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store (i32.add (global.get $hl) (i32.shl (local.get $i) (i32.const 2)))
          (call $max
            (i32.load (i32.add (global.get $hl) (i32.shl (i32.sub (local.get $i) (i32.const 1)) (i32.const 2))))
            (i32.load (i32.add (local.get $t) (i32.shl (i32.sub (local.get $i) (i32.const 1)) (i32.const 2))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (i32.store (global.get $hl) (i32.const 0))
    ;; highest_right[i] = max(highest_right[i+1], tower[i+1]), 0 for i = n-1
    (i32.store (i32.add (global.get $hr) (i32.shl (i32.sub (local.get $n) (i32.const 1)) (i32.const 2))) (i32.const 0))
    (local.set $i (i32.sub (local.get $n) (i32.const 1)))
    (block $rd
      (loop $r
        (br_if $rd (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (i32.store (i32.add (global.get $hr) (i32.shl (local.get $i) (i32.const 2)))
          (call $max
            (i32.load (i32.add (global.get $hr) (i32.shl (i32.add (local.get $i) (i32.const 1)) (i32.const 2))))
            (i32.load (i32.add (local.get $t) (i32.shl (i32.add (local.get $i) (i32.const 1)) (i32.const 2))))))
        (br $r)))
    ;; water_level[i] = max(min(left, right) - tower[i], 0)
    (local.set $i (i32.const 0))
    (block $wd
      (loop $wlp
        (br_if $wd (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $w
          (call $max
            (i32.sub
              (call $min
                (i32.load (i32.add (global.get $hl) (i32.shl (local.get $i) (i32.const 2))))
                (i32.load (i32.add (global.get $hr) (i32.shl (local.get $i) (i32.const 2)))))
              (i32.load (i32.add (local.get $t) (i32.shl (local.get $i) (i32.const 2)))))
            (i32.const 0)))
        (i32.store (i32.add (global.get $wl) (i32.shl (local.get $i) (i32.const 2))) (local.get $w))
        (local.set $total (i32.add (local.get $total) (local.get $w)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $wlp)))
    (call $put_list (i32.const 0) (global.get $hl) (local.get $n))
    (call $put_list (i32.const 1) (global.get $hr) (local.get $n))
    (call $put_list (i32.const 2) (global.get $wl) (local.get $n))
    (call $put_list (i32.const 3) (local.get $t) (local.get $n))
    (call $put_str (i32.const 3136) (i32.const 16))
    (call $put_int (local.get $total))
    (call $putc (i32.const 10))
    (call $putc (i32.const 10))
    (local.get $total))

  (func $main (export "_start") (local $p i32) (local $k i32) (local $n i32)
    (local.set $p (i32.const 2048))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (i32.const 7)))
        (local.set $n (i32.load (local.get $p)))
        (drop (call $water_collected (i32.add (local.get $p) (i32.const 4)) (local.get $n)))
        (local.set $p (i32.add (local.get $p) (i32.shl (i32.add (local.get $n) (i32.const 1)) (i32.const 2))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $flush))
)
