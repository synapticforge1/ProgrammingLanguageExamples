;; Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/subleqCode.txt from the preopened directory ".":
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
;; The input instruction stores -1 (end of input): WASI is given no stdin here.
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
  ;;   256 "rsc/subleqCode.txt" (18)
  ;;   1024..4095 output buffer
  ;;   8192..16383 the numbers of the file as i32 (the first is the word count; the machine memory starts at the second)
  ;;   65536..  the file text (one page more is plenty for this file)
  (memory (export "memory") 2)
  (data (i32.const 256) "rsc/subleqCode.txt")
  (global $out (mut i32) (i32.const 1024))
  (global $words i32 (i32.const 8192))
  (global $text i32 (i32.const 65536))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $tlen i32) (local $p i32) (local $end i32)
    (local $c i32) (local $neg i32) (local $val i32) (local $count i32)
    (local $mem i32) (local $ip i32) (local $a i32) (local $b i32)
    ;; open rsc/subleqCode.txt relative to preopened fd 3 and read all of it
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 18) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $text) (local.get $tlen)))
        (i32.store (i32.const 4) (i32.sub (i32.const 65536) (local.get $tlen)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $tlen (i32.add (local.get $tlen) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    ;; parse the whitespace-separated decimal numbers into the words array
    (local.set $p (global.get $text))
    (local.set $end (i32.add (global.get $text) (local.get $tlen)))
    (block $parsed
      (loop $skip
        ;; skip whitespace
        (block $found
          (loop $ws
            (br_if $parsed (i32.ge_u (local.get $p) (local.get $end)))
            (br_if $found (i32.gt_u (i32.load8_u (local.get $p)) (i32.const 32)))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $ws)))
        (local.set $neg (i32.const 0))
        (local.set $val (i32.const 0))
        (if (i32.eq (i32.load8_u (local.get $p)) (i32.const 45))
          (then (local.set $neg (i32.const 1)) (local.set $p (i32.add (local.get $p) (i32.const 1)))))
        (block $digits_done
          (loop $digits
            (br_if $digits_done (i32.ge_u (local.get $p) (local.get $end)))
            (local.set $c (i32.load8_u (local.get $p)))
            (br_if $digits_done (i32.lt_u (local.get $c) (i32.const 48)))
            (br_if $digits_done (i32.gt_u (local.get $c) (i32.const 57)))
            (local.set $val (i32.add (i32.mul (local.get $val) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $digits)))
        (if (local.get $neg) (then (local.set $val (i32.sub (i32.const 0) (local.get $val)))))
        (i32.store (i32.add (global.get $words) (i32.shl (local.get $count) (i32.const 2))) (local.get $val))
        (local.set $count (i32.add (local.get $count) (i32.const 1)))
        (br $skip)))

    ;; run the machine: its memory starts after the count word
    (local.set $mem (i32.add (global.get $words) (i32.const 4)))
    (local.set $ip (i32.const 0))
    (block $halt
      (loop $step
        (br_if $halt (i32.lt_s (local.get $ip) (i32.const 0)))
        (local.set $a (i32.load (i32.add (local.get $mem) (i32.shl (local.get $ip) (i32.const 2)))))
        (local.set $b (i32.load (i32.add (local.get $mem) (i32.shl (i32.add (local.get $ip) (i32.const 1)) (i32.const 2)))))
        (if (i32.eq (local.get $a) (i32.const -1))
          (then
            ;; input: end of input
            (i32.store (i32.add (local.get $mem) (i32.shl (local.get $b) (i32.const 2))) (i32.const -1)))
          (else (if (i32.eq (local.get $b) (i32.const -1))
            (then
              ;; output the character at address a
              (call $putc (i32.load (i32.add (local.get $mem) (i32.shl (local.get $a) (i32.const 2))))))
            (else
              ;; mem[b] -= mem[a]; jump to c when the result is <= 0
              (local.set $val (i32.sub
                (i32.load (i32.add (local.get $mem) (i32.shl (local.get $b) (i32.const 2))))
                (i32.load (i32.add (local.get $mem) (i32.shl (local.get $a) (i32.const 2))))))
              (i32.store (i32.add (local.get $mem) (i32.shl (local.get $b) (i32.const 2))) (local.get $val))
              (if (i32.le_s (local.get $val) (i32.const 0))
                (then
                  (local.set $ip (i32.load (i32.add (local.get $mem) (i32.shl (i32.add (local.get $ip) (i32.const 2)) (i32.const 2)))))
                  (br $step)))))))
        (local.set $ip (i32.add (local.get $ip) (i32.const 3)))
        (br $step)))
    (call $flush))
)
