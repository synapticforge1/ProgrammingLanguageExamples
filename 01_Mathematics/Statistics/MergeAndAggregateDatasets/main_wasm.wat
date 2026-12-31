;; Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   512..    output texts
  ;;   1024..   patients.csv as text, ends with a 0 byte
  ;;   2048..   visits.csv as text, ends with a 0 byte
  ;;   4096..   output buffer (flushed once at the end)
  (data (i32.const 512) "Patient ID: ")          ;; 12 bytes
  (data (i32.const 528) ", Last Name: ")         ;; 13 bytes
  (data (i32.const 544) ", Max Visit Date: ")    ;; 18 bytes
  (data (i32.const 576) ", Sum Score: ")         ;; 13 bytes
  (data (i32.const 592) ", Mean Score: ")        ;; 14 bytes
  (data (i32.const 608) "None")
  (data (i32.const 612) "nan")
  (data (i32.const 1024)
    "PATIENT_ID,LASTNAME\n"
    "1001,Hopper\n"
    "4004,Wirth\n"
    "3003,Kemeny\n"
    "2002,Gosling\n"
    "5005,Kurtz\n\00")
  (data (i32.const 2048)
    "PATIENT_ID,VISIT_DATE,SCORE\n"
    "2002,2020-09-10,6.8\n"
    "1001,2020-09-17,5.5\n"
    "4004,2020-09-24,8.4\n"
    "2002,2020-10-08,\n"
    "1001,,6.6\n"
    "3003,2020-11-12,\n"
    "4004,2020-11-05,7.0\n"
    "1001,2020-11-19,5.3\n\00")

  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (memory.copy (global.get $out) (local.get $p) (local.get $len))
    (global.set $out (i32.add (global.get $out) (local.get $len))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  ;; one decimal: the value in tenths, rounded, then the last digit after the point (values of 0 or more)
  (func $put_one_decimal (param $x f64) (local $tenths i32)
    (local.set $tenths
      (i32.trunc_f64_u (f64.nearest (f64.mul (local.get $x) (f64.const 10)))))
    (call $put_int (i32.div_u (local.get $tenths) (i32.const 10)))
    (call $putc (i32.const 46))
    (call $put_int (i32.rem_u (local.get $tenths) (i32.const 10))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- CSV helpers ----
  ;; the end of the field that starts at $p: its ',' or line end
  (func $field_end (param $p i32) (result i32) (local $c i32)
    (loop $next
      (local.set $c (i32.load8_u (local.get $p)))
      (if (i32.and (i32.ne (local.get $c) (i32.const 44)) (i32.ne (local.get $c) (i32.const 10)))
        (then
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $next))))
    (local.get $p))

  ;; the start of the next line
  (func $next_line (param $p i32) (result i32)
    (loop $next
      (if (i32.ne (i32.load8_u (local.get $p)) (i32.const 10))
        (then
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $next))))
    (i32.add (local.get $p) (i32.const 1)))

  ;; a decimal number: all its digits as a whole number, divided by the power of ten of its decimals
  (func $parse_number (param $p i32) (param $end i32) (result f64)
    (local $n f64) (local $scale f64) (local $decimals i32) (local $c i32)
    (local.set $scale (f64.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $c (i32.load8_u (local.get $p)))
        (if (i32.eq (local.get $c) (i32.const 46))
          (then (local.set $decimals (i32.const 1)))
          (else
            (local.set $n
              (f64.add (f64.mul (local.get $n) (f64.const 10))
                (f64.convert_i32_u (i32.sub (local.get $c) (i32.const 48)))))
            (if (local.get $decimals)
              (then (local.set $scale (f64.mul (local.get $scale) (f64.const 10)))))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next)))
    (f64.div (local.get $n) (local.get $scale)))

  ;; 1 when the 10-character date at $a is later than the one at $b (ISO dates sort correctly as text)
  (func $later (param $a i32) (param $b i32) (result i32) (local $i i32) (local $ca i32) (local $cb i32)
    (loop $next
      (local.set $ca (i32.load8_u (i32.add (local.get $a) (local.get $i))))
      (local.set $cb (i32.load8_u (i32.add (local.get $b) (local.get $i))))
      (if (i32.ne (local.get $ca) (local.get $cb))
        (then (return (i32.gt_u (local.get $ca) (local.get $cb)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 10))))
    (i32.const 0))

  ;; one patient: goes through the visits, then prints the line
  (func $aggregate (param $id i32) (param $name i32) (param $name_len i32)
    (local $p i32) (local $end i32) (local $max_date i32) (local $sum f64) (local $scores i32)
    (local.set $p (call $next_line (i32.const 2048)))
    (block $done
      (loop $visit
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (local.set $end (call $field_end (local.get $p)))
        (if (i32.eq (local.get $id) (i32.trunc_f64_u (call $parse_number (local.get $p) (local.get $end))))
          (then
            ;; the date, which may be empty
            (local.set $p (i32.add (local.get $end) (i32.const 1)))
            (local.set $end (call $field_end (local.get $p)))
            (if (i32.ne (local.get $p) (local.get $end))
              (then
                (if (i32.eqz (local.get $max_date))
                  (then (local.set $max_date (local.get $p)))
                  (else
                    (if (call $later (local.get $p) (local.get $max_date))
                      (then (local.set $max_date (local.get $p))))))))
            ;; the score, which may be empty
            (local.set $p (i32.add (local.get $end) (i32.const 1)))
            (local.set $end (call $field_end (local.get $p)))
            (if (i32.ne (local.get $p) (local.get $end))
              (then
                (local.set $sum (f64.add (local.get $sum) (call $parse_number (local.get $p) (local.get $end))))
                (local.set $scores (i32.add (local.get $scores) (i32.const 1)))))))
        (local.set $p (call $next_line (local.get $p)))
        (br $visit)))
    (call $put_str (i32.const 512) (i32.const 12))
    (call $put_int (local.get $id))
    (call $put_str (i32.const 528) (i32.const 13))
    (call $put_str (local.get $name) (local.get $name_len))
    (call $put_str (i32.const 544) (i32.const 18))
    (if (local.get $max_date)
      (then (call $put_str (local.get $max_date) (i32.const 10)))
      (else (call $put_str (i32.const 608) (i32.const 4))))
    (call $put_str (i32.const 576) (i32.const 13))
    (call $put_one_decimal (local.get $sum))
    (call $put_str (i32.const 592) (i32.const 14))
    (if (local.get $scores)
      (then (call $put_one_decimal (f64.div (local.get $sum) (f64.convert_i32_u (local.get $scores)))))
      (else (call $put_str (i32.const 612) (i32.const 3))))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $p i32) (local $end i32) (local $id i32)
    (local.set $p (call $next_line (i32.const 1024)))
    (block $done
      (loop $patient
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (local.set $end (call $field_end (local.get $p)))
        (local.set $id (i32.trunc_f64_u (call $parse_number (local.get $p) (local.get $end))))
        (local.set $p (i32.add (local.get $end) (i32.const 1)))
        (local.set $end (call $field_end (local.get $p)))
        (call $aggregate (local.get $id) (local.get $p) (i32.sub (local.get $end) (local.get $p)))
        (local.set $p (call $next_line (local.get $p)))
        (br $patient)))
    (call $flush)))
