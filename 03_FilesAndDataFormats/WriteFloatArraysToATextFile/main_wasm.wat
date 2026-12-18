;; Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: works in work_wasm/ on the preopened folder (fd 3, --dir .) (D82); there is no printf, so $fmt_g builds C's %g from integer digits; removal retries (Windows can briefly hold a deleted file).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory"
    (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory"
    (func $path_remove_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_filestat_get"
    (func $path_filestat_get (param i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 count, 16..19 opened fd, 2048.. paths, 4096.. digit buffer,
  ;; 8192.. file text being built, 16384.. file text read back
  (data (i32.const 2048) "work_wasm")                       ;; 9 bytes
  (data (i32.const 2064) "work_wasm/sqrt.dat")              ;; 18 bytes

  ;; output cursor into the text being built
  (global $pos (mut i32) (i32.const 8192))

  (func $emit (param $c i32)
    (i32.store8 (global.get $pos) (local.get $c))
    (global.set $pos (i32.add (global.get $pos) (i32.const 1))))

  ;; copy digits D[from..to) to the output
  (func $emit_digits (param $from i32) (param $to i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $from) (local.get $to)))
        (call $emit (i32.load8_u (i32.add (i32.const 4096) (local.get $from))))
        (local.set $from (i32.add (local.get $from) (i32.const 1)))
        (br $next))))

  ;; C's %.{prec}g of v: prec significant digits, trailing zeros dropped,
  ;; exponent form below 1e-4 or from 10^prec
  (func $fmt_g (param $v f64) (param $prec i32)
    (local $m f64) (local $exp i32) (local $scale f64) (local $digits i64)
    (local $k i32) (local $n i32) (local $a i32)
    (local.set $m (local.get $v))
    (block $b1
      (loop $l1
        (br_if $b1 (f64.lt (local.get $m) (f64.const 10)))
        (local.set $m (f64.div (local.get $m) (f64.const 10)))
        (local.set $exp (i32.add (local.get $exp) (i32.const 1)))
        (br $l1)))
    (block $b2
      (loop $l2
        (br_if $b2 (f64.ge (local.get $m) (f64.const 1)))
        (local.set $m (f64.mul (local.get $m) (f64.const 10)))
        (local.set $exp (i32.sub (local.get $exp) (i32.const 1)))
        (br $l2)))
    ;; scale = 10^(prec-1)
    (local.set $scale (f64.const 1))
    (local.set $k (i32.const 1))
    (block $b3
      (loop $l3
        (br_if $b3 (i32.ge_s (local.get $k) (local.get $prec)))
        (local.set $scale (f64.mul (local.get $scale) (f64.const 10)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $l3)))
    (local.set $digits (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $m) (local.get $scale)))))
    (if (i64.ge_s (local.get $digits) (i64.trunc_f64_s (f64.mul (local.get $scale) (f64.const 10))))
      (then
        (local.set $digits (i64.div_u (local.get $digits) (i64.const 10)))
        (local.set $exp (i32.add (local.get $exp) (i32.const 1)))))
    ;; the prec digits, most significant first
    (local.set $k (local.get $prec))
    (block $b4
      (loop $l4
        (br_if $b4 (i32.le_s (local.get $k) (i32.const 0)))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (i32.store8 (i32.add (i32.const 4096) (local.get $k))
          (i32.wrap_i64 (i64.add (i64.const 48) (i64.rem_u (local.get $digits) (i64.const 10)))))
        (local.set $digits (i64.div_u (local.get $digits) (i64.const 10)))
        (br $l4)))
    ;; n = digits left after dropping trailing zeros
    (local.set $n (local.get $prec))
    (block $b5
      (loop $l5
        (br_if $b5 (i32.le_s (local.get $n) (i32.const 1)))
        (br_if $b5 (i32.ne (i32.load8_u (i32.add (i32.const 4096) (i32.sub (local.get $n) (i32.const 1)))) (i32.const 48)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $l5)))
    (if (i32.or (i32.lt_s (local.get $exp) (i32.const -4)) (i32.ge_s (local.get $exp) (local.get $prec)))
      (then
        ;; exponent form: d[.ddd]e+XX
        (call $emit_digits (i32.const 0) (i32.const 1))
        (if (i32.gt_s (local.get $n) (i32.const 1))
          (then
            (call $emit (i32.const 46))
            (call $emit_digits (i32.const 1) (local.get $n))))
        (call $emit (i32.const 101))
        (if (i32.lt_s (local.get $exp) (i32.const 0))
          (then (call $emit (i32.const 45)) (local.set $a (i32.sub (i32.const 0) (local.get $exp))))
          (else (call $emit (i32.const 43)) (local.set $a (local.get $exp))))
        (if (i32.ge_s (local.get $a) (i32.const 100))
          (then (call $emit (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $a) (i32.const 100)) (i32.const 10))))))
        (call $emit (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $a) (i32.const 10)) (i32.const 10))))
        (call $emit (i32.add (i32.const 48) (i32.rem_u (local.get $a) (i32.const 10)))))
      (else
        (if (i32.ge_s (local.get $exp) (i32.const 0))
          (then
            ;; whole part: exp+1 digits, then the fraction if any digits remain
            (call $emit_digits (i32.const 0) (i32.add (local.get $exp) (i32.const 1)))
            (if (i32.gt_s (local.get $n) (i32.add (local.get $exp) (i32.const 1)))
              (then
                (call $emit (i32.const 46))
                (call $emit_digits (i32.add (local.get $exp) (i32.const 1)) (local.get $n)))))
          (else
            ;; 0.000ddd
            (call $emit (i32.const 48))
            (call $emit (i32.const 46))
            (local.set $k (i32.add (local.get $exp) (i32.const 1)))
            (block $b6
              (loop $l6
                (br_if $b6 (i32.ge_s (local.get $k) (i32.const 0)))
                (call $emit (i32.const 48))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $l6)))
            (call $emit_digits (i32.const 0) (local.get $n)))))))

  ;; one line of the file: x with 3 digits, a tab, sqrt(x) with 5 digits
  (func $line (param $x f64)
    (call $fmt_g (local.get $x) (i32.const 3))
    (call $emit (i32.const 9))
    (call $fmt_g (f64.sqrt (local.get $x)) (i32.const 5))
    (call $emit (i32.const 10)))

  ;; sleep 20 ms with one relative clock subscription (poll_oneoff); subscription at 3000, events at 3100
  (func $sleep20ms
    (i64.store (i32.const 3000) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 3008) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 3016) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 3024) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 3032) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 3040) (i32.const 0))        ;; relative
    (drop (call $poll_oneoff (i32.const 3000) (i32.const 3100) (i32.const 1) (i32.const 3200))))

  ;; Windows can briefly hold a deleted file, so removal retries (up to 50 times, 20 ms apart)
  (func $remove_work (local $i i32)
    (block $done
      (loop $again
        (drop (call $path_unlink_file (i32.const 3) (i32.const 2064) (i32.const 18)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
        ;; the folder is gone when path_filestat_get fails
        (br_if $done (i32.ne (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 9) (i32.const 3300)) (i32.const 0)))
        (call $sleep20ms)
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $again (i32.lt_u (local.get $i) (i32.const 50))))))

  (func $main (export "_start") (local $len i32) (local $fd i32)
    (call $remove_work)
    (drop (call $path_create_directory (i32.const 3) (i32.const 2048) (i32.const 9)))

    ;; x = {1, 2, 3, 1e11}; y = sqrt(x) is taken in $line
    (call $line (f64.const 1))
    (call $line (f64.const 2))
    (call $line (f64.const 3))
    (call $line (f64.const 1e11))
    (local.set $len (i32.sub (global.get $pos) (i32.const 8192)))

    ;; write the file: oflags CREAT|TRUNC = 1|8 = 9, rights fd_write = 64
    (if (i32.eqz (call $path_open (i32.const 3) (i32.const 0) (i32.const 2064) (i32.const 18)
                       (i32.const 9) (i64.const 64) (i64.const 0) (i32.const 0) (i32.const 16)))
      (then
        (local.set $fd (i32.load (i32.const 16)))
        (i32.store (i32.const 0) (i32.const 8192))
        (i32.store (i32.const 4) (local.get $len))
        (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (drop (call $fd_close (local.get $fd)))))

    ;; check: read the file back (rights fd_read = 2) and print it
    (if (i32.eqz (call $path_open (i32.const 3) (i32.const 0) (i32.const 2064) (i32.const 18)
                       (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 16)))
      (then
        (local.set $fd (i32.load (i32.const 16)))
        (i32.store (i32.const 0) (i32.const 16384))
        (i32.store (i32.const 4) (i32.const 1024))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (drop (call $fd_close (local.get $fd)))
        (i32.store (i32.const 4) (i32.load (i32.const 8)))
        (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))

    (call $remove_work))
)
