;; Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/unixdict.txt through path_open on the preopened
;; directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 40)
  ;; Memory layout:
  ;;   0..7      iovec                  8..11  byte count result    12..15  opened fd
  ;;   64..89    the wheel letters count table (26 bytes, max count per letter)
  ;;   96..121   scratch count table for the current word
  ;;   128..     the path "rsc/unixdict.txt" (16 bytes)
  ;;   160..     the wheel "ndeokgelw" (9 bytes)
  ;;   4096..    output buffer (flushed once at the end)
  ;;   0x10000   the file text (up to 256 KB)
  ;;   0x50000   the found words, each as its start offset (i32) and length (i32)
  (global $out (mut i32) (i32.const 4096))
  (global $file i32 (i32.const 0x10000))
  (global $found i32 (i32.const 0x50000))

  (data (i32.const 128) "rsc/unixdict.txt")
  (data (i32.const 160) "ndeokgelw")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 48))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 48)))))

  ;; "Found " ... " words:\n"
  (func $put_ascii (param $s i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $s) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; ---- reading the file: returns its length ----
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 128) (i32.const 16) (i32.const 0)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 0))))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $more
        (i32.store (i32.const 0) (i32.add (global.get $file) (local.get $total)))
        (i32.store (i32.const 4) (i32.sub (i32.const 0x40000) (local.get $total)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $total (i32.add (local.get $total) (local.get $n)))
        (br $more)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $total))

  ;; does the word at [$s, $s+$len) fit the wheel and contain the central letter?
  (func $fits (param $s i32) (param $len i32) (result i32)
    (local $i i32) (local $c i32) (local $slot i32) (local $central i32)
    (local.set $central (i32.const 0))
    ;; clear the scratch counts (26 bytes at 96)
    (memory.fill (i32.const 96) (i32.const 0) (i32.const 26))
    (block $bad
      (loop $next
        (if (i32.ge_u (local.get $i) (local.get $len))
          (then (return (local.get $central))))
        (local.set $c (i32.sub (i32.load8_u (i32.add (local.get $s) (local.get $i))) (i32.const 97)))
        (br_if $bad (i32.ge_u (local.get $c) (i32.const 26)))
        (local.set $slot (i32.add (i32.const 96) (local.get $c)))
        (i32.store8 (local.get $slot) (i32.add (i32.load8_u (local.get $slot)) (i32.const 1)))
        (br_if $bad (i32.gt_u (i32.load8_u (local.get $slot))
                              (i32.load8_u (i32.add (i32.const 64) (local.get $c)))))
        (if (i32.eq (local.get $c) (i32.sub (i32.load8_u (i32.const 164)) (i32.const 97)))
          (then (local.set $central (i32.const 1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  (func (export "_start")
    (local $total i32) (local $i i32) (local $s i32) (local $len i32) (local $n i32) (local $k i32) (local $c i32)
    ;; the wheel's letter counts
    (block $counted
      (loop $count
        (br_if $counted (i32.ge_u (local.get $k) (i32.const 9)))
        (local.set $c (i32.add (i32.const 64)
          (i32.sub (i32.load8_u (i32.add (i32.const 160) (local.get $k))) (i32.const 97))))
        (i32.store8 (local.get $c) (i32.add (i32.load8_u (local.get $c)) (i32.const 1)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $count)))
    (local.set $total (call $read_file))
    ;; split on line ends (a trailing CR is dropped) and collect the words that fit
    (block $done
      (loop $scan
        (br_if $done (i32.gt_u (local.get $i) (local.get $total)))
        (if (i32.or (i32.eq (local.get $i) (local.get $total))
                    (i32.eq (i32.load8_u (i32.add (global.get $file) (local.get $i))) (i32.const 10)))
          (then
            (local.set $len (i32.sub (local.get $i) (local.get $s)))
            (if (i32.and (i32.gt_u (local.get $len) (i32.const 0))
                         (i32.eq (i32.load8_u (i32.add (global.get $file)
                                    (i32.sub (local.get $i) (i32.const 1)))) (i32.const 13)))
              (then (local.set $len (i32.sub (local.get $len) (i32.const 1)))))
            (if (i32.and (i32.ge_u (local.get $len) (i32.const 3)) (i32.le_u (local.get $len) (i32.const 9)))
              (then
                (if (call $fits (i32.add (global.get $file) (local.get $s)) (local.get $len))
                  (then
                    (i32.store (i32.add (global.get $found) (i32.shl (local.get $n) (i32.const 3)))
                      (local.get $s))
                    (i32.store (i32.add (global.get $found) (i32.add (i32.shl (local.get $n) (i32.const 3)) (i32.const 4)))
                      (local.get $len))
                    (local.set $n (i32.add (local.get $n) (i32.const 1)))))))
            (local.set $s (i32.add (local.get $i) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    ;; print the result
    (call $put_ascii (i32.const 192) (i32.const 6))
    (call $put_int (local.get $n))
    (call $put_ascii (i32.const 200) (i32.const 8))
    (local.set $k (i32.const 0))
    (block $end
      (loop $out
        (br_if $end (i32.ge_u (local.get $k) (local.get $n)))
        (call $put_ascii
          (i32.add (global.get $file) (i32.load (i32.add (global.get $found) (i32.shl (local.get $k) (i32.const 3)))))
          (i32.load (i32.add (global.get $found) (i32.add (i32.shl (local.get $k) (i32.const 3)) (i32.const 4)))))
        (call $putc (i32.const 10))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $out)))
    (call $flush))

  (data (i32.const 192) "Found ")
  (data (i32.const 200) " words:\0a"))
