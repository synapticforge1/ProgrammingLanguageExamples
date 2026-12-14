;; Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The associative array is a 16-slot open-addressing hash table (linear probing) keyed by string.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..1407  hash table: 16 slots of 24 bytes (key ptr, key len, gold, silver, bronze, unused); key ptr 0 = empty
  ;;   2048..   strings        4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $table i32 (i32.const 1024))

  (data (i32.const 2048) "United States")   ;; 13 bytes
  (data (i32.const 2064) "Soviet Union")     ;; 12 bytes
  (data (i32.const 2080) "Great Britain")   ;; 13 bytes
  (data (i32.const 2096) "Germany")          ;; 7 bytes
  (data (i32.const 2112) ": Triple(gold=")  ;; 14 bytes
  (data (i32.const 2128) ", silver=")        ;; 9 bytes
  (data (i32.const 2144) ", bronze=")        ;; 9 bytes
  (data (i32.const 2160) ")")                ;; 1 byte

  ;; ---- output helpers ----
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
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the associative array ----
  (func $hash (param $p i32) (param $n i32) (result i32) (local $h i32) (local $i i32)
    (local.set $h (i32.const 5381))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $h
          (i32.add (i32.mul (local.get $h) (i32.const 33))
                   (i32.load8_u (i32.add (local.get $p) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $h))

  (func $streq (param $a i32) (param $an i32) (param $b i32) (param $bn i32) (result i32) (local $i i32)
    (if (i32.ne (local.get $an) (local.get $bn)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $an)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $a) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $b) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; address of the slot holding the key, or the empty slot where it belongs
  (func $find (param $k i32) (param $kn i32) (result i32) (local $i i32) (local $s i32)
    (local.set $i (i32.rem_u (call $hash (local.get $k) (local.get $kn)) (i32.const 16)))
    (loop $probe
      (local.set $s (i32.add (global.get $table) (i32.mul (local.get $i) (i32.const 24))))
      (if (i32.eqz (i32.load (local.get $s))) (then (return (local.get $s))))
      (if (call $streq (i32.load (local.get $s)) (i32.load offset=4 (local.get $s)) (local.get $k) (local.get $kn))
        (then (return (local.get $s))))
      (local.set $i (i32.rem_u (i32.add (local.get $i) (i32.const 1)) (i32.const 16)))
      (br $probe))
    (i32.const 0))

  (func $put (param $k i32) (param $kn i32) (param $g i32) (param $s i32) (param $b i32) (local $slot i32)
    (local.set $slot (call $find (local.get $k) (local.get $kn)))
    (i32.store (local.get $slot) (local.get $k))
    (i32.store offset=4 (local.get $slot) (local.get $kn))
    (i32.store offset=8 (local.get $slot) (local.get $g))
    (i32.store offset=12 (local.get $slot) (local.get $s))
    (i32.store offset=16 (local.get $slot) (local.get $b)))

  ;; look the key up and print "<key>: Triple(gold=.., silver=.., bronze=..)"
  (func $show (param $k i32) (param $kn i32) (local $slot i32)
    (local.set $slot (call $find (local.get $k) (local.get $kn)))
    (if (i32.eqz (i32.load (local.get $slot))) (then (return)))
    (call $put_str (local.get $k) (local.get $kn))
    (call $put_str (i32.const 2112) (i32.const 14))
    (call $put_int (i32.load offset=8 (local.get $slot)))
    (call $put_str (i32.const 2128) (i32.const 9))
    (call $put_int (i32.load offset=12 (local.get $slot)))
    (call $put_str (i32.const 2144) (i32.const 9))
    (call $put_int (i32.load offset=16 (local.get $slot)))
    (call $put_str (i32.const 2160) (i32.const 1))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $put (i32.const 2048) (i32.const 13) (i32.const 1072) (i32.const 859) (i32.const 749))
    (call $put (i32.const 2064) (i32.const 12) (i32.const 473) (i32.const 376) (i32.const 355))
    (call $put (i32.const 2080) (i32.const 13) (i32.const 246) (i32.const 276) (i32.const 284))
    (call $put (i32.const 2096) (i32.const 7) (i32.const 252) (i32.const 260) (i32.const 270))
    (call $show (i32.const 2048) (i32.const 13))
    (call $show (i32.const 2064) (i32.const 12))
    (call $show (i32.const 2080) (i32.const 13))
    (call $show (i32.const 2096) (i32.const 7))
    (call $flush)))
