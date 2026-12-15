;; Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no regex library: this is a small hand-written matcher for exactly the two patterns used,
;; "string$" (literal suffix) and " a " (literal text), not a regular expression engine.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7  iovec for fd_write   8..11  bytes-written result
  ;;   1024  "This is a string" (16)   1040 "string" (6)   1048 " a " (3)
  ;;   1056  " another " (9)   1072 "Ends with string.\n" (18)
  ;;   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 1024) "This is a string")
  (data (i32.const 1040) "string")
  (data (i32.const 1048) " a ")
  (data (i32.const 1056) " another ")
  (data (i32.const 1072) "Ends with string.\0a")

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (global.get $out) (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (global.set $out (i32.add (global.get $out) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; 1 when the bytes at $a (length $n) equal the bytes at $b (same length)
  (func $same (param $a i32) (param $b i32) (param $n i32) (result i32) (local $i i32)
    (block $bad
      (loop $next
        (if (i32.ge_u (local.get $i) (local.get $n)) (then (return (i32.const 1))))
        (br_if $bad (i32.ne
          (i32.load8_u (i32.add (local.get $a) (local.get $i)))
          (i32.load8_u (i32.add (local.get $b) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; pattern "<lit>$": 1 when the subject (s, sn) ends with the literal (l, ln)
  (func $match_suffix (param $s i32) (param $sn i32) (param $l i32) (param $ln i32) (result i32)
    (if (i32.lt_u (local.get $sn) (local.get $ln)) (then (return (i32.const 0))))
    (call $same
      (i32.add (local.get $s) (i32.sub (local.get $sn) (local.get $ln)))
      (local.get $l) (local.get $ln)))

  ;; first match of the literal (l, ln) in the subject (s, sn): its offset, or -1
  (func $search_literal (param $s i32) (param $sn i32) (param $l i32) (param $ln i32) (result i32)
    (local $i i32)
    (if (i32.lt_u (local.get $sn) (local.get $ln)) (then (return (i32.const -1))))
    (block $none
      (loop $next
        (br_if $none (i32.gt_u (i32.add (local.get $i) (local.get $ln)) (local.get $sn)))
        (if (call $same (i32.add (local.get $s) (local.get $i)) (local.get $l) (local.get $ln))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  (func $main (export "_start") (local $so i32)
    (if (call $match_suffix (i32.const 1024) (i32.const 16) (i32.const 1040) (i32.const 6))
      (then (call $put_str (i32.const 1072) (i32.const 18))))

    (local.set $so (call $search_literal (i32.const 1024) (i32.const 16) (i32.const 1048) (i32.const 3)))
    (if (i32.ge_s (local.get $so) (i32.const 0))
      (then
        (call $put_str (i32.const 1024) (local.get $so))
        (call $put_str (i32.const 1056) (i32.const 9))
        (call $put_str
          (i32.add (i32.const 1024) (i32.add (local.get $so) (i32.const 3)))
          (i32.sub (i32.const 16) (i32.add (local.get $so) (i32.const 3)))))
      (else (call $put_str (i32.const 1024) (i32.const 16))))
    (i32.store8 (global.get $out) (i32.const 10))
    (global.set $out (i32.add (global.get $out) (i32.const 1)))
    (call $flush)))
