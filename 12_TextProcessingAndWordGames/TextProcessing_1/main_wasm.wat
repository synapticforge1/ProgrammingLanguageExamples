;; Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for file input and output. Values are parsed as thousandths and converted to f64
;; (exactly what a decimal parser gives); the 3-decimal output is rounded exactly from the f64 bits, ties to even.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 40)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write/fd_read   8..11  result       12..15 opened fd
  ;;   64..127  scratch for number text      2048.. string constants
  ;;   4096..4351 field pointers (64 x i32)  4352..4607 field lengths (64 x i32)
  ;;   65536..  file contents (about 1.16 MB)
  ;;   1572864.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 1572864))
  (data (i32.const 2048) "\72\73\63\2f\72\65\61\64\69\6e\67\73\2e\74\78\74") ;; "rsc/readings.txt"
  (data (i32.const 2064) "\4c\69\6e\65\3a\20\20") ;; "Line:  "
  (data (i32.const 2080) "\20\20\52\65\6a\65\63\74\3a\20") ;; "  Reject: "
  (data (i32.const 2096) "\20\20\41\63\63\65\70\74\3a\20") ;; "  Accept: "
  (data (i32.const 2112) "\20\20\4c\69\6e\65\5f\74\6f\74\3a\20") ;; "  Line_tot: "
  (data (i32.const 2128) "\20\20\4c\69\6e\65\5f\61\76\67\3a\20") ;; "  Line_avg: "
  (data (i32.const 2144) "\20\64\6f\65\73\20\6e\6f\74\20\68\61\76\65\20\34\39\20\66\69\65\6c\64\73\20\61\6e\64\20\68\61\73\20\62\65\65\6e\20\69\67\6e\6f\72\65\64\0a") ;; " does not have 49 fields and has been ignored"
  (data (i32.const 2192) "\0a\46\69\6c\65\20\20\20\20\20\3d\20\72\65\61\64\69\6e\67\73\2e\74\78\74\0a\54\6f\74\61\6c\20\20\20\20\3d\20") ;; "\nFile     = readings.txt\nTotal    = "
  (data (i32.const 2240) "\52\65\61\64\69\6e\67\73\20\3d\20") ;; "Readings = "
  (data (i32.const 2256) "\41\76\65\72\61\67\65\20\20\3d\20") ;; "Average  = "
  (data (i32.const 2272) "\0a\4d\61\78\69\6d\75\6d\20\72\75\6e\20\6f\66\20") ;; "\nMaximum run of "
  (data (i32.const 2288) "\20\63\6f\6e\73\65\63\75\74\69\76\65\20\66\61\6c\73\65\20\72\65\61\64\69\6e\67\73\0a\65\6e\64\73\20\61\74\20\6c\69\6e\65\20\73\74\61\72\74\69\6e\67\20\77\69\74\68\20\64\61\74\65\3a\20") ;; " consecutive false readings\nends at line starting with date: "

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 96))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 96)))))

  ;; a number below 100, right-aligned in 2 columns
  (func $put_int2 (param $v i32)
    (if (i32.lt_u (local.get $v) (i32.const 10)) (then (call $putc (i32.const 32))))
    (call $put_int (local.get $v)))

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1572864))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1572864)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1572864)))

  ;; x (>= 0) in thousandths, rounded exactly from its binary value, ties to even
  (func $f3q (param $x f64) (result i64)
    (local $bits i64) (local $ex i64) (local $mant i64) (local $n i64) (local $s i64)
    (local $q i64) (local $r i64) (local $half i64)
    (local.set $bits (i64.reinterpret_f64 (local.get $x)))
    (local.set $ex (i64.and (i64.shr_u (local.get $bits) (i64.const 52)) (i64.const 2047)))
    (local.set $mant (i64.and (local.get $bits) (i64.const 4503599627370495)))
    (if (i64.ne (local.get $ex) (i64.const 0))
      (then (local.set $mant (i64.or (local.get $mant) (i64.const 4503599627370496)))))
    (local.set $s (select (i64.const 1074) (i64.sub (i64.const 1075) (local.get $ex))
                          (i64.eqz (local.get $ex))))
    (if (i64.ge_u (local.get $s) (i64.const 64)) (then (return (i64.const 0))))
    (local.set $n (i64.mul (local.get $mant) (i64.const 1000)))
    (local.set $q (i64.shr_u (local.get $n) (local.get $s)))
    (local.set $r (i64.sub (local.get $n) (i64.shl (local.get $q) (local.get $s))))
    (local.set $half (i64.shl (i64.const 1) (i64.sub (local.get $s) (i64.const 1))))
    (if (i32.or (i64.gt_u (local.get $r) (local.get $half))
                (i32.and (i64.eq (local.get $r) (local.get $half))
                         (i32.wrap_i64 (i64.and (local.get $q) (i64.const 1)))))
      (then (local.set $q (i64.add (local.get $q) (i64.const 1)))))
    (local.get $q))

  ;; x with 3 decimals padded to $width columns (right-aligned, or left-aligned when $left is 1)
  (func $put_f3 (param $x f64) (param $width i32) (param $left i32)
    (local $q i64) (local $p i32) (local $len i32) (local $i i32)
    (local.set $q (call $f3q (local.get $x)))
    (local.set $p (i32.const 96))
    ;; three fraction digits, the point, then the integer digits
    (local.set $i (i32.const 0))
    (loop $frac
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $q) (i64.const 10)))))
      (local.set $q (i64.div_u (local.get $q) (i64.const 10)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $frac (i32.lt_u (local.get $i) (i32.const 3))))
    (local.set $p (i32.sub (local.get $p) (i32.const 1)))
    (i32.store8 (local.get $p) (i32.const 46))
    (loop $int
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $q) (i64.const 10)))))
      (local.set $q (i64.div_u (local.get $q) (i64.const 10)))
      (br_if $int (i64.ne (local.get $q) (i64.const 0))))
    (local.set $len (i32.sub (i32.const 96) (local.get $p)))
    (if (i32.eqz (local.get $left))
      (then
        (loop $pad
          (if (i32.lt_u (local.get $len) (local.get $width))
            (then
              (call $putc (i32.const 32))
              (local.set $width (i32.sub (local.get $width) (i32.const 1)))
              (br $pad))))))
    (call $put_str (local.get $p) (local.get $len))
    (if (local.get $left)
      (then
        (loop $padr
          (if (i32.lt_u (local.get $len) (local.get $width))
            (then
              (call $putc (i32.const 32))
              (local.set $len (i32.add (local.get $len) (i32.const 1)))
              (br $padr)))))))

  ;; decimal text "ddd.ddd" (or fewer decimals) as thousandths
  (func $parse_milli (param $ptr i32) (param $len i32) (result i64)
    (local $v i64) (local $c i32) (local $k i32) (local $seen i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (local.set $c (i32.load8_u (local.get $ptr)))
        (if (i32.eq (local.get $c) (i32.const 46))
          (then (local.set $seen (i32.const 1)))
          (else
            (local.set $v (i64.add (i64.mul (local.get $v) (i64.const 10))
                                   (i64.extend_i32_u (i32.sub (local.get $c) (i32.const 48)))))
            (if (local.get $seen) (then (local.set $k (i32.add (local.get $k) (i32.const 1)))))))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next)))
    (loop $scale
      (if (i32.lt_u (local.get $k) (i32.const 3))
        (then
          (local.set $v (i64.mul (local.get $v) (i64.const 10)))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $scale))))
    (local.get $v))

  ;; integer text with an optional leading '-'
  (func $parse_int (param $ptr i32) (param $len i32) (result i32)
    (local $v i32) (local $neg i32)
    (if (i32.eq (i32.load8_u (local.get $ptr)) (i32.const 45))
      (then
        (local.set $neg (i32.const 1))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10))
                               (i32.sub (i32.load8_u (local.get $ptr)) (i32.const 48))))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next)))
    (select (i32.sub (i32.const 0) (local.get $v)) (local.get $v) (local.get $neg)))

  ;; read the whole file into memory at 65536; returns the byte count or -1 on error
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 16)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 65536) (local.get $total)))
      (i32.store (i32.const 4) (i32.const 65536))
      (if (i32.ne (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)) (i32.const 0))
        (then (return (i32.const -1))))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.gt_u (local.get $n) (i32.const 0))))
    (local.get $total))

  (func (export "_start")
    (local $end i32) (local $pos i32) (local $nf i32) (local $c i32) (local $i i32) (local $inword i32)
    (local $date_p i32) (local $date_l i32) (local $fin_p i32) (local $fin_l i32)
    (local $accept i32) (local $total f64) (local $grand f64) (local $readings i32)
    (local $run i32) (local $max_run i32) (local $avg f64)
    (local.set $max_run (i32.const -1))
    (local.set $end (call $read_file))
    (if (i32.lt_s (local.get $end) (i32.const 0)) (then (return)))
    (local.set $end (i32.add (local.get $end) (i32.const 65536)))
    (local.set $pos (i32.const 65536))
    (block $eof
      (loop $line
        (br_if $eof (i32.ge_u (local.get $pos) (local.get $end)))
        ;; split one line into whitespace separated fields
        (local.set $nf (i32.const 0))
        (local.set $inword (i32.const 0))
        (block $eol
          (loop $chars
            (br_if $eol (i32.ge_u (local.get $pos) (local.get $end)))
            (local.set $c (i32.load8_u (local.get $pos)))
            (br_if $eol (i32.eq (local.get $c) (i32.const 10)))
            (if (i32.le_u (local.get $c) (i32.const 32))
              (then (local.set $inword (i32.const 0)))
              (else
                (if (i32.eqz (local.get $inword))
                  (then
                    (local.set $inword (i32.const 1))
                    (if (i32.lt_u (local.get $nf) (i32.const 64))
                      (then
                        (i32.store (i32.add (i32.const 4096) (i32.shl (local.get $nf) (i32.const 2))) (local.get $pos))
                        (i32.store (i32.add (i32.const 4352) (i32.shl (local.get $nf) (i32.const 2))) (i32.const 0))))
                    (local.set $nf (i32.add (local.get $nf) (i32.const 1)))))
                (if (i32.le_u (local.get $nf) (i32.const 64))
                  (then
                    (i32.store
                      (i32.add (i32.const 4352) (i32.shl (i32.sub (local.get $nf) (i32.const 1)) (i32.const 2)))
                      (i32.add (i32.load (i32.add (i32.const 4352) (i32.shl (i32.sub (local.get $nf) (i32.const 1)) (i32.const 2))))
                               (i32.const 1)))))))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $chars)))
        (local.set $pos (i32.add (local.get $pos) (i32.const 1)))   ;; the newline
        (if (i32.gt_u (local.get $nf) (i32.const 0))
          (then
            (local.set $date_p (i32.load (i32.const 4096)))
            (local.set $date_l (i32.load (i32.const 4352)))
            (if (i32.eq (local.get $nf) (i32.const 49))
              (then
                (local.set $accept (i32.const 0))
                (local.set $total (f64.const 0))
                (local.set $i (i32.const 1))
                (loop $pairs
                  (if (i32.ge_s
                        (call $parse_int
                          (i32.load (i32.add (i32.const 4096) (i32.shl (i32.add (local.get $i) (i32.const 1)) (i32.const 2))))
                          (i32.load (i32.add (i32.const 4352) (i32.shl (i32.add (local.get $i) (i32.const 1)) (i32.const 2)))))
                        (i32.const 1))
                    (then
                      (local.set $accept (i32.add (local.get $accept) (i32.const 1)))
                      (local.set $total
                        (f64.add (local.get $total)
                          (f64.div
                            (f64.convert_i64_s
                              (call $parse_milli
                                (i32.load (i32.add (i32.const 4096) (i32.shl (local.get $i) (i32.const 2))))
                                (i32.load (i32.add (i32.const 4352) (i32.shl (local.get $i) (i32.const 2))))))
                            (f64.const 1000))))
                      (if (i32.gt_s (local.get $run) (local.get $max_run))
                        (then
                          (local.set $max_run (local.get $run))
                          (local.set $fin_p (local.get $date_p))
                          (local.set $fin_l (local.get $date_l))))
                      (local.set $run (i32.const 0)))
                    (else (local.set $run (i32.add (local.get $run) (i32.const 1)))))
                  (local.set $i (i32.add (local.get $i) (i32.const 2)))
                  (br_if $pairs (i32.lt_u (local.get $i) (i32.const 49))))
                (local.set $grand (f64.add (local.get $grand) (local.get $total)))
                (local.set $readings (i32.add (local.get $readings) (local.get $accept)))
                (local.set $avg (f64.const 0))
                (if (i32.gt_u (local.get $accept) (i32.const 0))
                  (then (local.set $avg (f64.div (local.get $total) (f64.convert_i32_u (local.get $accept))))))
                (call $put_str (i32.const 2064) (i32.const 7))
                (call $put_str (local.get $date_p) (local.get $date_l))
                (call $put_str (i32.const 2080) (i32.const 10))
                (call $put_int2 (i32.sub (i32.const 24) (local.get $accept)))
                (call $put_str (i32.const 2096) (i32.const 10))
                (call $put_int2 (local.get $accept))
                (call $put_str (i32.const 2112) (i32.const 12))
                (call $put_f3 (local.get $total) (i32.const 7) (i32.const 0))
                (call $put_str (i32.const 2128) (i32.const 12))
                (call $put_f3 (local.get $avg) (i32.const 7) (i32.const 0))
                (call $putc (i32.const 10)))
              (else
                (call $put_str (i32.const 2064) (i32.const 7))
                (call $put_str (local.get $date_p) (local.get $date_l))
                (call $put_str (i32.const 2144) (i32.const 46))))))
        (br $line)))
    (if (i32.gt_s (local.get $run) (local.get $max_run))
      (then
        (local.set $max_run (local.get $run))
        (local.set $fin_p (local.get $date_p))
        (local.set $fin_l (local.get $date_l))))
    (local.set $avg (f64.const 0))
    (if (i32.gt_u (local.get $readings) (i32.const 0))
      (then (local.set $avg (f64.div (local.get $grand) (f64.convert_i32_u (local.get $readings))))))
    (call $put_str (i32.const 2192) (i32.const 36))
    (call $put_f3 (local.get $grand) (i32.const 7) (i32.const 0))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2240) (i32.const 11))
    (call $put_int (local.get $readings))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2256) (i32.const 11))
    (call $put_f3 (local.get $avg) (i32.const 7) (i32.const 1))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2272) (i32.const 16))
    (call $put_int (local.get $max_run))
    (call $put_str (i32.const 2288) (i32.const 61))
    (call $put_str (local.get $fin_p) (local.get $fin_l))
    (call $putc (i32.const 10))
    (call $flush)))
