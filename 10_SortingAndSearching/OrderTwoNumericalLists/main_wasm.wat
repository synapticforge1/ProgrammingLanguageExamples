;; Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024..  data   2048.. string constants
  ;;   8192..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  ;; 7 records of 36 bytes at 1024: length, then up to 8 i32 values
  (data (i32.const 1024) "\05\00\00\00\01\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00\05\00\00\00") ;; [1,2,3,4,5]
  (data (i32.const 1060) "\06\00\00\00\01\00\00\00\02\00\00\00\01\00\00\00\05\00\00\00\02\00\00\00\02\00\00\00") ;; [1,2,1,5,2,2]
  (data (i32.const 1096) "\05\00\00\00\01\00\00\00\02\00\00\00\01\00\00\00\05\00\00\00\02\00\00\00") ;; [1,2,1,5,2]
  (data (i32.const 1132) "\05\00\00\00\01\00\00\00\02\00\00\00\01\00\00\00\05\00\00\00\02\00\00\00") ;; [1,2,1,5,2]
  (data (i32.const 1168) "\05\00\00\00\01\00\00\00\02\00\00\00\01\00\00\00\03\00\00\00\02\00\00\00") ;; [1,2,1,3,2]
  (data (i32.const 1204) "\08\00\00\00\01\00\00\00\02\00\00\00\00\00\00\00\04\00\00\00\04\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; [1,2,0,4,4,0,0,0]
  (data (i32.const 1240) "\08\00\00\00\01\00\00\00\02\00\00\00\00\00\00\00\04\00\00\00\04\00\00\00\01\00\00\00\00\00\00\00\00\00\00\00") ;; [1,2,0,4,4,1,0,0]
  (data (i32.const 2048) "\6c\69\73\74") ;; "list"
  (data (i32.const 2052) "\20\3a\20\5b") ;; " : ["
  (data (i32.const 2056) "\20\3e\20\6c\69\73\74") ;; " > list"
  (data (i32.const 2063) "\20\3d\20") ;; " = "
  (data (i32.const 2066) "\5d\0a") ;; "]\n"
  (data (i32.const 2068) "\54\72\75\65") ;; "True"
  (data (i32.const 2072) "\46\61\6c\73\65") ;; "False"
  (data (i32.const 2077) "\2c\20") ;; ", "
  (data (i32.const 2079) "\0a") ;; "\n"

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  (func $len (param $l i32) (result i32) (i32.load (i32.add (i32.const 1024) (i32.mul (local.get $l) (i32.const 36)))))
  (func $at (param $l i32) (param $i i32) (result i32)
    (i32.load (i32.add (i32.add (i32.const 1028) (i32.mul (local.get $l) (i32.const 36))) (i32.shl (local.get $i) (i32.const 2)))))

  ;; lexicographic compare: -1, 0 or 1
  (func $cmp (param $a i32) (param $b i32) (result i32)
    (local $i i32) (local $n i32) (local $x i32) (local $y i32)
    (local.set $n (call $len (local.get $a)))
    (if (i32.gt_s (local.get $n) (call $len (local.get $b))) (then (local.set $n (call $len (local.get $b)))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $x (call $at (local.get $a) (local.get $i)))
        (local.set $y (call $at (local.get $b) (local.get $i)))
        (if (i32.ne (local.get $x) (local.get $y))
          (then (return (select (i32.const 1) (i32.const -1) (i32.gt_s (local.get $x) (local.get $y))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.eq (call $len (local.get $a)) (call $len (local.get $b))) (then (return (i32.const 0))))
    (select (i32.const 1) (i32.const -1) (i32.gt_s (call $len (local.get $a)) (call $len (local.get $b)))))

  (func (export "_start") (local $l i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $l) (i32.const 7)))
        (call $put_str (i32.const 2048) (i32.const 4))
        (call $put_int (i32.add (local.get $l) (i32.const 1)))
        (call $put_str (i32.const 2052) (i32.const 4))
        (local.set $i (i32.const 0))
        (block $d2
          (loop $n2
            (br_if $d2 (i32.ge_s (local.get $i) (call $len (local.get $l))))
            (if (i32.gt_s (local.get $i) (i32.const 0)) (then (call $put_str (i32.const 2077) (i32.const 2))))
            (call $put_int (call $at (local.get $l) (local.get $i)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $n2)))
        (call $put_str (i32.const 2066) (i32.const 2))
        (local.set $l (i32.add (local.get $l) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))
    (local.set $l (i32.const 0))
    (block $done3
      (loop $n3
        (br_if $done3 (i32.ge_s (local.get $l) (i32.const 6)))
        (call $put_str (i32.const 2048) (i32.const 4))
        (call $put_int (i32.add (local.get $l) (i32.const 1)))
        (call $put_str (i32.const 2056) (i32.const 7))
        (call $put_int (i32.add (local.get $l) (i32.const 2)))
        (call $put_str (i32.const 2063) (i32.const 3))
        (if (i32.gt_s (call $cmp (local.get $l) (i32.add (local.get $l) (i32.const 1))) (i32.const 0))
          (then (call $put_str (i32.const 2068) (i32.const 4)))
          (else (call $put_str (i32.const 2072) (i32.const 5))))
        (call $putc (i32.const 10))
        (local.set $l (i32.add (local.get $l) (i32.const 1)))
        (br $n3)))
    (call $flush)))
