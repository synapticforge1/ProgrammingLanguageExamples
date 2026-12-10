;; Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI. Run: wasmtime run --dir . main_wasm.wasm (after wat2wasm)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 8)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write/fd_read      8..11  bytes transferred   12..15  opened fd
  ;;   16..63   scratch for int->text           1024..1129  frequency table, 26 x i32
  ;;   2048..   file name                       8192..  output buffer (flushed once at the end)
  ;;   65536..  file contents (read through the preopened directory, fd 3 = ".")
  (global $out (mut i32) (i32.const 8192))
  (data (i32.const 2048) "rsc/unixdict.txt")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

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

  (func $main (export "_start") (local $len i32) (local $i i32) (local $ch i32) (local $slot i32)
    (local.set $len (call $read_file))
    (if (i32.lt_s (local.get $len) (i32.const 0))
      (then (return)))
    ;; the frequency table starts zeroed (fresh memory)
    (loop $scan
      (if (i32.lt_u (local.get $i) (local.get $len))
        (then
          (local.set $ch (i32.load8_u (i32.add (i32.const 65536) (local.get $i))))
          ;; fold upper case to lower case; "letters" means a to z
          (if (i32.and (i32.ge_u (local.get $ch) (i32.const 65)) (i32.le_u (local.get $ch) (i32.const 90)))
            (then (local.set $ch (i32.add (local.get $ch) (i32.const 32)))))
          (if (i32.and (i32.ge_u (local.get $ch) (i32.const 97)) (i32.le_u (local.get $ch) (i32.const 122)))
            (then
              (local.set $slot (i32.add (i32.const 1024)
                (i32.shl (i32.sub (local.get $ch) (i32.const 97)) (i32.const 2))))
              (i32.store (local.get $slot) (i32.add (i32.load (local.get $slot)) (i32.const 1)))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $scan))))
    (local.set $i (i32.const 0))
    (loop $show
      (if (i32.lt_u (local.get $i) (i32.const 26))
        (then
          (call $putc (i32.add (i32.const 97) (local.get $i)))
          (call $putc (i32.const 61)) ;; '='
          (call $put_int (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))
          (call $putc (i32.const 10)) ;; '\n'
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $show))))
    (call $flush))
)
