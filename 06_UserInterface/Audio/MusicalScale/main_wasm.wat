;; Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WASI preview 1: wasmtime preopens only the example folder, so EXAMPLE_BUILD_DIR is out of reach. The program builds
;; the same WAV bytes in memory (at 65536), prints the same summary and writes no scale.wav file (D66).
;; WebAssembly has no sin: a Taylor series after range reduction stands in for it, and 2^(n/12) is a product of the
;; twelfth root of 2.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 8)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. note names   1100.. semitone offsets   1200.. text
  ;;   4096..   output buffer (flushed once at the end)
  ;;   65536..  the WAV file (44-byte header, then 176400 16-bit samples)
  (global $out (mut i32) (i32.const 4096))
  (global $wav i32 (i32.const 65536))
  (global $pi f64 (f64.const 3.141592653589793))

  ;; C4 D4 E4 F4 G4 A4 B4 C5
  (data (i32.const 1024) "C4D4E4F4G4A4B4C5")
  ;; semitones above C4: 0 2 4 5 7 9 11 12
  (data (i32.const 1100) "\00\02\04\05\07\09\0b\0c")
  (data (i32.const 1200) "Samples: ")
  (data (i32.const 1216) "WAV bytes: ")
  ;; WAV tags
  (data (i32.const 65536) "RIFF")
  (data (i32.const 65544) "WAVEfmt ")
  (data (i32.const 65572) "data")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (loop $again
      (if (i32.gt_s (local.get $n) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (local.set $n (i32.sub (local.get $n) (i32.const 1)))
          (br $again)))))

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

  ;; prints x with two decimals (x is positive and small)
  (func $put_f2 (param $x f64) (local $c i32)
    (local.set $c (i32.trunc_f64_s
      (f64.floor (f64.add (f64.mul (local.get $x) (f64.const 100)) (f64.const 0.5)))))
    (call $put_int (i32.div_u (local.get $c) (i32.const 100)))
    (call $putc (i32.const 46)) ;; '.'
    (if (i32.lt_u (i32.rem_u (local.get $c) (i32.const 100)) (i32.const 10))
      (then (call $putc (i32.const 48))))
    (call $put_int (i32.rem_u (local.get $c) (i32.const 100))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- maths ----
  (func $sin (param $x f64) (result f64)
    (local $term f64) (local $sum f64) (local $n i32) (local $two_pi f64)
    (local.set $two_pi (f64.mul (f64.const 2) (global.get $pi)))
    ;; reduce to [-pi, pi]
    (local.set $x (f64.sub (local.get $x)
      (f64.mul (local.get $two_pi)
        (f64.floor (f64.add (f64.div (local.get $x) (local.get $two_pi)) (f64.const 0.5))))))
    (local.set $term (local.get $x))
    (local.set $sum (local.get $x))
    (local.set $n (i32.const 1))
    (loop $terms
      (local.set $term
        (f64.div
          (f64.mul (local.get $term) (f64.neg (f64.mul (local.get $x) (local.get $x))))
          (f64.convert_i32_s
            (i32.mul (i32.mul (i32.const 2) (local.get $n))
                     (i32.add (i32.mul (i32.const 2) (local.get $n)) (i32.const 1))))))
      (local.set $sum (f64.add (local.get $sum) (local.get $term)))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $terms (i32.lt_s (local.get $n) (i32.const 20))))
    (local.get $sum))

  ;; 2^(n/12) as a product of the twelfth root of 2
  (func $ratio (param $n i32) (result f64) (local $r f64) (local $i i32) (local $m i32)
    (local.set $r (f64.const 1))
    (local.set $m (select (i32.sub (i32.const 0) (local.get $n)) (local.get $n)
                           (i32.lt_s (local.get $n) (i32.const 0))))
    (block $done
      (loop $mul
        (br_if $done (i32.ge_s (local.get $i) (local.get $m)))
        (local.set $r (f64.mul (local.get $r) (f64.const 1.0594630943592953)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $mul)))
    (if (result f64) (i32.lt_s (local.get $n) (i32.const 0))
      (then (f64.div (f64.const 1) (local.get $r)))
      (else (local.get $r))))

  (func $main (export "_start")
    (local $k i32) (local $i i32) (local $freq f64) (local $s f64) (local $v i32)
    ;; header fields (little-endian stores); 352800 = 176400 * 2 data bytes
    (i32.store (i32.add (global.get $wav) (i32.const 4)) (i32.const 352836)) ;; 36 + data
    (i32.store (i32.add (global.get $wav) (i32.const 16)) (i32.const 16))
    (i32.store16 (i32.add (global.get $wav) (i32.const 20)) (i32.const 1))
    (i32.store16 (i32.add (global.get $wav) (i32.const 22)) (i32.const 1))
    (i32.store (i32.add (global.get $wav) (i32.const 24)) (i32.const 44100))
    (i32.store (i32.add (global.get $wav) (i32.const 28)) (i32.const 88200))
    (i32.store16 (i32.add (global.get $wav) (i32.const 32)) (i32.const 2))
    (i32.store16 (i32.add (global.get $wav) (i32.const 34)) (i32.const 16))
    (i32.store (i32.add (global.get $wav) (i32.const 40)) (i32.const 352800))

    (block $notes_done
      (loop $notes
        (br_if $notes_done (i32.ge_s (local.get $k) (i32.const 8)))
        (local.set $freq
          (f64.mul (f64.const 440)
            (call $ratio (i32.sub (i32.load8_u (i32.add (i32.const 1100) (local.get $k))) (i32.const 9)))))
        (call $put_str (i32.add (i32.const 1024) (i32.mul (local.get $k) (i32.const 2))) (i32.const 2))
        (call $putc (i32.const 32))
        (call $put_f2 (local.get $freq))
        (call $putc (i32.const 10))
        (local.set $i (i32.const 0))
        (block $samples_done
          (loop $samples
            (br_if $samples_done (i32.ge_s (local.get $i) (i32.const 22050)))
            (local.set $s
              (call $sin
                (f64.mul
                  (f64.mul (local.get $freq)
                    (f64.div (f64.convert_i32_s (local.get $i)) (f64.const 44100)))
                  (f64.mul (f64.const 2) (global.get $pi)))))
            (if (i32.ge_s (local.get $i) (i32.const 19845)) ;; 22050 - 2205
              (then
                (local.set $s
                  (f64.mul (local.get $s)
                    (f64.sub (f64.const 1)
                      (f64.div
                        (f64.convert_i32_s (i32.sub (local.get $i) (i32.const 19845)))
                        (f64.const 2204)))))))
            (local.set $v (i32.trunc_f64_s (f64.mul (local.get $s) (f64.const 32767))))
            (i32.store16
              (i32.add (global.get $wav)
                (i32.add (i32.const 44)
                  (i32.mul (i32.add (i32.mul (local.get $k) (i32.const 22050)) (local.get $i)) (i32.const 2))))
              (local.get $v))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $samples)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $notes)))

    (call $put_str (i32.const 1200) (i32.const 9))
    (call $put_int (i32.mul (local.get $k) (i32.const 22050))) ;; k = 8 notes
    (call $putc (i32.const 10))
    (call $put_str (i32.const 1216) (i32.const 11))
    (call $put_int (i32.add (i32.const 44) (i32.mul (i32.mul (local.get $k) (i32.const 22050)) (i32.const 2))))
    (call $putc (i32.const 10))
    (call $flush)))
