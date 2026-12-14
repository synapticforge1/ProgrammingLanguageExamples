;; Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   256      left alphabet (26)      288    right alphabet (26)    320  plaintext (28)
  ;;   360..    the "L: " "R: " "I: " "O: " "D: " labels (8 bytes apart)
  ;;   512      "=" * 54 + newline (55)   600  "          left: ... right: " line (44)
  ;;   1024 left wheel, 1056 right wheel, 1088 temp, 1120 ciphertext, 1152 scratch, 1184 recovered plaintext
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 256) "HXUCZVAMDSLKPEFJRIGTWOBNYQ")
  (data (i32.const 288) "PTLNBQDEOYSFAVZKGJRIHWXUMC")
  (data (i32.const 320) "WELLDONEISBETTERTHANWELLSAID")
  (data (i32.const 360) "L: ")
  (data (i32.const 368) "R: ")
  (data (i32.const 376) "I: ")
  (data (i32.const 384) "O: ")
  (data (i32.const 392) "D: ")
  (data (i32.const 512) "======================================================\0a")
  (data (i32.const 600) "          left:                     right: \0a")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; "left right" line: both wheels separated by one space
  (func $show_wheels
    (call $put_mem (i32.const 1024) (i32.const 26))
    (call $putc (i32.const 32))
    (call $put_mem (i32.const 1056) (i32.const 26))
    (call $putc (i32.const 10)))

  ;; ---- wheel helpers ----
  (func $copy (param $dst i32) (param $src i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (i32.add (local.get $dst) (local.get $i))
          (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $find (param $w i32) (param $c i32) (result i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 26)))
        (if (i32.eq (i32.load8_u (i32.add (local.get $w) (local.get $i))) (local.get $c))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  ;; rotate: w[idx..26] moves to the front, w[0..idx] follows unchanged
  (func $rotate (param $w i32) (param $idx i32)
    (call $copy (i32.const 1088) (i32.add (local.get $w) (local.get $idx)) (i32.sub (i32.const 26) (local.get $idx)))
    (call $copy (i32.add (i32.const 1088) (i32.sub (i32.const 26) (local.get $idx))) (local.get $w) (local.get $idx))
    (call $copy (local.get $w) (i32.const 1088) (i32.const 26)))

  ;; left: take w[1] out, shift w[2..14] down one, put it at 13
  (func $scrl (param $w i32) (local $store i32) (local $j i32)
    (local.set $store (i32.load8_u (i32.add (local.get $w) (i32.const 1))))
    (local.set $j (i32.const 2))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $j) (i32.const 14)))
        (i32.store8 (i32.add (local.get $w) (i32.sub (local.get $j) (i32.const 1)))
          (i32.load8_u (i32.add (local.get $w) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next)))
    (i32.store8 (i32.add (local.get $w) (i32.const 13)) (local.get $store)))

  ;; right: w[0] goes to the end, then w[2] goes to 13 with w[3..14] shifted down
  (func $scrr (param $w i32) (local $store i32) (local $j i32)
    (local.set $store (i32.load8_u (local.get $w)))
    (local.set $j (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $j) (i32.const 26)))
        (i32.store8 (i32.add (local.get $w) (i32.sub (local.get $j) (i32.const 1)))
          (i32.load8_u (i32.add (local.get $w) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next)))
    (i32.store8 (i32.add (local.get $w) (i32.const 25)) (local.get $store))
    (local.set $store (i32.load8_u (i32.add (local.get $w) (i32.const 2))))
    (local.set $j (i32.const 3))
    (block $done2
      (loop $next2
        (br_if $done2 (i32.ge_u (local.get $j) (i32.const 14)))
        (i32.store8 (i32.add (local.get $w) (i32.sub (local.get $j) (i32.const 1)))
          (i32.load8_u (i32.add (local.get $w) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next2)))
    (i32.store8 (i32.add (local.get $w) (i32.const 13)) (local.get $store)))

  ;; enc = 1: look the letter up in the right wheel and read the left; enc = 0 is the reverse
  (func $chao (param $text i32) (param $outp i32) (param $enc i32) (param $show i32)
    (local $i i32) (local $idx i32) (local $c i32)
    (call $copy (i32.const 1024) (i32.const 256) (i32.const 26))
    (call $copy (i32.const 1056) (i32.const 288) (i32.const 26))
    (if (local.get $show)
      (then
        (call $put_mem (i32.const 512) (i32.const 55))
        (call $put_mem (i32.const 600) (i32.const 44))
        (call $put_mem (i32.const 512) (i32.const 55))
        (call $show_wheels)
        (call $putc (i32.const 10))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 28)))
        (local.set $c (i32.load8_u (i32.add (local.get $text) (local.get $i))))
        (if (local.get $enc)
          (then
            (local.set $idx (call $find (i32.const 1056) (local.get $c)))
            (i32.store8 (i32.add (local.get $outp) (local.get $i))
              (i32.load8_u (i32.add (i32.const 1024) (local.get $idx)))))
          (else
            (local.set $idx (call $find (i32.const 1024) (local.get $c)))
            (i32.store8 (i32.add (local.get $outp) (local.get $i))
              (i32.load8_u (i32.add (i32.const 1056) (local.get $idx))))))
        (call $rotate (i32.const 1024) (local.get $idx))
        (call $scrl (i32.const 1024))
        (call $rotate (i32.const 1056) (local.get $idx))
        (call $scrr (i32.const 1056))
        (if (local.get $show) (then (call $show_wheels)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $main (export "_start")
    (call $put_mem (i32.const 360) (i32.const 3))
    (call $put_mem (i32.const 256) (i32.const 26))
    (call $putc (i32.const 10))
    (call $put_mem (i32.const 368) (i32.const 3))
    (call $put_mem (i32.const 288) (i32.const 26))
    (call $putc (i32.const 10))
    (call $put_mem (i32.const 376) (i32.const 3))
    (call $put_mem (i32.const 320) (i32.const 28))
    (call $putc (i32.const 10))
    (call $chao (i32.const 320) (i32.const 1120) (i32.const 1) (i32.const 0))
    (call $put_mem (i32.const 384) (i32.const 3))
    (call $put_mem (i32.const 1120) (i32.const 28))
    (call $putc (i32.const 10))
    (call $putc (i32.const 10))
    (call $chao (i32.const 320) (i32.const 1152) (i32.const 1) (i32.const 1))
    (call $chao (i32.const 1120) (i32.const 1184) (i32.const 0) (i32.const 0))
    (call $putc (i32.const 10))
    (call $put_mem (i32.const 392) (i32.const 3))
    (call $put_mem (i32.const 1184) (i32.const 28))
    (call $putc (i32.const 10))
    (call $flush))
)
