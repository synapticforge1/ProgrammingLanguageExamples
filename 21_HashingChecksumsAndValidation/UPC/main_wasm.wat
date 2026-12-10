;; Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
;; Transliterated from main_ts.ts (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Each 7-column digit is read as a 7-bit number and looked up in the digit table (left side: '#' = 1,
;; right side: ' ' = 1), which is the same test as comparing it with the left and swapped patterns.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the ten barcode lines, each ended by a newline (input, copied from the task)
  ;;   3000..   literals: end sentinel (3), middle sentinel (5), digit table (10 bytes), messages
  ;;   3328..   the digits read so far (12 bytes)
  ;;   3584..   the reversed candidate
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $count (mut i32) (i32.const 0))
  (global $data_start i32 (i32.const 1024))
  (global $digits i32 (i32.const 3328))
  (global $rev i32 (i32.const 3584))

  (global $data_end i32 (i32.const 2155))

  (data (i32.const 1024)
    "         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       \0a"
    "        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         \0a"
    "         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         \0a"
    "       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        \0a"
    "         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          \0a"
    "          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         \0a"
    "         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        \0a"
    "        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         \0a"
    "         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       \0a"
    "        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         \0a")

  (data (i32.const 3000) "# #")             ;; end sentinel, 3 bytes
  (data (i32.const 3008) " # # ")           ;; middle sentinel, 5 bytes
  ;; 7-bit codes of the digits 0..9 (0001101, 0011001, 0010011, 0111101, 0100011,
  ;;                                  0110001, 0101111, 0111011, 0110111, 0001011)
  (data (i32.const 3040) "\0d\19\13\3d\23\31\2f\3b\37\0b")
  (data (i32.const 3056) " Upside down")        ;; 12 bytes
  (data (i32.const 3072) "Invalid checksum")    ;; 16 bytes
  (data (i32.const 3092) "Invalid digit(s)")    ;; 16 bytes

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

  ;; prints the digits read so far as [a, b, c]
  (func $print_digits (local $i i32)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $count)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ", "
        (call $put_int (i32.load8_u (i32.add (global.get $digits) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))) ;; ']'

  ;; ---- the decoder ----
  ;; 1 when the literal (lit, n) is found in s[0..len) at pos
  (func $match (param $s i32) (param $len i32) (param $pos i32) (param $lit i32) (param $n i32) (result i32)
    (local $k i32)
    (if (i32.gt_u (i32.add (local.get $pos) (local.get $n)) (local.get $len))
      (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (if (i32.ne
              (i32.load8_u (i32.add (i32.add (local.get $s) (local.get $pos)) (local.get $k)))
              (i32.load8_u (i32.add (local.get $lit) (local.get $k))))
          (then (return (i32.const 0))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; the digit made of the 7 columns at pos, or -1 (right = 1 for the right-hand side)
  (func $digit (param $s i32) (param $len i32) (param $pos i32) (param $right i32) (result i32)
    (local $k i32) (local $v i32) (local $c i32) (local $d i32)
    (if (i32.gt_u (i32.add (local.get $pos) (i32.const 7)) (local.get $len))
      (then (return (i32.const -1))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (i32.const 7)))
        (local.set $c (i32.load8_u (i32.add (i32.add (local.get $s) (local.get $pos)) (local.get $k))))
        (local.set $v (i32.shl (local.get $v) (i32.const 1)))
        (if (local.get $right)
          (then (if (i32.eq (local.get $c) (i32.const 32))
                  (then (local.set $v (i32.or (local.get $v) (i32.const 1))))))
          (else (if (i32.eq (local.get $c) (i32.const 35))
                  (then (local.set $v (i32.or (local.get $v) (i32.const 1)))))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (block $none
      (loop $find
        (br_if $none (i32.ge_u (local.get $d) (i32.const 10)))
        (if (i32.eq (i32.load8_u (i32.add (i32.const 3040) (local.get $d))) (local.get $v))
          (then (return (local.get $d))))
        (local.set $d (i32.add (local.get $d) (i32.const 1)))
        (br $find)))
    (i32.const -1))

  ;; 1 when s[0..len) is a valid code; $count says how many digits were read
  (func $decode (param $s i32) (param $len i32) (result i32)
    (local $pos i32) (local $i i32) (local $d i32) (local $sum i32)
    (global.set $count (i32.const 0))
    (if (i32.eqz (call $match (local.get $s) (local.get $len) (i32.const 0) (i32.const 3000) (i32.const 3)))
      (then (return (i32.const 0))))
    (local.set $pos (i32.const 3))

    (local.set $i (i32.const 0))
    (loop $left
      (local.set $d (call $digit (local.get $s) (local.get $len) (local.get $pos) (i32.const 0)))
      (if (i32.lt_s (local.get $d) (i32.const 0)) (then (return (i32.const 0))))
      (i32.store8 (i32.add (global.get $digits) (global.get $count)) (local.get $d))
      (global.set $count (i32.add (global.get $count) (i32.const 1)))
      (local.set $pos (i32.add (local.get $pos) (i32.const 7)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $left (i32.lt_u (local.get $i) (i32.const 6))))

    (if (i32.eqz (call $match (local.get $s) (local.get $len) (local.get $pos) (i32.const 3008) (i32.const 5)))
      (then (return (i32.const 0))))
    (local.set $pos (i32.add (local.get $pos) (i32.const 5)))

    (local.set $i (i32.const 0))
    (loop $right
      (local.set $d (call $digit (local.get $s) (local.get $len) (local.get $pos) (i32.const 1)))
      (if (i32.lt_s (local.get $d) (i32.const 0)) (then (return (i32.const 0))))
      (i32.store8 (i32.add (global.get $digits) (global.get $count)) (local.get $d))
      (global.set $count (i32.add (global.get $count) (i32.const 1)))
      (local.set $pos (i32.add (local.get $pos) (i32.const 7)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $right (i32.lt_u (local.get $i) (i32.const 6))))

    (if (i32.eqz (call $match (local.get $s) (local.get $len) (local.get $pos) (i32.const 3000) (i32.const 3)))
      (then (return (i32.const 0))))

    ;; weights 3,1,3,1,... on the digits
    (local.set $i (i32.const 0))
    (loop $weigh
      (local.set $d (i32.load8_u (i32.add (global.get $digits) (local.get $i))))
      (if (i32.and (local.get $i) (i32.const 1))
        (then (local.set $sum (i32.add (local.get $sum) (local.get $d))))
        (else (local.set $sum (i32.add (local.get $sum) (i32.mul (local.get $d) (i32.const 3))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $weigh (i32.lt_u (local.get $i) (global.get $count))))
    (i32.eqz (i32.rem_u (local.get $sum) (i32.const 10))))

  ;; decode one line [p, q): trim, try as is, then reversed
  (func $decode_upc (param $p i32) (param $q i32)
    (local $s i32) (local $e i32) (local $i i32) (local $len i32)
    (local.set $s (local.get $p))
    (local.set $e (local.get $q))
    (block $x
      (loop $l
        (br_if $x (i32.ge_u (local.get $s) (local.get $e)))
        (br_if $x (i32.ne (i32.load8_u (local.get $s)) (i32.const 32)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $l)))
    (block $y
      (loop $l
        (br_if $y (i32.le_u (local.get $e) (local.get $s)))
        (br_if $y (i32.ne (i32.load8_u (i32.sub (local.get $e) (i32.const 1))) (i32.const 32)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $l)))
    (local.set $len (i32.sub (local.get $e) (local.get $s)))

    (if (call $decode (local.get $s) (local.get $len))
      (then
        (call $print_digits)
        (call $putc (i32.const 10))
        (return)))

    (block $z
      (loop $l
        (br_if $z (i32.ge_u (local.get $i) (local.get $len)))
        (i32.store8 (i32.add (global.get $rev) (local.get $i))
          (i32.load8_u (i32.sub (i32.sub (local.get $e) (i32.const 1)) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))

    (if (call $decode (global.get $rev) (local.get $len))
      (then
        (call $print_digits)
        (call $put_str (i32.const 3056) (i32.const 12))
        (call $putc (i32.const 10)))
      (else
        (if (i32.eq (global.get $count) (i32.const 12))
          (then (call $put_str (i32.const 3072) (i32.const 16)))
          (else (call $put_str (i32.const 3092) (i32.const 16))))
        (call $putc (i32.const 10)))))

  (func (export "_start") (local $p i32) (local $q i32)
    (local.set $p (global.get $data_start))
    (block $done
      (loop $line
        (br_if $done (i32.ge_u (local.get $p) (global.get $data_end)))
        (local.set $q (local.get $p))
        (block $eol
          (loop $scan
            (br_if $eol (i32.eq (i32.load8_u (local.get $q)) (i32.const 10)))
            (local.set $q (i32.add (local.get $q) (i32.const 1)))
            (br $scan)))
        (call $decode_upc (local.get $p) (local.get $q))
        (local.set $p (i32.add (local.get $q) (i32.const 1)))
        (br $line)))
    (call $flush)))
