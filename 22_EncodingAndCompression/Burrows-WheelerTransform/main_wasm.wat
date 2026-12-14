;; Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (a table row is 64 bytes, so the longest test, 44 + 2 markers, fits):
  ;;   0..7      iovec for fd_write        8..11   bytes-written result
  ;;   1024..    the six tests, each ending in a 0 byte (STX = \02, ETX = \03)
  ;;   1400..    " --> "                   1408..  "String can't contain STX or ETX"
  ;;   2048..    rotation table for bwt    8192..  table for ibwt
  ;;   12288..   r (the transform)         12352.. s (the inverse)
  ;;   12416..   spare row for sorting     12480.. ss (STX + s + ETX)
  ;;   16384..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 16384))

  (data (i32.const 1024)
    "banana\00"
    "appellee\00"
    "dogwood\00"
    "TO BE OR NOT TO BE OR WANT TO BE OR NOT?\00"
    "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES\00"
    "\02ABC\03\00")
  (data (i32.const 1400) " --> ")
  (data (i32.const 1408) "String can't contain STX or ETX")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; Prints n bytes from p, showing STX as ^ and ETX as |.
  (func $put_printable (param $p i32) (param $n i32) (local $i i32) (local $c i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (if (i32.eq (local.get $c) (i32.const 2)) (then (local.set $c (i32.const 94)))) ;; '^'
        (if (i32.eq (local.get $c) (i32.const 3)) (then (local.set $c (i32.const 124)))) ;; '|'
        (call $putc (local.get $c))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_bytes (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  ;; ---- helpers ----
  (func $strlen (param $p i32) (result i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $n)))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

  (func $row (param $base i32) (param $i i32) (result i32)
    (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 6))))

  (func $copy (param $dst i32) (param $src i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (i32.add (local.get $dst) (local.get $i))
          (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; 1 if the first n bytes of row a sort before those of row b (byte-wise, like strcmp)
  (func $less (param $a i32) (param $b i32) (param $n i32) (result i32)
    (local $k i32) (local $ca i32) (local $cb i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (local.set $ca (i32.load8_u (i32.add (local.get $a) (local.get $k))))
        (local.set $cb (i32.load8_u (i32.add (local.get $b) (local.get $k))))
        (if (i32.ne (local.get $ca) (local.get $cb))
          (then (return (i32.lt_u (local.get $ca) (local.get $cb)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; insertion sort of n rows of the table at base, comparing len bytes (the rows are all different)
  (func $sort (param $base i32) (param $n i32) (param $len i32)
    (local $i i32) (local $j i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $copy (i32.const 12416) (call $row (local.get $base) (local.get $i)) (local.get $len))
        (local.set $j (i32.sub (local.get $i) (i32.const 1)))
        (block $placed
          (loop $inner
            (br_if $placed (i32.lt_s (local.get $j) (i32.const 0)))
            (br_if $placed (i32.eqz (call $less (i32.const 12416)
              (call $row (local.get $base) (local.get $j)) (local.get $len))))
            (call $copy (call $row (local.get $base) (i32.add (local.get $j) (i32.const 1)))
              (call $row (local.get $base) (local.get $j)) (local.get $len))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (call $copy (call $row (local.get $base) (i32.add (local.get $j) (i32.const 1)))
          (i32.const 12416) (local.get $len))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  ;; ---- the algorithm ----
  ;; Writes the transform of the string at p (length slen) to 12288 and returns its length, or -1
  ;; when the string holds STX or ETX.
  (func $bwt (param $p i32) (param $slen i32) (result i32)
    (local $len i32) (local $i i32) (local $j i32) (local $c i32)
    (block $done
      (loop $scan
        (br_if $done (i32.ge_u (local.get $i) (local.get $slen)))
        (local.set $c (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (if (i32.or (i32.eq (local.get $c) (i32.const 2)) (i32.eq (local.get $c) (i32.const 3)))
          (then (return (i32.const -1))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    (local.set $len (i32.add (local.get $slen) (i32.const 2)))
    (i32.store8 (i32.const 12480) (i32.const 2))
    (call $copy (i32.const 12481) (local.get $p) (local.get $slen))
    (i32.store8 (i32.add (i32.const 12480) (i32.sub (local.get $len) (i32.const 1))) (i32.const 3))
    ;; row i is the rotation of ss that starts at i
    (local.set $i (i32.const 0))
    (block $rowsdone
      (loop $rows
        (br_if $rowsdone (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $j (i32.const 0))
        (block $colsdone
          (loop $cols
            (br_if $colsdone (i32.ge_u (local.get $j) (local.get $len)))
            (i32.store8 (i32.add (call $row (i32.const 2048) (local.get $i)) (local.get $j))
              (i32.load8_u (i32.add (i32.const 12480)
                (i32.rem_u (i32.add (local.get $i) (local.get $j)) (local.get $len)))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $cols)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $rows)))
    (call $sort (i32.const 2048) (local.get $len) (local.get $len))
    (local.set $i (i32.const 0))
    (block $lastdone
      (loop $last
        (br_if $lastdone (i32.ge_u (local.get $i) (local.get $len)))
        (i32.store8 (i32.add (i32.const 12288) (local.get $i))
          (i32.load8_u (i32.add (call $row (i32.const 2048) (local.get $i))
            (i32.sub (local.get $len) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $last)))
    (local.get $len))

  ;; Inverts the transform of the len bytes at 12288 into 12352 and returns the length of the result.
  (func $ibwt (param $len i32) (result i32)
    (local $pass i32) (local $j i32) (local $k i32) (local $rw i32)
    ;; start with empty rows: clear rows 0..len-1
    (block $cdone
      (loop $clear
        (br_if $cdone (i32.ge_u (local.get $j) (i32.shl (local.get $len) (i32.const 6))))
        (i32.store8 (i32.add (i32.const 8192) (local.get $j)) (i32.const 0))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $clear)))
    (block $passdone
      (loop $passes
        (br_if $passdone (i32.ge_u (local.get $pass) (local.get $len)))
        (local.set $j (i32.const 0))
        (block $rowsdone
          (loop $rows
            (br_if $rowsdone (i32.ge_u (local.get $j) (local.get $len)))
            (local.set $rw (call $row (i32.const 8192) (local.get $j)))
            ;; shift the row one place right and put r[j] in front
            (local.set $k (i32.sub (local.get $len) (i32.const 1)))
            (block $shiftdone
              (loop $shift
                (br_if $shiftdone (i32.eqz (local.get $k)))
                (i32.store8 (i32.add (local.get $rw) (local.get $k))
                  (i32.load8_u (i32.add (local.get $rw) (i32.sub (local.get $k) (i32.const 1)))))
                (local.set $k (i32.sub (local.get $k) (i32.const 1)))
                (br $shift)))
            (i32.store8 (local.get $rw) (i32.load8_u (i32.add (i32.const 12288) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $rows)))
        (call $sort (i32.const 8192) (local.get $len) (local.get $len))
        (local.set $pass (i32.add (local.get $pass) (i32.const 1)))
        (br $passes)))
    ;; the row that ends in ETX, without its two markers
    (local.set $j (i32.const 0))
    (block $found
      (loop $find
        (br_if $found (i32.ge_u (local.get $j) (local.get $len)))
        (local.set $rw (call $row (i32.const 8192) (local.get $j)))
        (if (i32.eq (i32.load8_u (i32.add (local.get $rw) (i32.sub (local.get $len) (i32.const 1))))
                    (i32.const 3))
          (then
            (call $copy (i32.const 12352) (i32.add (local.get $rw) (i32.const 1))
              (i32.sub (local.get $len) (i32.const 2)))
            (return (i32.sub (local.get $len) (i32.const 2)))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $find)))
    (i32.const 0))

  (func (export "_start")
    (local $t i32) (local $p i32) (local $n i32) (local $rl i32)
    (local.set $p (i32.const 1024))
    (block $alldone
      (loop $tests
        (br_if $alldone (i32.ge_u (local.get $t) (i32.const 6)))
        (local.set $n (call $strlen (local.get $p)))
        (call $put_printable (local.get $p) (local.get $n))
        (call $putc (i32.const 10))
        (call $put_bytes (i32.const 1400) (i32.const 5))
        (local.set $rl (call $bwt (local.get $p) (local.get $n)))
        (if (i32.lt_s (local.get $rl) (i32.const 0))
          (then
            (call $put_bytes (i32.const 1408) (i32.const 31))
            (call $putc (i32.const 10)))
          (else
            (call $put_printable (i32.const 12288) (local.get $rl))
            (call $putc (i32.const 10))
            (call $put_bytes (i32.const 1400) (i32.const 5))
            (call $put_printable (i32.const 12352) (call $ibwt (local.get $rl)))
            (call $putc (i32.const 10))
            (call $putc (i32.const 10))))
        (local.set $p (i32.add (i32.add (local.get $p) (local.get $n)) (i32.const 1)))
        (local.set $t (i32.add (local.get $t) (i32.const 1)))
        (br $tests)))
    (call $flush)))
