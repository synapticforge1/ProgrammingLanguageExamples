;; Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write        8..11   bytes-written result
  ;;   256..390  the 27 five-letter codes ('a'..'z', then ' ' as the 27th), 5 bytes each
  ;;   512..554  the plaintext (43 bytes)
  ;;   1024..    the cover message (445 bytes)
  ;;   2048..    the plaintext as A/B letters (215 bytes)
  ;;   3072..    the cipher text (cover message with the letter case set)
  ;;   4096..    the A/B letters read back from the cipher text
  ;;   6144..    the two label strings
  ;;   8192..    output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  (global $codes i32 (i32.const 256))
  (global $plain i32 (i32.const 512))
  (global $plen i32 (i32.const 43))
  (global $msg i32 (i32.const 1024))
  (global $mlen i32 (i32.const 445))
  (global $et i32 (i32.const 2048))
  (global $ct i32 (i32.const 3072))
  (global $bits i32 (i32.const 4096))

  ;; a..z = AAAAA AAAAB AAABA AAABB AABAA AABAB AABBA AABBB ABAAA ABAAB ABABA ABABB ABBAA
  ;;        ABBAB ABBBA ABBBB BAAAA BAAAB BAABA BAABB BABAA BABAB BABBA BABBB BBAAA BBAAB, ' ' = BBBAA
  (data (i32.const 256) "AAAAAAAAABAAABAAAABBAABAAAABABAABBAAABBBABAAAABAABABABAABABBABBAAABBABABBBAABBBBBAAAABAAABBAABABAABBBABAABABABBABBABABBBBBAAABBAABBBBAA")
  (data (i32.const 512) "the quick brown fox jumps over the lazy dog")
  (data (i32.const 1024) "bacon's cipher is a method of steganography created by francis bacon. this task is to implement a program for encryption and decryption of plaintext using the simple alphabet of the baconian cipher or some other kind of representation of this alphabet (make anything signify anything). the baconian alphabet may optionally be extended to encode all lower case characters individually and/or adding a few punctuation characters such as the space.")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; write n bytes starting at p
  (func $put_bytes (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; ---- character helpers ----
  (func $to_lower (param $c i32) (result i32)
    (if (result i32) (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
      (then (i32.add (local.get $c) (i32.const 32)))
      (else (local.get $c))))

  (func $is_lower (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122))))

  (func $is_upper (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90))))

  ;; ---- the cipher ----
  ;; Hides the plaintext in the case of the cover message; returns the cipher text length.
  (func $bacon_encode (result i32)
    (local $i i32) (local $k i32) (local $c i32) (local $idx i32) (local $elen i32)
    (local $count i32) (local $j i32) (local $m i32)
    ;; plaintext -> A/B letters
    (block $pdone
      (loop $pnext
        (br_if $pdone (i32.ge_u (local.get $i) (global.get $plen)))
        (local.set $c (call $to_lower (i32.load8_u (i32.add (global.get $plain) (local.get $i)))))
        (local.set $idx (i32.const 26))
        (if (call $is_lower (local.get $c))
          (then (local.set $idx (i32.sub (local.get $c) (i32.const 97)))))
        (local.set $m (i32.add (global.get $codes) (i32.mul (local.get $idx) (i32.const 5))))
        (local.set $j (i32.const 0))
        (block $cdone
          (loop $cnext
            (br_if $cdone (i32.ge_u (local.get $j) (i32.const 5)))
            (i32.store8 (i32.add (global.get $et) (i32.add (local.get $k) (local.get $j)))
              (i32.load8_u (i32.add (local.get $m) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $cnext)))
        (local.set $k (i32.add (local.get $k) (i32.const 5)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $pnext)))
    (local.set $elen (local.get $k))
    ;; hide the A/B letters in the case of the cover message: 'A' lower case, 'B' upper case
    (local.set $i (i32.const 0))
    (local.set $j (i32.const 0))
    (block $mdone
      (loop $mnext
        (br_if $mdone (i32.ge_u (local.get $i) (global.get $mlen)))
        (local.set $c (call $to_lower (i32.load8_u (i32.add (global.get $msg) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (if (call $is_lower (local.get $c))
          (then
            (if (i32.eq (i32.load8_u (i32.add (global.get $et) (local.get $count))) (i32.const 66))
              (then (local.set $c (i32.sub (local.get $c) (i32.const 32)))))
            (i32.store8 (i32.add (global.get $ct) (local.get $j)) (local.get $c))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (local.set $count (i32.add (local.get $count) (i32.const 1)))
            (br_if $mdone (i32.eq (local.get $count) (local.get $elen))))
          (else
            (i32.store8 (i32.add (global.get $ct) (local.get $j)) (local.get $c))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))))
        (br $mnext)))
    (local.get $j))

  ;; Reads the case of the cipher text (n bytes) back into letters and prints them.
  (func $bacon_decode (param $n i32)
    (local $i i32) (local $c i32) (local $blen i32) (local $q i32) (local $k i32) (local $j i32) (local $same i32)
    (block $bdone
      (loop $bnext
        (br_if $bdone (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $c (i32.load8_u (i32.add (global.get $ct) (local.get $i))))
        (if (call $is_lower (local.get $c))
          (then
            (i32.store8 (i32.add (global.get $bits) (local.get $blen)) (i32.const 65))
            (local.set $blen (i32.add (local.get $blen) (i32.const 1)))))
        (if (call $is_upper (local.get $c))
          (then
            (i32.store8 (i32.add (global.get $bits) (local.get $blen)) (i32.const 66))
            (local.set $blen (i32.add (local.get $blen) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $bnext)))
    ;; five letters at a time: find the matching code
    (block $qdone
      (loop $qnext
        (br_if $qdone (i32.gt_u (i32.add (local.get $q) (i32.const 5)) (local.get $blen)))
        (local.set $k (i32.const 0))
        (block $kdone
          (loop $knext
            (br_if $kdone (i32.ge_u (local.get $k) (i32.const 27)))
            (local.set $same (i32.const 1))
            (local.set $j (i32.const 0))
            (block $jdone
              (loop $jnext
                (br_if $jdone (i32.ge_u (local.get $j) (i32.const 5)))
                (if (i32.ne
                      (i32.load8_u (i32.add (global.get $codes) (i32.add (i32.mul (local.get $k) (i32.const 5)) (local.get $j))))
                      (i32.load8_u (i32.add (global.get $bits) (i32.add (local.get $q) (local.get $j)))))
                  (then (local.set $same (i32.const 0))))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br $jnext)))
            (if (local.get $same)
              (then
                (if (i32.eq (local.get $k) (i32.const 26))
                  (then (call $putc (i32.const 32)))
                  (else (call $putc (i32.add (i32.const 97) (local.get $k)))))
                (br $kdone)))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $knext)))
        (local.set $q (i32.add (local.get $q) (i32.const 5)))
        (br $qnext))))

  (data (i32.const 6144) "Cipher text ->\0a")
  (data (i32.const 6176) "\0aHidden text ->\0a")

  (func $main (export "_start") (local $n i32)
    (call $put_bytes (i32.const 6144) (i32.const 15))
    (local.set $n (call $bacon_encode))
    (call $put_bytes (global.get $ct) (local.get $n))
    (call $putc (i32.const 10))
    (call $put_bytes (i32.const 6176) (i32.const 16))
    (call $bacon_decode (local.get $n))
    (call $putc (i32.const 10))
    (call $flush))
)
