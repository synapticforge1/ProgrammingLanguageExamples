;; Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/mlijobs.txt from the preopened directory ".":
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 count result   12..15 opened fd
  ;;   256 "rsc/mlijobs.txt" (15)   288 heading text (36)   336 " at the following times:\n" (25)
  ;;   4096..16383 output buffer
  ;;   16384..65535 max_times: (start, length) pairs of timestamps inside the file text, 8 bytes each
  ;;   65536..  the file text (467780 bytes; 10 pages hold up to 589824)
  (memory (export "memory") 10)
  (data (i32.const 256) "rsc/mlijobs.txt")
  (data (i32.const 288) "Maximum simultaneous license use is ")
  (data (i32.const 336) " at the following times:\n")
  (global $out (mut i32) (i32.const 4096))
  (global $times i32 (i32.const 16384))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $put_int (param $n i32)
    (if (i32.lt_s (local.get $n) (i32.const 0))
      (then (call $putc (i32.const 45)) (local.set $n (i32.sub (i32.const 0) (local.get $n)))))
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
      (i32.or (i32.eq (local.get $c) (i32.const 9)) (i32.eq (local.get $c) (i32.const 13)))))

  ;; "OUT" in job: 1 when the line [s, e) contains "OUT"
  (func $has_out (param $s i32) (param $e i32) (result i32)
    (block $no
      (loop $scan
        (br_if $no (i32.gt_u (i32.add (local.get $s) (i32.const 3)) (local.get $e)))
        (if (i32.and
              (i32.eq (i32.load8_u (local.get $s)) (i32.const 79))                               ;; O
              (i32.and
                (i32.eq (i32.load8_u (i32.add (local.get $s) (i32.const 1))) (i32.const 85))     ;; U
                (i32.eq (i32.load8_u (i32.add (local.get $s) (i32.const 2))) (i32.const 84))))   ;; T
          (then (return (i32.const 1))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $scan)))
    (i32.const 0))

  ;; job.split()[3]: stores the fourth whitespace-separated field of [s, e) at max_times entry $k
  (func $field3 (param $s i32) (param $e i32) (param $k i32)
    (local $f i32) (local $start i32)
    (local.set $f (i32.const 0))
    (loop $fields
      ;; skip whitespace
      (block $ws_done
        (loop $ws
          (br_if $ws_done (i32.ge_u (local.get $s) (local.get $e)))
          (br_if $ws_done (i32.eqz (call $is_space (i32.load8_u (local.get $s)))))
          (local.set $s (i32.add (local.get $s) (i32.const 1)))
          (br $ws)))
      (local.set $start (local.get $s))
      ;; take the field
      (block $word_done
        (loop $word
          (br_if $word_done (i32.ge_u (local.get $s) (local.get $e)))
          (br_if $word_done (call $is_space (i32.load8_u (local.get $s))))
          (local.set $s (i32.add (local.get $s) (i32.const 1)))
          (br $word)))
      (if (i32.eq (local.get $f) (i32.const 3))
        (then
          (i32.store (i32.add (global.get $times) (i32.shl (local.get $k) (i32.const 3))) (local.get $start))
          (i32.store (i32.add (global.get $times) (i32.add (i32.shl (local.get $k) (i32.const 3)) (i32.const 4)))
                     (i32.sub (local.get $s) (local.get $start)))
          (return)))
      (local.set $f (i32.add (local.get $f) (i32.const 1)))
      (br $fields)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $end i32) (local $ls i32)
    (local $out i32) (local $max_out i32) (local $count i32) (local $k i32)
    ;; open rsc/mlijobs.txt relative to preopened fd 3 and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 15) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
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

    ;; out, max_out, max_times = 0, -1, []
    (local.set $out (i32.const 0))
    (local.set $max_out (i32.const -1))
    (local.set $count (i32.const 0))
    (local.set $p (global.get $text))
    (local.set $end (i32.add (global.get $text) (global.get $tlen)))
    (block $done
      (loop $line
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $ls (local.get $p))
        (block $eol
          (loop $find
            (br_if $eol (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $eol (i32.eq (i32.load8_u (local.get $p)) (i32.const 10)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $find)))
        ;; out += 1 if "OUT" in job else -1
        (local.set $out (i32.add (local.get $out)
          (select (i32.const 1) (i32.const -1) (call $has_out (local.get $ls) (local.get $p)))))
        (if (i32.gt_s (local.get $out) (local.get $max_out))
          (then (local.set $max_out (local.get $out)) (local.set $count (i32.const 0))))
        (if (i32.eq (local.get $out) (local.get $max_out))
          (then
            (call $field3 (local.get $ls) (local.get $p) (local.get $count))
            (local.set $count (i32.add (local.get $count) (i32.const 1)))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $line)))

    (call $put_str (i32.const 288) (i32.const 36))
    (call $put_int (local.get $max_out))
    (call $put_str (i32.const 336) (i32.const 25))
    (local.set $k (i32.const 0))
    (block $printed
      (loop $each
        (br_if $printed (i32.ge_u (local.get $k) (local.get $count)))
        (call $putc (i32.const 32))
        (call $putc (i32.const 32))
        (call $put_str
          (i32.load (i32.add (global.get $times) (i32.shl (local.get $k) (i32.const 3))))
          (i32.load (i32.add (global.get $times) (i32.add (i32.shl (local.get $k) (i32.const 3)) (i32.const 4)))))
        (call $putc (i32.const 10))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $each)))
    (call $flush))
)
