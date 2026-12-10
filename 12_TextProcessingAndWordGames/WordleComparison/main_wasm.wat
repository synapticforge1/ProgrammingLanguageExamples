;; Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   512      answer code points (i32 each)     640  guess code points
  ;;   768      answer copy                       896  scores
  ;;   1024..   the 10 test pairs as NUL-terminated UTF-8 strings (answer, guess, answer, ...)
  ;;   2048..   fixed texts and the colour names
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024)
    "ALLOW\00" "LOLLY\00"
    "CHANT\00" "LATTE\00"
    "ROBIN\00" "ALERT\00"
    "ROBIN\00" "SONIC\00"
    "ROBIN\00" "ROBIN\00"
    "BULLY\00" "LOLLY\00"
    "ADAPT\00" "S\c3\85L\c3\85D\00"      ;; SÅLÅD (Å is C3 85)
    "Ukraine\00" "Ukra\c3\adne\00"       ;; Ukraíne (í is C3 AD)
    "BBAAB\00" "BBBBBAA\00"
    "BBAABBB\00" "AABBBAA\00")
  (data (i32.const 2048) "Target -> Guess -> Scores\0a\0a\00")
  (data (i32.const 2100) " -> \00")
  (data (i32.const 2110) ": Expected 5 character target.\0a\00")
  (data (i32.const 2150) ": Expected 5 character guess.\0a\00")
  (data (i32.const 2200) "gray\00" "amber\00" "green\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print a NUL-terminated string; returns the address after its NUL
  (func $put_str (param $p i32) (result i32) (local $b i32)
    (block $done
      (loop $next
        (local.set $b (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br_if $done (i32.eqz (local.get $b)))
        (call $putc (local.get $b))
        (br $next)))
    (local.get $p))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- helpers ----
  (func $ld (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $st (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; address after the NUL that ends the string at $p
  (func $skip (param $p i32) (result i32)
    (loop $next
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $next (i32.ne (i32.load8_u (i32.sub (local.get $p) (i32.const 1))) (i32.const 0))))
    (local.get $p))

  ;; decode UTF-8 (one and two byte sequences) to code points at $dst; returns the count
  (func $decode (param $src i32) (param $dst i32) (result i32) (local $n i32) (local $b i32) (local $cp i32)
    (block $done
      (loop $next
        (local.set $b (i32.load8_u (local.get $src)))
        (br_if $done (i32.eqz (local.get $b)))
        (if (i32.lt_u (local.get $b) (i32.const 128))
          (then
            (local.set $cp (local.get $b))
            (local.set $src (i32.add (local.get $src) (i32.const 1))))
          (else
            (local.set $cp
              (i32.or
                (i32.shl (i32.and (local.get $b) (i32.const 31)) (i32.const 6))
                (i32.and (i32.load8_u (i32.add (local.get $src) (i32.const 1))) (i32.const 63))))
            (local.set $src (i32.add (local.get $src) (i32.const 2)))))
        (call $st (local.get $dst) (local.get $n) (local.get $cp))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

  ;; 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
  ;; answer at 512, guess at 640, scores to 896
  (func $wordle (param $n i32) (local $i i32) (local $j i32)
    (local.set $i (i32.const 0))
    (loop $copy
      (call $st (i32.const 768) (local.get $i) (call $ld (i32.const 512) (local.get $i)))
      (call $st (i32.const 896) (local.get $i) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $copy (i32.lt_u (local.get $i) (local.get $n))))
    ;; pass 1: exact matches
    (local.set $i (i32.const 0))
    (loop $p1
      (if (i32.eq (call $ld (i32.const 640) (local.get $i)) (call $ld (i32.const 768) (local.get $i)))
        (then
          (call $st (i32.const 768) (local.get $i) (i32.const 0))
          (call $st (i32.const 896) (local.get $i) (i32.const 2))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $p1 (i32.lt_u (local.get $i) (local.get $n))))
    ;; pass 2: letters elsewhere in the answer
    (local.set $i (i32.const 0))
    (loop $p2
      (if (i32.ne (call $ld (i32.const 896) (local.get $i)) (i32.const 2))
        (then
          (local.set $j (i32.const 0))
          (block $found
            (loop $scan
              (if (i32.eq (call $ld (i32.const 768) (local.get $j)) (call $ld (i32.const 640) (local.get $i)))
                (then
                  (call $st (i32.const 768) (local.get $j) (i32.const 0))
                  (call $st (i32.const 896) (local.get $i) (i32.const 1))
                  (br $found)))
              (local.set $j (i32.add (local.get $j) (i32.const 1)))
              (br_if $scan (i32.lt_u (local.get $j) (local.get $n)))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $p2 (i32.lt_u (local.get $i) (local.get $n)))))

  ;; address of a colour name: gray at 2200, amber at 2205, green at 2211
  (func $name (param $k i32) (result i32)
    (if (result i32) (i32.eqz (local.get $k))
      (then (i32.const 2200))
      (else (if (result i32) (i32.eq (local.get $k) (i32.const 1))
        (then (i32.const 2205))
        (else (i32.const 2211))))))

  (func $report (param $sa i32) (param $sg i32) (local $i i32)
    (if (i32.ne (call $decode (local.get $sa) (i32.const 512)) (i32.const 5))
      (then
        (drop (call $put_str (local.get $sa)))
        (drop (call $put_str (i32.const 2110)))
        (return)))
    (if (i32.ne (call $decode (local.get $sg) (i32.const 640)) (i32.const 5))
      (then
        (drop (call $put_str (local.get $sg)))
        (drop (call $put_str (i32.const 2150)))
        (return)))
    (call $wordle (i32.const 5))
    (drop (call $put_str (local.get $sa)))
    (drop (call $put_str (i32.const 2100)))
    (drop (call $put_str (local.get $sg)))
    (drop (call $put_str (i32.const 2100)))
    (call $putc (i32.const 91)) ;; '['
    (local.set $i (i32.const 0))
    (loop $nums
      (if (i32.gt_u (local.get $i) (i32.const 0))
        (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
      (call $putc (i32.add (i32.const 48) (call $ld (i32.const 896) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $nums (i32.lt_u (local.get $i) (i32.const 5))))
    (call $putc (i32.const 93)) ;; ']'
    (drop (call $put_str (i32.const 2100)))
    (local.set $i (i32.const 0))
    (loop $names
      (if (i32.gt_u (local.get $i) (i32.const 0))
        (then (call $putc (i32.const 32))))
      (drop (call $put_str (call $name (call $ld (i32.const 896) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $names (i32.lt_u (local.get $i) (i32.const 5))))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $p i32) (local $k i32) (local $sg i32)
    (drop (call $put_str (i32.const 2048)))
    (local.set $p (i32.const 1024))
    (loop $pairs
      (local.set $sg (call $skip (local.get $p)))
      (call $report (local.get $p) (local.get $sg))
      (local.set $p (call $skip (local.get $sg)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $pairs (i32.lt_u (local.get $k) (i32.const 10))))
    (call $flush)))
