;; Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   2048..   the four wheel groups, 64 bytes each: [count] then 12-byte wheels
  ;;            [name, length, position, 8 value bytes, pad]
  ;;   3072..   the group texts, 32 bytes each: [length] then the text
  ;;   3200..   fixed output strings
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; group 0: A: 1 2 3
  (data (i32.const 2048) "\01" "\41\03\00" "123\00\00\00\00\00" "\00")
  ;; group 1: A: 1 B 2; B: 3 4
  (data (i32.const 2112) "\02" "\41\03\00" "1B2\00\00\00\00\00" "\00" "\42\02\00" "34\00\00\00\00\00\00" "\00")
  ;; group 2: A: 1 D D; D: 6 7 8
  (data (i32.const 2176) "\02" "\41\03\00" "1DD\00\00\00\00\00" "\00" "\44\03\00" "678\00\00\00\00\00" "\00")
  ;; group 3: A: 1 B C; B: 3 4; C: 5 B
  (data (i32.const 2240) "\03" "\41\03\00" "1BC\00\00\00\00\00" "\00" "\42\02\00" "34\00\00\00\00\00\00" "\00" "\43\02\00" "5B\00\00\00\00\00\00" "\00")

  (data (i32.const 3072) "\08" "A: 1 2 3")
  (data (i32.const 3104) "\10" "A: 1 B 2; B: 3 4")
  (data (i32.const 3136) "\12" "A: 1 D D; D: 6 7 8")
  (data (i32.const 3168) "\18" "A: 1 B C; B: 3 4; C: 5 B")

  ;; "Intersecting Number Wheel group:\n  " (35), "\n  Generates:\n   " (17), " ...\n\n" (6)
  (data (i32.const 3200) "Intersecting Number Wheel group:\n  ")
  (data (i32.const 3248) "\n  Generates:\n   ")
  (data (i32.const 3280) " ...\n\n")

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the wheels ----
  ;; address of the wheel called $name in the group at $base
  (func $find (param $base i32) (param $name i32) (result i32) (local $i i32) (local $a i32)
    (loop $scan
      (local.set $a (i32.add (i32.add (local.get $base) (i32.const 1))
                            (i32.mul (local.get $i) (i32.const 12))))
      (if (i32.eq (i32.load8_u (local.get $a)) (local.get $name))
        (then (return (local.get $a))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $scan))
    (unreachable))

  ;; next number from the wheel $start: take the wheel's value, advance it, and
  ;; follow it to another wheel while it is a name
  (func $next_from (param $base i32) (param $start i32) (result i32)
        (local $name i32) (local $w i32) (local $pos i32) (local $c i32)
    (local.set $name (local.get $start))
    (loop $again
      (local.set $w (call $find (local.get $base) (local.get $name)))
      (local.set $pos (i32.load8_u (i32.add (local.get $w) (i32.const 2))))
      (local.set $c (i32.load8_u (i32.add (i32.add (local.get $w) (i32.const 3)) (local.get $pos))))
      (i32.store8 (i32.add (local.get $w) (i32.const 2))
        (i32.rem_u (i32.add (local.get $pos) (i32.const 1))
                   (i32.load8_u (i32.add (local.get $w) (i32.const 1)))))
      (if (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
        (then (return (local.get $c))))
      (local.set $name (local.get $c))
      (br $again))
    (unreachable))

  (func $run_group (param $g i32) (local $base i32) (local $text i32) (local $k i32)
    (local.set $base (i32.add (i32.const 2048) (i32.mul (local.get $g) (i32.const 64))))
    (local.set $text (i32.add (i32.const 3072) (i32.mul (local.get $g) (i32.const 32))))
    (call $put_str (i32.const 3200) (i32.const 35))
    (call $put_str (i32.add (local.get $text) (i32.const 1)) (i32.load8_u (local.get $text)))
    (call $put_str (i32.const 3248) (i32.const 17))
    (block $done
      (loop $term
        (br_if $done (i32.ge_u (local.get $k) (i32.const 20)))
        (call $putc (i32.const 32))
        (call $putc (call $next_from (local.get $base)
                           (i32.load8_u (i32.add (local.get $base) (i32.const 1)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $term)))
    (call $put_str (i32.const 3280) (i32.const 6)))

  (func (export "_start") (local $g i32)
    (block $done
      (loop $group
        (br_if $done (i32.ge_u (local.get $g) (i32.const 4)))
        (call $run_group (local.get $g))
        (local.set $g (i32.add (local.get $g) (i32.const 1)))
        (br $group)))
    (call $flush)))
