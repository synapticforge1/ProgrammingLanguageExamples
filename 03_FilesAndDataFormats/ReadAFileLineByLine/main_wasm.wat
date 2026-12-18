;; Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/input.txt from the preopened directory ".":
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
  ;;   256 "rsc/input.txt" (13)
  ;;   4096..16383 output buffer
  ;;   65536..  the file text (one page of 65536 more bytes is enough for this file)
  (memory (export "memory") 2)
  (data (i32.const 256) "rsc/input.txt")
  (global $out (mut i32) (i32.const 4096))
  (global $text i32 (i32.const 65536))
  (global $tlen (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; Python's str.strip() white space: space, \t \n \v \f \r
  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
            (i32.and (i32.ge_u (local.get $c) (i32.const 9)) (i32.le_u (local.get $c) (i32.const 13)))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $end i32) (local $s i32) (local $e i32)
    ;; open rsc/input.txt relative to preopened fd 3 and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 13) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 65536) (global.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $tlen (i32.add (global.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    ;; one line at a time: find the newline, strip both ends, print
    (local.set $p (global.get $text))
    (local.set $end (i32.add (global.get $text) (global.get $tlen)))
    (block $done
      (loop $line
        (br_if $done (i32.ge_u (local.get $p) (local.get $end)))
        (local.set $s (local.get $p))
        (block $eol
          (loop $find
            (br_if $eol (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $eol (i32.eq (i32.load8_u (local.get $p)) (i32.const 10)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $find)))
        (local.set $e (local.get $p))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        ;; strip leading
        (block $lead_done
          (loop $lead
            (br_if $lead_done (i32.ge_u (local.get $s) (local.get $e)))
            (br_if $lead_done (i32.eqz (call $is_space (i32.load8_u (local.get $s)))))
            (local.set $s (i32.add (local.get $s) (i32.const 1)))
            (br $lead)))
        ;; strip trailing
        (block $trail_done
          (loop $trail
            (br_if $trail_done (i32.le_u (local.get $e) (local.get $s)))
            (br_if $trail_done (i32.eqz (call $is_space (i32.load8_u (i32.sub (local.get $e) (i32.const 1))))))
            (local.set $e (i32.sub (local.get $e) (i32.const 1)))
            (br $trail)))
        ;; print [s, e) and a newline
        (block $out_done
          (loop $out
            (br_if $out_done (i32.ge_u (local.get $s) (local.get $e)))
            (call $putc (i32.load8_u (local.get $s)))
            (local.set $s (i32.add (local.get $s) (i32.const 1)))
            (br $out)))
        (call $putc (i32.const 10))
        (br $line)))
    (call $flush)))
