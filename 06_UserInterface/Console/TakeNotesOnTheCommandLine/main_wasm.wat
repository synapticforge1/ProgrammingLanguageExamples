;; Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads and appends notes.txt in the preopened directory "."; the time is UTC:
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm [note words]
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_sizes_get"
    (func $args_sizes_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "args_get"
    (func $args_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd   16..19 argc   20..23 argv buffer size   32..39 clock result
  ;;   256 "notes.txt" (9)
  ;;   512..767 argv pointers   768..4095 argv text
  ;;   4096..16383 output buffer
  ;;   65536..  the file text (10 pages hold up to 589824)
  (memory (export "memory") 10)
  (data (i32.const 256) "notes.txt")
  (global $out (mut i32) (i32.const 4096))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32)
    (loop $next
      (if (i32.ne (i32.load8_u (local.get $p)) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $next)))))

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $put2 (param $n i32)
    (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $n) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; Write bytes [p, p+n) to fd.
  (func $write (param $fd i32) (param $p i32) (param $n i32)
    (i32.store (i32.const 0) (local.get $p))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; Opens notes.txt: $oflags 0 to read, 1 (create) to append. Returns the fd, or -1.
  (func $open (param $oflags i32) (param $fdflags i32) (result i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 9) (local.get $oflags)
                           (i64.const 0x1fffffff) (i64.const 0) (local.get $fdflags) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const -1))))
    (i32.load (i32.const 12)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $i i32) (local $argc i32)
    (local $secs i64) (local $days i32) (local $rem i32) (local $z i32) (local $era i32) (local $doe i32)
    (local $yoe i32) (local $doy i32) (local $mp i32) (local $d i32) (local $m i32) (local $y i32)
    (drop (call $args_sizes_get (i32.const 16) (i32.const 20)))
    (drop (call $args_get (i32.const 512) (i32.const 768)))
    (local.set $argc (i32.load (i32.const 16)))
    (if (i32.eq (local.get $argc) (i32.const 1))
      (then
        ;; no arguments: show notes.txt when it exists
        (local.set $fd (call $open (i32.const 0) (i32.const 0)))
        (if (i32.ge_s (local.get $fd) (i32.const 0))
          (then
            (block $eof
              (loop $read
                (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $tlen)))
                (i32.store (i32.const 4) (i32.sub (i32.const 589824) (global.get $tlen)))
                (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
                (local.set $n (i32.load (i32.const 8)))
                (br_if $eof (i32.eqz (local.get $n)))
                (global.set $tlen (i32.add (global.get $tlen) (local.get $n)))
                (br $read)))
            (drop (call $fd_close (local.get $fd)))
            (call $write (i32.const 1) (global.get $text) (global.get $tlen))))
        (return)))

    ;; with arguments: append "<time>\n\t<words>\n"
    (drop (call $clock_time_get (i32.const 0) (i64.const 1000) (i32.const 32)))
    (local.set $secs (i64.div_u (i64.load (i32.const 32)) (i64.const 1000000000)))
    (local.set $days (i32.wrap_i64 (i64.div_u (local.get $secs) (i64.const 86400))))
    (local.set $rem (i32.wrap_i64 (i64.rem_u (local.get $secs) (i64.const 86400))))
    ;; days to civil date (after H. Hinnant)
    (local.set $z (i32.add (local.get $days) (i32.const 719468)))
    (local.set $era (i32.div_u (local.get $z) (i32.const 146097)))
    (local.set $doe (i32.sub (local.get $z) (i32.mul (local.get $era) (i32.const 146097))))
    (local.set $yoe (i32.div_u
      (i32.sub (i32.add (i32.sub (local.get $doe) (i32.div_u (local.get $doe) (i32.const 1460)))
                        (i32.div_u (local.get $doe) (i32.const 36524)))
               (i32.div_u (local.get $doe) (i32.const 146096)))
      (i32.const 365)))
    (local.set $doy (i32.sub (local.get $doe)
      (i32.sub (i32.add (i32.mul (i32.const 365) (local.get $yoe)) (i32.div_u (local.get $yoe) (i32.const 4)))
               (i32.div_u (local.get $yoe) (i32.const 100)))))
    (local.set $mp (i32.div_u (i32.add (i32.mul (i32.const 5) (local.get $doy)) (i32.const 2)) (i32.const 153)))
    (local.set $d (i32.add (i32.sub (local.get $doy)
      (i32.div_u (i32.add (i32.mul (i32.const 153) (local.get $mp)) (i32.const 2)) (i32.const 5))) (i32.const 1)))
    (local.set $m (select (i32.add (local.get $mp) (i32.const 3)) (i32.sub (local.get $mp) (i32.const 9))
                          (i32.lt_u (local.get $mp) (i32.const 10))))
    (local.set $y (i32.add (i32.add (local.get $yoe) (i32.mul (local.get $era) (i32.const 400)))
                           (i32.le_u (local.get $m) (i32.const 2))))
    (call $put_int (local.get $y)) (call $putc (i32.const 45))
    (call $put2 (local.get $m)) (call $putc (i32.const 45))
    (call $put2 (local.get $d)) (call $putc (i32.const 84))
    (call $put2 (i32.div_u (local.get $rem) (i32.const 3600))) (call $putc (i32.const 58))
    (call $put2 (i32.div_u (i32.rem_u (local.get $rem) (i32.const 3600)) (i32.const 60))) (call $putc (i32.const 58))
    (call $put2 (i32.rem_u (local.get $rem) (i32.const 60)))
    (call $putc (i32.const 10))
    (call $putc (i32.const 9))
    (local.set $i (i32.const 1))
    (block $done
      (loop $each
        (br_if $done (i32.ge_u (local.get $i) (local.get $argc)))
        (if (i32.gt_u (local.get $i) (i32.const 1)) (then (call $putc (i32.const 32))))
        (call $put_cstr (i32.load (i32.add (i32.const 512) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $each)))
    (call $putc (i32.const 10))
    (local.set $fd (call $open (i32.const 1) (i32.const 1)))
    (if (i32.ge_s (local.get $fd) (i32.const 0))
      (then
        (call $write (local.get $fd) (i32.const 4096) (i32.sub (global.get $out) (i32.const 4096)))
        (drop (call $fd_close (local.get $fd))))))
)
