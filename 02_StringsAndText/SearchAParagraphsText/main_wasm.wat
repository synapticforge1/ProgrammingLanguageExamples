;; Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/Traceback.txt from the preopened directory ".":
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
  ;;   256 "rsc/Traceback.txt" (17)   288 "SystemError" (11)
  ;;   320 "Traceback (most recent call last):" (34)   384 "----------------" (16)
  ;;   4096..16383 output buffer
  ;;   65536..  the file text (10 pages hold up to 589824 bytes)
  (memory (export "memory") 10)
  (data (i32.const 256) "rsc/Traceback.txt")
  (data (i32.const 288) "SystemError")
  (data (i32.const 320) "Traceback (most recent call last):")
  (data (i32.const 384) "----------------")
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; first address in [s, e) where the needle (n bytes at $needle) starts, or -1
  (func $find (param $s i32) (param $e i32) (param $needle i32) (param $n i32) (result i32)
    (local $j i32)
    (block $none
      (loop $scan
        (br_if $none (i32.gt_u (i32.add (local.get $s) (local.get $n)) (local.get $e)))
        (local.set $j (i32.const 0))
        (block $differs
          (loop $cmp
            (if (i32.ge_u (local.get $j) (local.get $n)) (then (return (local.get $s))))
            (br_if $differs
              (i32.ne (i32.load8_u (i32.add (local.get $s) (local.get $j)))
                      (i32.load8_u (i32.add (local.get $needle) (local.get $j)))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $cmp)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $scan)))
    (i32.const -1))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $r i32) (local $w i32) (local $b i32)
    (local $p i32) (local $pe i32) (local $end i32) (local $idx i32)
    ;; open rsc/Traceback.txt relative to preopened fd 3 and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 17) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (global.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 524288) (global.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (global.set $tlen (i32.add (global.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    ;; rawText = text.replace("\r\n", "\n"): compact the text in place
    (local.set $r (global.get $text))
    (local.set $w (global.get $text))
    (local.set $end (i32.add (global.get $text) (global.get $tlen)))
    (block $copied
      (loop $copy
        (br_if $copied (i32.ge_u (local.get $r) (local.get $end)))
        (local.set $b (i32.load8_u (local.get $r)))
        (if (i32.eqz (i32.and
                       (i32.eq (local.get $b) (i32.const 13))
                       (i32.and
                         (i32.lt_u (i32.add (local.get $r) (i32.const 1)) (local.get $end))
                         (i32.eq (i32.load8_u (i32.add (local.get $r) (i32.const 1))) (i32.const 10)))))
          (then
            (i32.store8 (local.get $w) (local.get $b))
            (local.set $w (i32.add (local.get $w) (i32.const 1)))))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $copy)))
    (local.set $end (local.get $w))

    ;; for p in rawText.split("\n\n")
    (local.set $p (global.get $text))
    (block $done
      (loop $para
        ;; $pe = start of the next "\n\n", or $end
        (local.set $pe (local.get $p))
        (block $found
          (loop $sep
            (if (i32.ge_u (i32.add (local.get $pe) (i32.const 1)) (local.get $end))
              (then (local.set $pe (local.get $end)) (br $found)))
            (br_if $found
              (i32.and
                (i32.eq (i32.load8_u (local.get $pe)) (i32.const 10))
                (i32.eq (i32.load8_u (i32.add (local.get $pe) (i32.const 1))) (i32.const 10))))
            (local.set $pe (i32.add (local.get $pe) (i32.const 1)))
            (br $sep)))
        ;; if "SystemError" in p and p.find("Traceback (most recent call last):") != -1
        (if (i32.ne (call $find (local.get $p) (local.get $pe) (i32.const 288) (i32.const 11)) (i32.const -1))
          (then
            (local.set $idx (call $find (local.get $p) (local.get $pe) (i32.const 320) (i32.const 34)))
            (if (i32.ne (local.get $idx) (i32.const -1))
              (then
                (call $put_str (local.get $idx) (i32.sub (local.get $pe) (local.get $idx)))
                (call $putc (i32.const 10))
                (call $put_str (i32.const 384) (i32.const 16))
                (call $putc (i32.const 10))))))
        (br_if $done (i32.ge_u (local.get $pe) (local.get $end)))
        (local.set $p (i32.add (local.get $pe) (i32.const 2)))
        (br $para)))
    (call $flush))
)
