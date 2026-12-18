;; Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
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
  ;;   256 "rsc/input.txt" (13)   288 "File 'input.txt' not found.\n" (28)
  ;;   320 "There are only " (15)   352 " lines in the file\n" (19)
  ;;   384 "The seventh line is empty\n" (26)   416 "The seventh line is : " (22)
  ;;   4096..16383 output buffer
  ;;   65536..  the file text (10 pages hold up to 589824 bytes)
  (memory (export "memory") 10)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 288) "File 'input.txt' not found.\n")
  (data (i32.const 320) "There are only ")
  (data (i32.const 352) " lines in the file\n")
  (data (i32.const 384) "The seventh line is empty\n")
  (data (i32.const 416) "The seventh line is : ")
  (global $out (mut i32) (i32.const 4096))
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
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; space, tab or carriage return
  (func $is_space (param $c i32) (result i32)
    (i32.or (i32.eq (local.get $c) (i32.const 32))
      (i32.or (i32.eq (local.get $c) (i32.const 9)) (i32.eq (local.get $c) (i32.const 13)))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $p i32) (local $end i32) (local $ls i32)
    (local $count i32) (local $s i32) (local $e i32)
    ;; open rsc/input.txt relative to preopened fd 3
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 13) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then
        (call $put_str (i32.const 288) (i32.const 28))
        (call $flush)
        (return)))
    (local.set $fd (i32.load (i32.const 12)))
    ;; read all of it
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

    ;; count lines as Python's readlines() does; remember the bounds of line 7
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
        (local.set $count (i32.add (local.get $count) (i32.const 1)))
        (if (i32.eq (local.get $count) (i32.const 7))
          (then (local.set $s (local.get $ls)) (local.set $e (local.get $p))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $line)))

    (if (i32.lt_u (local.get $count) (i32.const 7))
      (then
        (call $put_str (i32.const 320) (i32.const 15))
        (call $put_int (local.get $count))
        (call $put_str (i32.const 352) (i32.const 19))
        (call $flush)
        (return)))

    ;; strip the seventh line
    (block $ld
      (loop $lt
        (br_if $ld (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $ld (i32.eqz (call $is_space (i32.load8_u (local.get $s)))))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $lt)))
    (block $td
      (loop $tt
        (br_if $td (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $td (i32.eqz (call $is_space (i32.load8_u (i32.sub (local.get $e) (i32.const 1))))))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $tt)))

    (if (i32.eq (local.get $s) (local.get $e))
      (then (call $put_str (i32.const 384) (i32.const 26)))
      (else
        (call $put_str (i32.const 416) (i32.const 22))
        (call $put_str (local.get $s) (i32.sub (local.get $e) (local.get $s)))
        (call $putc (i32.const 10))))
    (call $flush)))
