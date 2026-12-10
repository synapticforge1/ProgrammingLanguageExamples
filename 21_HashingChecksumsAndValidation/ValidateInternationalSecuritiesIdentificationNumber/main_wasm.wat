;; Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the 7 test strings, 16 bytes each, zero padded
  ;;   2048..   digit array (i32 each, up to 24)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "US0378331005")
  (data (i32.const 1040) "US0373831005")
  (data (i32.const 1056) "U50378331005")
  (data (i32.const 1072) "US03378331005")
  (data (i32.const 1088) "AU0000XVGZA3")
  (data (i32.const 1104) "AU0000VXGZA3")
  (data (i32.const 1120) "FR0000988040")
  (data (i32.const 2200) "True")
  (data (i32.const 2208) "False")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; put $n bytes starting at $p
  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $push (param $j i32) (param $v i32)
    (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2))) (local.get $v)))

  (func $dig (param $j i32) (result i32)
    (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2)))))

  ;; returns 1 when the zero-terminated string at $a is a valid ISIN
  (func $check_isin (param $a i32) (result i32)
    (local $i i32) (local $j i32) (local $k i32) (local $v i32) (local $c i32)
    (block $fail
      (block $digits_done
        (loop $scan
          (br_if $digits_done (i32.ge_s (local.get $i) (i32.const 12)))
          (local.set $c (i32.load8_u (i32.add (local.get $a) (local.get $i))))
          (if (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
            (then
              (br_if $fail (i32.lt_s (local.get $i) (i32.const 2)))
              (call $push (local.get $j) (i32.sub (local.get $c) (i32.const 48)))
              (local.set $j (i32.add (local.get $j) (i32.const 1))))
            (else
              (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
                (then
                  (br_if $fail (i32.eq (local.get $i) (i32.const 11)))
                  (local.set $k (i32.sub (local.get $c) (i32.const 55)))
                  (call $push (local.get $j) (i32.div_u (local.get $k) (i32.const 10)))
                  (call $push (i32.add (local.get $j) (i32.const 1)) (i32.rem_u (local.get $k) (i32.const 10)))
                  (local.set $j (i32.add (local.get $j) (i32.const 2))))
                (else (br $fail)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $scan)))
      ;; a longer string is invalid
      (br_if $fail (i32.load8_u (i32.add (local.get $a) (i32.const 12))))
      ;; Luhn: double every second digit from the right, starting at j-2
      (local.set $i (i32.sub (local.get $j) (i32.const 2)))
      (block $d1
        (loop $l1
          (br_if $d1 (i32.lt_s (local.get $i) (i32.const 0)))
          (local.set $k (i32.mul (i32.const 2) (call $dig (local.get $i))))
          (if (i32.gt_s (local.get $k) (i32.const 9))
            (then (local.set $k (i32.sub (local.get $k) (i32.const 9)))))
          (local.set $v (i32.add (local.get $v) (local.get $k)))
          (local.set $i (i32.sub (local.get $i) (i32.const 2)))
          (br $l1)))
      (local.set $i (i32.sub (local.get $j) (i32.const 1)))
      (block $d2
        (loop $l2
          (br_if $d2 (i32.lt_s (local.get $i) (i32.const 0)))
          (local.set $v (i32.add (local.get $v) (call $dig (local.get $i))))
          (local.set $i (i32.sub (local.get $i) (i32.const 2)))
          (br $l2)))
      (return (i32.eqz (i32.rem_u (local.get $v) (i32.const 10)))))
    (i32.const 0))

  (func $main (export "_start") (local $n i32)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $n) (i32.const 7)))
        (if (i32.gt_u (local.get $n) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (if (call $check_isin (i32.add (i32.const 1024) (i32.shl (local.get $n) (i32.const 4))))
          (then (call $put_str (i32.const 2200) (i32.const 4)))
          (else (call $put_str (i32.const 2208) (i32.const 5))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10))
    (call $flush)))
