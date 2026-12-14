;; Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   512..537 soundex code per letter A..Z (0 none, 7 = H or W, 1..6 consonant group)
  ;;   600..603 the computed code
  ;;   1024..   16 records of 16 bytes: name (NUL padded to 12), expected code (4)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 512)
    "\00\01\02\03\00\01\02\07\00\02\02\04\05\05\00\01\02\06\02\03\00\01\07\02\00\02")

  (data (i32.const 1024)
    "Ashcraft" "\00\00\00\00" "A261"
    "Ashcroft" "\00\00\00\00" "A261"
    "Gauss" "\00\00\00\00\00\00\00" "G200"
    "Ghosh" "\00\00\00\00\00\00\00" "G200"
    "Hilbert" "\00\00\00\00\00" "H416"
    "Heilbronn" "\00\00\00" "H416"
    "Lee" "\00\00\00\00\00\00\00\00\00" "L000"
    "Lloyd" "\00\00\00\00\00\00\00" "L300"
    "Moses" "\00\00\00\00\00\00\00" "M220"
    "Pfister" "\00\00\00\00\00" "P236"
    "Robert" "\00\00\00\00\00\00" "R163"
    "Rupert" "\00\00\00\00\00\00" "R163"
    "Rubin" "\00\00\00\00\00\00\00" "R150"
    "Tymczak" "\00\00\00\00\00" "T522"
    "Soundex" "\00\00\00\00\00" "S532"
    "Example" "\00\00\00\00\00" "E251")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $s i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (data (i32.const 2048) " -> true\0a")
  (data (i32.const 2064) " -> false\0a")

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the algorithm ----
  (func $upper (param $c i32) (result i32)
    (if (result i32) (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))
      (then (i32.sub (local.get $c) (i32.const 32)))
      (else (local.get $c))))

  ;; code of an upper-case letter: 0 not coded, 7 H/W, 1..6 consonant group
  (func $code (param $c i32) (result i32)
    (i32.load8_u (i32.add (i32.const 512) (i32.sub (local.get $c) (i32.const 65)))))

  ;; writes the 4-byte soundex of the NUL-terminated name at $p to 600..603
  (func $soundex (param $p i32)
    (local $prev i32) (local $curr i32) (local $count i32) (local $i i32) (local $c i32)
    (i32.store (i32.const 600) (i32.const 0x30303030)) ;; "0000"
    (local.set $c (call $upper (i32.load8_u (local.get $p))))
    (i32.store8 (i32.const 600) (local.get $c))
    (local.set $prev (call $code (local.get $c)))
    (local.set $count (i32.const 1))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.eq (local.get $count) (i32.const 4)))
        (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (br_if $done (i32.eqz (local.get $c)))
        (local.set $curr (call $code (call $upper (local.get $c))))
        (if (i32.and
              (i32.and (i32.ne (local.get $curr) (i32.const 0)) (i32.ne (local.get $curr) (i32.const 7)))
              (i32.ne (local.get $curr) (local.get $prev)))
          (then
            (i32.store8 (i32.add (i32.const 600) (local.get $count)) (i32.add (i32.const 48) (local.get $curr)))
            (local.set $count (i32.add (local.get $count) (i32.const 1)))))
        (if (i32.ne (local.get $curr) (i32.const 7))
          (then (local.set $prev (local.get $curr))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func (export "_start")
    (local $r i32) (local $p i32) (local $n i32)
    (block $done
      (loop $rec
        (br_if $done (i32.eq (local.get $r) (i32.const 16)))
        (local.set $p (i32.add (i32.const 1024) (i32.shl (local.get $r) (i32.const 4))))
        (call $soundex (local.get $p))
        ;; name, padded with spaces to 9 columns
        (local.set $n (i32.const 0))
        (block $e
          (loop $l
            (br_if $e (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $n)))))
            (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $n))))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))
            (br $l)))
        (block $e2
          (loop $l2
            (br_if $e2 (i32.ge_u (local.get $n) (i32.const 9)))
            (call $putc (i32.const 32))
            (local.set $n (i32.add (local.get $n) (i32.const 1)))
            (br $l2)))
        (call $putc (i32.const 32)) (call $putc (i32.const 45)) (call $putc (i32.const 62)) (call $putc (i32.const 32))
        (call $put_str (i32.add (local.get $p) (i32.const 12)) (i32.const 4))
        (if (i32.eq (i32.load (i32.const 600)) (i32.load (i32.add (local.get $p) (i32.const 12))))
          (then (call $put_str (i32.const 2048) (i32.const 9)))
          (else (call $put_str (i32.const 2064) (i32.const 10))))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $rec)))
    (call $flush)))
