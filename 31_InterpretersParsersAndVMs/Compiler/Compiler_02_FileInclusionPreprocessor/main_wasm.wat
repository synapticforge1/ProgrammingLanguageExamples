;; Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/input.txt (no argument handling) from the preopened directory ".":
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
;; Syntax: include("file") with whitespace on both sides; one pass, no nested includes (hand-written scan). Text up to 64 KB.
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
  ;;   256 "rsc/input.txt" (13)   288 `include("` (9)   320 "Warning: unable to open an included file\n" (41)
  ;;   65536..131071 the input text   131072..196607 the text of one included file
  (memory (export "memory") 4)
  (data (i32.const 256) "rsc/input.txt")
  (data (i32.const 288) "include(\"")
  (data (i32.const 320) "Warning: unable to open an included file\n")
  (global $text i32 (i32.const 65536))
  (global $content i32 (i32.const 131072))

  ;; write n bytes at p to file descriptor fd
  (func $write (param $fd i32) (param $p i32) (param $n i32)
    (i32.store (i32.const 0) (local.get $p))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; read a whole file (path at p, length n, relative to preopened fd 3) to dest; returns its length or -1
  (func $read_file (param $p i32) (param $n i32) (param $dest i32) (result i32)
    (local $fd i32) (local $len i32) (local $got i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $p) (local.get $n) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (local.get $dest) (local.get $len)))
        (i32.store (i32.const 4) (i32.sub (i32.const 65536) (local.get $len)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $got (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $got)))
        (local.set $len (i32.add (local.get $len) (local.get $got)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $len))

  (func $is_space (param $c i32) (result i32)
    (i32.or
      (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
      (i32.or
        (i32.or (i32.eq (local.get $c) (i32.const 10)) (i32.eq (local.get $c) (i32.const 13)))
        (i32.or (i32.eq (local.get $c) (i32.const 11)) (i32.eq (local.get $c) (i32.const 12))))))

  ;; index (relative to the text) of the first `include("` at or after $from, or -1
  (func $find_key (param $from i32) (param $tlen i32) (result i32)
    (local $i i32) (local $m i32)
    (local.set $i (local.get $from))
    (block $none
      (loop $scan
        (br_if $none (i32.gt_s (i32.add (local.get $i) (i32.const 9)) (local.get $tlen)))
        (local.set $m (i32.const 0))
        (block $differs
          (loop $cmp
            (br_if $differs (i32.eq (local.get $m) (i32.const 9)))
            (br_if $differs
              (i32.ne
                (i32.load8_u (i32.add (global.get $text) (i32.add (local.get $i) (local.get $m))))
                (i32.load8_u (i32.add (i32.const 288) (local.get $m)))))
            (local.set $m (i32.add (local.get $m) (i32.const 1)))
            (br $cmp)))
        (if (i32.eq (local.get $m) (i32.const 9)) (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    (i32.const -1))

  ;; index (relative to the text) of the first double quote at or after $from, or -1
  (func $find_quote (param $from i32) (param $tlen i32) (result i32)
    (local $i i32)
    (local.set $i (local.get $from))
    (block $none
      (loop $scan
        (br_if $none (i32.ge_s (local.get $i) (local.get $tlen)))
        (if (i32.eq (i32.load8_u (i32.add (global.get $text) (local.get $i))) (i32.const 34))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    (i32.const -1))

  (func $main (export "_start")
    (local $tlen i32) (local $pos i32) (local $s i32) (local $idx i32) (local $j i32) (local $k i32)
    (local $n i32)
    (local.set $tlen (call $read_file (i32.const 256) (i32.const 13) (global.get $text)))
    (if (i32.lt_s (local.get $tlen) (i32.const 0)) (then (unreachable)))
    (local.set $pos (i32.const 0))
    (local.set $s (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.gt_s (local.get $s) (local.get $tlen)))
        (local.set $idx (call $find_key (local.get $s) (local.get $tlen)))
        (br_if $done (i32.lt_s (local.get $idx) (i32.const 0)))
        (local.set $s (i32.add (local.get $idx) (i32.const 1)))
        ;; the character before "include" must be whitespace
        (if (i32.eqz (call $is_space
              (i32.load8_u (i32.add (global.get $text) (i32.sub (local.get $idx) (i32.const 1))))))
          (then (br $next)))
        (local.set $j (i32.add (local.get $idx) (i32.const 9)))
        (local.set $k (call $find_quote (local.get $j) (local.get $tlen)))
        (br_if $done (i32.lt_s (local.get $k) (i32.const 0)))
        ;; need a non-empty name, then ")" and one whitespace character
        (if (i32.eq (local.get $k) (local.get $j)) (then (br $next)))
        (if (i32.ge_s (i32.add (local.get $k) (i32.const 2)) (local.get $tlen)) (then (br $next)))
        (if (i32.ne (i32.load8_u (i32.add (global.get $text) (i32.add (local.get $k) (i32.const 1))))
                    (i32.const 41))
          (then (br $next)))
        (if (i32.eqz (call $is_space
              (i32.load8_u (i32.add (global.get $text) (i32.add (local.get $k) (i32.const 2))))))
          (then (br $next)))
        ;; text before the include (its leading whitespace included)
        (call $write (i32.const 1) (i32.add (global.get $text) (local.get $pos)) (i32.sub (local.get $idx) (local.get $pos)))
        (local.set $n (call $read_file
          (i32.add (global.get $text) (local.get $j)) (i32.sub (local.get $k) (local.get $j)) (global.get $content)))
        (if (i32.lt_s (local.get $n) (i32.const 0))
          (then
            (call $write (i32.const 2) (i32.const 320) (i32.const 41))
            (call $write (i32.const 1) (i32.add (global.get $text) (local.get $idx))
                         (i32.sub (i32.add (local.get $k) (i32.const 3)) (local.get $idx))))
          (else
            (call $write (i32.const 1) (global.get $content) (local.get $n))
            (call $write (i32.const 1) (i32.add (global.get $text) (i32.add (local.get $k) (i32.const 2))) (i32.const 1))))
        (local.set $pos (i32.add (local.get $k) (i32.const 3)))
        (local.set $s (i32.add (local.get $pos) (i32.const 1)))
        (br $next)))
    (call $write (i32.const 1) (i32.add (global.get $text) (local.get $pos)) (i32.sub (local.get $tlen) (local.get $pos)))))
