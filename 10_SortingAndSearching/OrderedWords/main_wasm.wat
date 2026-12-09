;; Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 8)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024..  data   2048.. string constants
  ;;   8192..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  ;; The dictionary is read through the WASI preopened directory (fd 3 = ".", granted by wasmtime --dir .)
  ;;   65536.. file contents   4096.. result word pointers   6144.. result word lengths
  (data (i32.const 2048) "\72\73\63\2f\75\6e\69\78\64\69\63\74\2e\74\78\74") ;; "rsc/unixdict.txt"
  (data (i32.const 2064) "\45\72\72\6f\72\3a\20\43\6f\75\6c\64\20\6e\6f\74\20\66\69\6e\64\20\74\68\65\20\66\69\6c\65\20\61\74\20\72\73\63\2f\75\6e\69\78\64\69\63\74\2e\74\78\74\0a") ;; "Error: Could not find the file at rsc/unixdict.txt\n"

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; read whole file into memory at 65536; returns byte count or -1 on error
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

  (func $is_ordered (param $p i32) (param $n i32) (result i32) (local $i i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.gt_u (i32.load8_u (i32.add (local.get $p) (i32.sub (local.get $i) (i32.const 1))))
                      (i32.load8_u (i32.add (local.get $p) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  (func (export "_start")
    (local $size i32) (local $pos i32) (local $start i32) (local $len i32)
    (local $max i32) (local $cnt i32) (local $k i32)
    (local.set $size (call $read_file))
    (if (i32.lt_s (local.get $size) (i32.const 0))
      (then
        (call $put_str (i32.const 2064) (i32.const 51))
        (call $flush)
        (return)))
    (local.set $size (i32.add (local.get $size) (i32.const 65536)))   ;; end address
    (local.set $pos (i32.const 65536))
    (block $done
      (loop $next
        ;; skip whitespace (bytes <= 32)
        (block $skipped
          (loop $skip
            (br_if $skipped (i32.ge_u (local.get $pos) (local.get $size)))
            (br_if $skipped (i32.gt_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $skip)))
        (br_if $done (i32.ge_u (local.get $pos) (local.get $size)))
        (local.set $start (local.get $pos))
        (block $scanned
          (loop $scan
            (br_if $scanned (i32.ge_u (local.get $pos) (local.get $size)))
            (br_if $scanned (i32.le_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $scan)))
        (local.set $len (i32.sub (local.get $pos) (local.get $start)))
        (if (call $is_ordered (local.get $start) (local.get $len))
          (then
            (if (i32.gt_u (local.get $len) (local.get $max))
              (then (local.set $max (local.get $len)) (local.set $cnt (i32.const 0))))
            (if (i32.eq (local.get $len) (local.get $max))
              (then
                (i32.store (i32.add (i32.const 4096) (i32.shl (local.get $cnt) (i32.const 2))) (local.get $start))
                (i32.store (i32.add (i32.const 6144) (i32.shl (local.get $cnt) (i32.const 2))) (local.get $len))
                (local.set $cnt (i32.add (local.get $cnt) (i32.const 1)))))))
        (br $next)))
    (block $pdone
      (loop $pnext
        (br_if $pdone (i32.ge_u (local.get $k) (local.get $cnt)))
        (call $put_str (i32.load (i32.add (i32.const 4096) (i32.shl (local.get $k) (i32.const 2))))
                       (i32.load (i32.add (i32.const 6144) (i32.shl (local.get $k) (i32.const 2)))))
        (call $putc (i32.const 10))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $pnext)))
    (call $flush)))
