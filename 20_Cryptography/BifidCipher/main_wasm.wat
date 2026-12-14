;; Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   128 alphabet 1 (A..Z without J, 25)    160 alphabet 2 (Wikipedia square, 25)
  ;;   192 alphabet 3 (PLAYFIRE square, 25)   224 alphabet 4 (A..Z then 0..9, 36)
  ;;   288 "ATTACKATDAWN" (12)   320 "FLEEATONCE" (10)
  ;;   352 the long message with J replaced by I (47)   416 the long message (47)
  ;;   480 "Message  : "   496 "Encrypted: "   512 "Decrypted: " (11 bytes each)
  ;;   1024 i32 positions   1536 i32 coordinates   2048 encrypted text   2176 decrypted text
  ;;   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 128) "ABCDEFGHIKLMNOPQRSTUVWXYZ")
  (data (i32.const 160) "BGWKZQPNDSIOAXEFCLUMTHYVR")
  (data (i32.const 192) "PLAYFIREXMBCDGHKNOQSTUVWZ")
  (data (i32.const 224) "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
  (data (i32.const 288) "ATTACKATDAWN")
  (data (i32.const 320) "FLEEATONCE")
  (data (i32.const 352) "THE INVASION WILL START ON THE FIRST OF IANUARY")
  (data (i32.const 416) "THE INVASION WILL START ON THE FIRST OF JANUARY")
  (data (i32.const 480) "Message  : ")
  (data (i32.const 496) "Encrypted: ")
  (data (i32.const 512) "Decrypted: ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the cipher ----
  ;; Index of a letter in the square (J shares the cell of I in a 5 x 5 square), or -1 when it is not there.
  (func $find (param $ch i32) (param $alph i32) (param $n i32) (result i32)
    (local $j i32) (local $nn i32)
    (if (i32.and (i32.eq (local.get $n) (i32.const 5)) (i32.eq (local.get $ch) (i32.const 74)))
      (then (local.set $ch (i32.const 73))))
    (local.set $nn (i32.mul (local.get $n) (local.get $n)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $j) (local.get $nn)))
        (if (i32.eq (i32.load8_u (i32.add (local.get $alph) (local.get $j))) (local.get $ch))
          (then (return (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  ;; Stores the index of every letter of the message that is in the square (spaces are ignored) at 1024; returns the count.
  (func $positions (param $msg i32) (param $len i32) (param $alph i32) (param $n i32) (result i32)
    (local $i i32) (local $k i32) (local $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $p (call $find (i32.load8_u (i32.add (local.get $msg) (local.get $i))) (local.get $alph) (local.get $n)))
        (if (i32.ge_s (local.get $p) (i32.const 0))
          (then
            (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $k) (i32.const 2))) (local.get $p))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $k))

  (func $idx (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))

  (func $coord (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 1536) (i32.shl (local.get $i) (i32.const 2)))))

  (func $set_coord (param $i i32) (param $v i32)
    (i32.store (i32.add (i32.const 1536) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; Writes the cipher text to $out_p and returns its length.
  (func $encrypt (param $msg i32) (param $len i32) (param $alph i32) (param $n i32) (param $out_p i32) (result i32)
    (local $k i32) (local $i i32) (local $p i32)
    (local.set $k (call $positions (local.get $msg) (local.get $len) (local.get $alph) (local.get $n)))
    ;; rows first, then columns
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $k)))
        (local.set $p (call $idx (local.get $i)))
        (call $set_coord (local.get $i) (i32.div_u (local.get $p) (local.get $n)))
        (call $set_coord (i32.add (local.get $k) (local.get $i)) (i32.rem_u (local.get $p) (local.get $n)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    ;; pairs back through the square
    (local.set $i (i32.const 0))
    (block $done2
      (loop $next2
        (br_if $done2 (i32.ge_u (local.get $i) (local.get $k)))
        (i32.store8 (i32.add (local.get $out_p) (local.get $i))
          (i32.load8_u (i32.add (local.get $alph)
            (i32.add
              (i32.mul (call $coord (i32.shl (local.get $i) (i32.const 1))) (local.get $n))
              (call $coord (i32.add (i32.shl (local.get $i) (i32.const 1)) (i32.const 1)))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next2)))
    (local.get $k))

  (func $decrypt (param $msg i32) (param $len i32) (param $alph i32) (param $n i32) (param $out_p i32) (result i32)
    (local $k i32) (local $i i32) (local $p i32)
    (local.set $k (call $positions (local.get $msg) (local.get $len) (local.get $alph) (local.get $n)))
    ;; row and column of each letter, one after the other
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $k)))
        (local.set $p (call $idx (local.get $i)))
        (call $set_coord (i32.shl (local.get $i) (i32.const 1)) (i32.div_u (local.get $p) (local.get $n)))
        (call $set_coord (i32.add (i32.shl (local.get $i) (i32.const 1)) (i32.const 1)) (i32.rem_u (local.get $p) (local.get $n)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    ;; first half are the rows, second half the columns
    (local.set $i (i32.const 0))
    (block $done2
      (loop $next2
        (br_if $done2 (i32.ge_u (local.get $i) (local.get $k)))
        (i32.store8 (i32.add (local.get $out_p) (local.get $i))
          (i32.load8_u (i32.add (local.get $alph)
            (i32.add
              (i32.mul (call $coord (local.get $i)) (local.get $n))
              (call $coord (i32.add (local.get $k) (local.get $i)))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next2)))
    (local.get $k))

  ;; Prints the square the way Python's pprint prints a tuple of tuples.
  (func $display (param $alph i32) (param $n i32) (local $r i32) (local $c i32)
    (block $rdone
      (loop $rnext
        (br_if $rdone (i32.ge_u (local.get $r) (local.get $n)))
        (if (i32.eqz (local.get $r))
          (then (call $putc (i32.const 40)))
          (else (call $putc (i32.const 32))))
        (call $putc (i32.const 40))
        (local.set $c (i32.const 0))
        (block $cdone
          (loop $cnext
            (br_if $cdone (i32.ge_u (local.get $c) (local.get $n)))
            (if (i32.gt_u (local.get $c) (i32.const 0))
              (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
            (call $putc (i32.const 39))
            (call $putc (i32.load8_u (i32.add (local.get $alph)
              (i32.add (i32.mul (local.get $r) (local.get $n)) (local.get $c)))))
            (call $putc (i32.const 39))
            (local.set $c (i32.add (local.get $c) (i32.const 1)))
            (br $cnext)))
        (call $putc (i32.const 41))
        (if (i32.eq (local.get $r) (i32.sub (local.get $n) (i32.const 1)))
          (then (call $putc (i32.const 41)))
          (else (call $putc (i32.const 44))))
        (call $putc (i32.const 10))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $rnext))))

  (func $run_test (param $msg i32) (param $len i32) (param $alph i32) (param $n i32)
    (local $k i32) (local $d i32)
    (call $display (local.get $alph) (local.get $n))
    (call $put_str (i32.const 480) (i32.const 11))
    (call $put_str (local.get $msg) (local.get $len))
    (call $putc (i32.const 10))
    (local.set $k (call $encrypt (local.get $msg) (local.get $len) (local.get $alph) (local.get $n) (i32.const 2048)))
    (call $put_str (i32.const 496) (i32.const 11))
    (call $put_str (i32.const 2048) (local.get $k))
    (call $putc (i32.const 10))
    (local.set $d (call $decrypt (i32.const 2048) (local.get $k) (local.get $alph) (local.get $n) (i32.const 2176)))
    (call $put_str (i32.const 512) (i32.const 11))
    (call $put_str (i32.const 2176) (local.get $d))
    (call $putc (i32.const 10))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $run_test (i32.const 288) (i32.const 12) (i32.const 128) (i32.const 5))
    (call $run_test (i32.const 320) (i32.const 10) (i32.const 160) (i32.const 5))
    (call $run_test (i32.const 320) (i32.const 10) (i32.const 128) (i32.const 5))
    (call $run_test (i32.const 352) (i32.const 47) (i32.const 192) (i32.const 5))
    (call $run_test (i32.const 416) (i32.const 47) (i32.const 224) (i32.const 6))
    (call $flush)))
