;; Original example from this collection (not a Rosetta Code task): TranspositionCipher
;; Transliterated from main_py.py.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the message            1100.. padded copy
  ;;   1200..   ciphertext             1300.. decrypted text
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "MEETMEATTHEPARK")
  (data (i32.const 2000) "Key:       ")
  (data (i32.const 2020) "Original:  ")
  (data (i32.const 2040) "Encrypted: ")
  (data (i32.const 2060) "Decrypted: ")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  ;; Strip spaces from src, pad with 'X' to a full grid, read column by column into dst.
  ;; Returns the ciphertext length.
  (func $encrypt (param $key i32) (param $src i32) (param $len i32) (param $dst i32) (result i32)
    (local $n i32) (local $rows i32) (local $i i32) (local $c i32) (local $col i32) (local $row i32) (local $k i32)
    (local.set $i (i32.const 0))
    (block $strip_done
      (loop $strip
        (br_if $strip_done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (if (i32.ne (local.get $c) (i32.const 32))
          (then
            (i32.store8 (i32.add (i32.const 1100) (local.get $n)) (local.get $c))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $strip)))
    (local.set $rows (i32.div_u (i32.sub (i32.add (local.get $n) (local.get $key)) (i32.const 1)) (local.get $key)))
    (block $pad_done
      (loop $pad
        (br_if $pad_done (i32.ge_u (local.get $n) (i32.mul (local.get $rows) (local.get $key))))
        (i32.store8 (i32.add (i32.const 1100) (local.get $n)) (i32.const 88)) ;; 'X'
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $pad)))
    (local.set $col (i32.const 0))
    (block $cols_done
      (loop $cols
        (br_if $cols_done (i32.ge_u (local.get $col) (local.get $key)))
        (local.set $row (i32.const 0))
        (block $rows_done
          (loop $rws
            (br_if $rows_done (i32.ge_u (local.get $row) (local.get $rows)))
            (i32.store8 (i32.add (local.get $dst) (local.get $k))
              (i32.load8_u (i32.add (i32.const 1100)
                (i32.add (local.get $col) (i32.mul (local.get $row) (local.get $key))))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (local.set $row (i32.add (local.get $row) (i32.const 1)))
            (br $rws)))
        (local.set $col (i32.add (local.get $col) (i32.const 1)))
        (br $cols)))
    (local.get $n))

  ;; Fill the grid column by column from src, so dst holds the row-by-row text.
  (func $decrypt (param $key i32) (param $src i32) (param $len i32) (param $dst i32)
    (local $rows i32) (local $col i32) (local $row i32) (local $idx i32)
    (local.set $rows (i32.div_u (i32.sub (i32.add (local.get $len) (local.get $key)) (i32.const 1)) (local.get $key)))
    (local.set $col (i32.const 0))
    (block $cols_done
      (loop $cols
        (br_if $cols_done (i32.ge_u (local.get $col) (local.get $key)))
        (local.set $row (i32.const 0))
        (block $rows_done
          (loop $rws
            (br_if $rows_done (i32.ge_u (local.get $row) (local.get $rows)))
            (if (i32.lt_u (local.get $idx) (local.get $len))
              (then
                (i32.store8
                  (i32.add (local.get $dst)
                    (i32.add (local.get $col) (i32.mul (local.get $row) (local.get $key))))
                  (i32.load8_u (i32.add (local.get $src) (local.get $idx))))
                (local.set $idx (i32.add (local.get $idx) (i32.const 1)))))
            (local.set $row (i32.add (local.get $row) (i32.const 1)))
            (br $rws)))
        (local.set $col (i32.add (local.get $col) (i32.const 1)))
        (br $cols))))

  (func (export "_start")
    (local $n i32)
    (local.set $n (call $encrypt (i32.const 4) (i32.const 1024) (i32.const 15) (i32.const 1200)))
    (call $decrypt (i32.const 4) (i32.const 1200) (local.get $n) (i32.const 1300))

    (call $put_str (i32.const 2000) (i32.const 11))
    (call $put_int (i32.const 4))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2020) (i32.const 11))
    (call $put_str (i32.const 1024) (i32.const 15))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2040) (i32.const 11))
    (call $put_str (i32.const 1200) (local.get $n))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 2060) (i32.const 11))
    (call $put_str (i32.const 1300) (local.get $n))
    (call $putc (i32.const 10))

    ;; flush: iovec {ptr=4096, len=out-4096} at 0
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
