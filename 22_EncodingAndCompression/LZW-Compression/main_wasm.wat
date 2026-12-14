;; Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The dictionary is a table of (prefix code, last byte) pairs instead of strings: code c >= 256 stands for
;; string(prefix[c]) + last[c]. Codes below 256 are single bytes with prefix -1.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   128..   the input text (24 bytes)
  ;;   1024..   dictionary prefix (i32 each, 1024 entries)
  ;;   5120..   dictionary last byte (u8 each, 1024 entries)
  ;;   8192..   compressed codes (i32 each)       10240.. scratch for one expanded string
  ;;   12288..  decompressed text                 16384.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 16384))
  (global $dict_size (mut i32) (i32.const 256))
  (global $ncodes (mut i32) (i32.const 0))
  (global $text_len i32 (i32.const 24))

  (data (i32.const 128) "TOBEORNOTTOBEORTOBEORNOT")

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
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  ;; ---- dictionary ----
  (func $prefix_get (param $c i32) (result i32)
    (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $c) (i32.const 2)))))
  (func $last_get (param $c i32) (result i32)
    (i32.load8_u (i32.add (i32.const 5120) (local.get $c))))

  ;; Add the pair (prefix, last) as the next code.
  (func $dict_add (param $prefix i32) (param $last i32)
    (i32.store (i32.add (i32.const 1024) (i32.shl (global.get $dict_size) (i32.const 2))) (local.get $prefix))
    (i32.store8 (i32.add (i32.const 5120) (global.get $dict_size)) (local.get $last))
    (global.set $dict_size (i32.add (global.get $dict_size) (i32.const 1))))

  ;; The single-byte codes 0..255 (prefix -1) and the empty extension table.
  (func $dict_init (local $i i32)
    (global.set $dict_size (i32.const 0))
    (loop $fill
      (call $dict_add (i32.const -1) (local.get $i))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $fill (i32.lt_u (local.get $i) (i32.const 256)))))

  ;; Code of (prefix, last) among the codes >= 256, or -1.
  (func $find (param $prefix i32) (param $last i32) (result i32) (local $i i32)
    (local.set $i (i32.const 256))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $dict_size)))
        (if (i32.and
              (i32.eq (call $prefix_get (local.get $i)) (local.get $prefix))
              (i32.eq (call $last_get (local.get $i)) (local.get $last)))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  ;; ---- compress: the input text -> codes at 8192 ----
  (func $emit_code (param $code i32)
    (i32.store (i32.add (i32.const 8192) (i32.shl (global.get $ncodes) (i32.const 2))) (local.get $code))
    (global.set $ncodes (i32.add (global.get $ncodes) (i32.const 1))))

  (func $compress (local $i i32) (local $c i32) (local $w i32) (local $k i32)
    (call $dict_init)
    (local.set $w (i32.const -1)) ;; the empty string
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $text_len)))
        (local.set $c (i32.load8_u (i32.add (i32.const 128) (local.get $i))))
        (if (i32.eq (local.get $w) (i32.const -1))
          (then (local.set $w (local.get $c)))
          (else
            (local.set $k (call $find (local.get $w) (local.get $c)))
            (if (i32.ge_s (local.get $k) (i32.const 0))
              (then (local.set $w (local.get $k)))
              (else
                (call $emit_code (local.get $w))
                ;; Add wc to the dictionary.
                (call $dict_add (local.get $w) (local.get $c))
                (local.set $w (local.get $c))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    ;; Output the code for w.
    (if (i32.ne (local.get $w) (i32.const -1))
      (then (call $emit_code (local.get $w)))))

  ;; ---- decompress ----
  ;; Expand a code into the scratch buffer at 10240; returns its length.
  (func $expand (param $code i32) (result i32) (local $len i32) (local $i i32) (local $j i32) (local $t i32)
    (loop $walk
      (i32.store8 (i32.add (i32.const 10240) (local.get $len)) (call $last_get (local.get $code)))
      (local.set $len (i32.add (local.get $len) (i32.const 1)))
      (local.set $code (call $prefix_get (local.get $code)))
      (br_if $walk (i32.ne (local.get $code) (i32.const -1))))
    ;; The bytes came out last-to-first: reverse them in place.
    (local.set $j (i32.sub (local.get $len) (i32.const 1)))
    (block $done
      (loop $swap
        (br_if $done (i32.ge_s (local.get $i) (local.get $j)))
        (local.set $t (i32.load8_u (i32.add (i32.const 10240) (local.get $i))))
        (i32.store8 (i32.add (i32.const 10240) (local.get $i))
          (i32.load8_u (i32.add (i32.const 10240) (local.get $j))))
        (i32.store8 (i32.add (i32.const 10240) (local.get $j)) (local.get $t))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (local.set $j (i32.sub (local.get $j) (i32.const 1)))
        (br $swap)))
    (local.get $len))

  ;; Decompress the codes at 8192 into the text at 12288; returns its length.
  (func $decompress (result i32)
    (local $n i32) (local $j i32) (local $k i32) (local $w i32) (local $len i32) (local $fc i32) (local $m i32)
    (call $dict_init)
    (local.set $w (i32.load (i32.const 8192)))
    (local.set $len (call $expand (local.get $w)))
    (memory.copy (i32.const 12288) (i32.const 10240) (local.get $len))
    (local.set $n (local.get $len))
    (local.set $j (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $j) (global.get $ncodes)))
        (local.set $k (i32.load (i32.add (i32.const 8192) (i32.shl (local.get $j) (i32.const 2)))))
        ;; First byte of the entry: of k itself, or (k == dict_size) of w.
        (if (i32.lt_u (local.get $k) (global.get $dict_size))
          (then (drop (call $expand (local.get $k))))
          (else (drop (call $expand (local.get $w)))))
        (local.set $fc (i32.load8_u (i32.const 10240)))
        ;; Add w+entry[0] to the dictionary.
        (call $dict_add (local.get $w) (local.get $fc))
        (local.set $m (call $expand (local.get $k)))
        (memory.copy (i32.add (i32.const 12288) (local.get $n)) (i32.const 10240) (local.get $m))
        (local.set $n (i32.add (local.get $n) (local.get $m)))
        (local.set $w (local.get $k))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next)))
    (local.get $n))

  (func (export "_start") (local $i i32) (local $n i32)
    (call $compress)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $ncodes)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ', '
        (call $put_int (i32.load (i32.add (i32.const 8192) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10))
    (local.set $n (call $decompress))
    (local.set $i (i32.const 0))
    (block $end
      (loop $text
        (br_if $end (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (i32.const 12288) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $text)))
    (call $putc (i32.const 10))
    (call $flush)))
