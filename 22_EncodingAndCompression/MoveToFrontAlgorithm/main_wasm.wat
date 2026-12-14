;; Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..1049  symbol table (26 bytes)   1100..  encoded indices (one byte each)
  ;;   1200..   decoded text                 2048, 2064, 2080  the three NUL-terminated input words
  ;;   3000..   fixed text pieces            4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $table i32 (i32.const 1024))
  (global $codes i32 (i32.const 1100))
  (global $dec i32 (i32.const 1200))

  (data (i32.const 2048) "broood\00")
  (data (i32.const 2064) "bananaaa\00")
  (data (i32.const 2080) "hiphophiphop\00")
  (data (i32.const 3000) " encodes to [")        ;; 13 bytes
  (data (i32.const 3020) "], decodes back to '") ;; 20 bytes

  ;; ---- output helpers ----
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
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the algorithm ----
  (func $reset_table (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 26)))
        (i32.store8 (i32.add (global.get $table) (local.get $i))
                    (i32.add (i32.const 97) (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; move the symbol at index $idx to the front of the table
  (func $move_to_front (param $idx i32) (local $c i32) (local $j i32)
    (local.set $c (i32.load8_u (i32.add (global.get $table) (local.get $idx))))
    (local.set $j (local.get $idx))
    (block $done
      (loop $shift
        (br_if $done (i32.eqz (local.get $j)))
        (i32.store8 (i32.add (global.get $table) (local.get $j))
                    (i32.load8_u (i32.add (global.get $table) (i32.sub (local.get $j) (i32.const 1)))))
        (local.set $j (i32.sub (local.get $j) (i32.const 1)))
        (br $shift)))
    (i32.store8 (global.get $table) (local.get $c)))

  (func $encode (param $src i32) (param $len i32) (local $k i32) (local $idx i32) (local $c i32)
    (call $reset_table)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $src) (local.get $k))))
        (local.set $idx (i32.const 0))
        (block $found
          (loop $find
            (br_if $found (i32.eq (i32.load8_u (i32.add (global.get $table) (local.get $idx))) (local.get $c)))
            (local.set $idx (i32.add (local.get $idx) (i32.const 1)))
            (br $find)))
        (i32.store8 (i32.add (global.get $codes) (local.get $k)) (local.get $idx))
        (call $move_to_front (local.get $idx))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next))))

  (func $decode (param $len i32) (local $k i32) (local $idx i32)
    (call $reset_table)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $len)))
        (local.set $idx (i32.load8_u (i32.add (global.get $codes) (local.get $k))))
        (i32.store8 (i32.add (global.get $dec) (local.get $k))
                    (i32.load8_u (i32.add (global.get $table) (local.get $idx))))
        (call $move_to_front (local.get $idx))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next))))

  (func $strlen (param $p i32) (result i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $n)))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

  (func $show_word (param $src i32) (local $len i32) (local $k i32)
    (local.set $len (call $strlen (local.get $src)))
    (call $encode (local.get $src) (local.get $len))
    (call $decode (local.get $len))
    ;; check that the decoded text equals the input (trap otherwise)
    (local.set $k (i32.const 0))
    (block $ok
      (loop $cmp
        (br_if $ok (i32.ge_u (local.get $k) (local.get $len)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $src) (local.get $k)))
                    (i32.load8_u (i32.add (global.get $dec) (local.get $k))))
          (then unreachable))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $cmp)))
    ;; right-align the quoted word in 14 columns
    (local.set $k (i32.sub (i32.const 12) (local.get $len)))
    (block $padded
      (loop $pad
        (br_if $padded (i32.le_s (local.get $k) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $pad)))
    (call $putc (i32.const 39)) ;; '
    (call $put_str (local.get $src) (local.get $len))
    (call $putc (i32.const 39))
    (call $put_str (i32.const 3000) (i32.const 13))
    (local.set $k (i32.const 0))
    (block $listed
      (loop $list
        (br_if $listed (i32.ge_u (local.get $k) (local.get $len)))
        (if (i32.gt_u (local.get $k) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ", "
        (call $put_int (i32.load8_u (i32.add (global.get $codes) (local.get $k))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $list)))
    (call $put_str (i32.const 3020) (i32.const 20))
    (call $put_str (global.get $dec) (local.get $len))
    (call $putc (i32.const 39))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $show_word (i32.const 2048))
    (call $show_word (i32.const 2064))
    (call $show_word (i32.const 2080))
    (call $flush)))
