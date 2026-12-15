;; Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   input "abracadabra" (11 bytes)
  ;;   1100..   6 rules of 3 bytes: character, occurrence number (from 1), replacement
  ;;   1200..   " -> "
  ;;   2048..   256 occurrence counters, one per byte value (zero at start)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "abracadabra")
  (data (i32.const 1100)
    "a\01A" "a\02B" "a\04C" "a\05D" "b\01E" "r\02F")
  (data (i32.const 1200) " -> ")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; copy len bytes from ptr to the output buffer
  (func $put_mem (param $p i32) (param $len i32) (local $e i32)
    (local.set $e (i32.add (local.get $p) (local.get $len)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $start (export "_start")
    (local $k i32) (local $c i32) (local $i i32) (local $j i32) (local $r i32) (local $p i32) (local $a i32)
    (call $put_mem (i32.const 1024) (i32.const 11))
    (call $put_mem (i32.const 1200) (i32.const 4))
    (block $end
      (loop $chars
        (br_if $end (i32.ge_u (local.get $k) (i32.const 11)))
        (local.set $c (i32.load8_u (i32.add (i32.const 1024) (local.get $k))))
        (local.set $a (i32.add (i32.const 2048) (local.get $c)))
        (local.set $i (i32.add (i32.load8_u (local.get $a)) (i32.const 1)))
        (i32.store8 (local.get $a) (local.get $i))
        (local.set $r (local.get $c))
        (local.set $j (i32.const 0))
        (block $rdone
          (loop $rules
            (br_if $rdone (i32.ge_u (local.get $j) (i32.const 6)))
            (local.set $p (i32.add (i32.const 1100) (i32.mul (local.get $j) (i32.const 3))))
            (if (i32.and
                  (i32.eq (i32.load8_u (local.get $p)) (local.get $c))
                  (i32.eq (i32.load8_u (i32.add (local.get $p) (i32.const 1))) (local.get $i)))
              (then (local.set $r (i32.load8_u (i32.add (local.get $p) (i32.const 2))))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $rules)))
        (call $putc (local.get $r))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $chars)))
    (call $putc (i32.const 10))
    (call $flush))
)
