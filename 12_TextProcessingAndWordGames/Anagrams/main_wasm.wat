;; Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/unixdict.txt through path_open on the preopened
;; directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 40)
  ;; Memory layout:
  ;;   0..7      iovec                  8..11  byte count result    12..15  opened fd
  ;;   128..     the path "rsc/unixdict.txt" (16 bytes)
  ;;   4096..    output buffer (flushed once at the end)
  ;;   0x10000   the file text (up to 256 KB)
  ;;   0x60000   word start offsets (i32 per word)     0x80000  word lengths (i32)
  ;;   0xA0000   leader: index of the first word with the same key (i32)
  ;;   0xC0000   group size, stored at the leader (i32)
  ;;   0xE0000   hash table, 65536 slots of (word index + 1), 0 = empty
  ;;   0x120000  keys: the letters of each word sorted, in 32-byte slots (zero padded)
  (global $out (mut i32) (i32.const 4096))
  (global $file i32 (i32.const 0x10000))
  (global $starts i32 (i32.const 0x60000))
  (global $lens i32 (i32.const 0x80000))
  (global $leader i32 (i32.const 0xA0000))
  (global $size i32 (i32.const 0xC0000))
  (global $table i32 (i32.const 0xE0000))
  (global $keys i32 (i32.const 0x120000))

  (data (i32.const 128) "rsc/unixdict.txt")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; word $w as 'text'
  (func $put_word (param $w i32) (local $p i32) (local $e i32)
    (call $putc (i32.const 39))
    (local.set $p (i32.load (i32.add (global.get $starts) (i32.shl (local.get $w) (i32.const 2)))))
    (local.set $e (i32.add (local.get $p)
      (i32.load (i32.add (global.get $lens) (i32.shl (local.get $w) (i32.const 2))))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (i32.add (global.get $file) (local.get $p))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 39)))

  ;; ---- reading the file: returns its length ----
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 128) (i32.const 16) (i32.const 0)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 0))))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $more
        (i32.store (i32.const 0) (i32.add (global.get $file) (local.get $total)))
        (i32.store (i32.const 4) (i32.sub (i32.const 0x40000) (local.get $total)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $total (i32.add (local.get $total) (local.get $n)))
        (br $more)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $total))

  ;; split the text into words; returns the word count
  (func $split (param $total i32) (result i32)
    (local $i i32) (local $s i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.gt_u (local.get $i) (local.get $total)))
        (if (i32.or (i32.eq (local.get $i) (local.get $total))
                    (i32.eq (i32.load8_u (i32.add (global.get $file) (local.get $i))) (i32.const 10)))
          (then
            (if (i32.gt_u (local.get $i) (local.get $s))
              (then
                (i32.store (i32.add (global.get $starts) (i32.shl (local.get $n) (i32.const 2))) (local.get $s))
                (i32.store (i32.add (global.get $lens) (i32.shl (local.get $n) (i32.const 2)))
                  (i32.sub (local.get $i) (local.get $s)))
                (local.set $n (i32.add (local.get $n) (i32.const 1)))))
            (local.set $s (i32.add (local.get $i) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $n))

  ;; build the sorted-letters key of word $w (insertion sort); returns the FNV-1a hash of the key
  (func $make_key (param $w i32) (result i32)
    (local $k i32) (local $s i32) (local $len i32) (local $i i32) (local $j i32) (local $c i32) (local $h i32)
    (local.set $k (i32.add (global.get $keys) (i32.shl (local.get $w) (i32.const 5))))
    (local.set $s (i32.add (global.get $file)
      (i32.load (i32.add (global.get $starts) (i32.shl (local.get $w) (i32.const 2))))))
    (local.set $len (i32.load (i32.add (global.get $lens) (i32.shl (local.get $w) (i32.const 2)))))
    (memory.copy (local.get $k) (local.get $s) (local.get $len))
    (local.set $i (i32.const 1))
    (block $sorted
      (loop $outer
        (br_if $sorted (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $k) (local.get $i))))
        (local.set $j (local.get $i))
        (block $placed
          (loop $shift
            (br_if $placed (i32.eqz (local.get $j)))
            (br_if $placed (i32.le_u
              (i32.load8_u (i32.add (local.get $k) (i32.sub (local.get $j) (i32.const 1))))
              (local.get $c)))
            (i32.store8 (i32.add (local.get $k) (local.get $j))
              (i32.load8_u (i32.add (local.get $k) (i32.sub (local.get $j) (i32.const 1)))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $shift)))
        (i32.store8 (i32.add (local.get $k) (local.get $j)) (local.get $c))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer)))
    (local.set $h (i32.const 0x811c9dc5))
    (local.set $i (i32.const 0))
    (block $hashed
      (loop $hash
        (br_if $hashed (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $h (i32.mul
          (i32.xor (local.get $h) (i32.load8_u (i32.add (local.get $k) (local.get $i))))
          (i32.const 0x01000193)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $hash)))
    (local.get $h))

  ;; are the 32-byte keys of words $a and $b equal?
  (func $keys_equal (param $a i32) (param $b i32) (result i32)
    (local $pa i32) (local $pb i32) (local $i i32)
    (local.set $pa (i32.add (global.get $keys) (i32.shl (local.get $a) (i32.const 5))))
    (local.set $pb (i32.add (global.get $keys) (i32.shl (local.get $b) (i32.const 5))))
    (block $differ
      (loop $next
        (br_if $differ (i32.ne
          (i32.load (i32.add (local.get $pa) (local.get $i)))
          (i32.load (i32.add (local.get $pb) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 4)))
        (br_if $next (i32.lt_u (local.get $i) (i32.const 32)))
        (return (i32.const 1))))
    (i32.const 0))

  (func (export "_start")
    (local $n i32) (local $w i32) (local $slot i32) (local $e i32) (local $lead i32)
    (local $max i32) (local $c i32) (local $j i32) (local $first i32)
    (local.set $n (call $split (call $read_file)))
    ;; group the words by key, in a hash table of first-seen words
    (block $grouped
      (loop $next_word
        (br_if $grouped (i32.ge_u (local.get $w) (local.get $n)))
        (local.set $slot (i32.and (call $make_key (local.get $w)) (i32.const 0xFFFF)))
        (block $found
          (loop $probe
            (local.set $e (i32.load (i32.add (global.get $table) (i32.shl (local.get $slot) (i32.const 2)))))
            (if (i32.eqz (local.get $e))
              (then
                (i32.store (i32.add (global.get $table) (i32.shl (local.get $slot) (i32.const 2)))
                  (i32.add (local.get $w) (i32.const 1)))
                (local.set $lead (local.get $w))
                (br $found)))
            (if (call $keys_equal (i32.sub (local.get $e) (i32.const 1)) (local.get $w))
              (then
                (local.set $lead (i32.sub (local.get $e) (i32.const 1)))
                (br $found)))
            (local.set $slot (i32.and (i32.add (local.get $slot) (i32.const 1)) (i32.const 0xFFFF)))
            (br $probe)))
        (i32.store (i32.add (global.get $leader) (i32.shl (local.get $w) (i32.const 2))) (local.get $lead))
        (local.set $c (i32.add
          (i32.load (i32.add (global.get $size) (i32.shl (local.get $lead) (i32.const 2))))
          (i32.const 1)))
        (i32.store (i32.add (global.get $size) (i32.shl (local.get $lead) (i32.const 2))) (local.get $c))
        (if (i32.gt_u (local.get $c) (local.get $max)) (then (local.set $max (local.get $c))))
        (local.set $w (i32.add (local.get $w) (i32.const 1)))
        (br $next_word)))
    ;; print the groups of the largest size, in first-seen order
    (local.set $w (i32.const 0))
    (block $printed
      (loop $next_group
        (br_if $printed (i32.ge_u (local.get $w) (local.get $n)))
        (if (i32.and
              (i32.eq (i32.load (i32.add (global.get $leader) (i32.shl (local.get $w) (i32.const 2)))) (local.get $w))
              (i32.eq (i32.load (i32.add (global.get $size) (i32.shl (local.get $w) (i32.const 2)))) (local.get $max)))
          (then
            (call $putc (i32.const 91)) ;; '['
            (local.set $first (i32.const 1))
            (local.set $j (local.get $w))
            (block $group_done
              (loop $members
                (br_if $group_done (i32.ge_u (local.get $j) (local.get $n)))
                (if (i32.eq (i32.load (i32.add (global.get $leader) (i32.shl (local.get $j) (i32.const 2)))) (local.get $w))
                  (then
                    (if (i32.eqz (local.get $first))
                      (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ", "
                    (local.set $first (i32.const 0))
                    (call $put_word (local.get $j))))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br $members)))
            (call $putc (i32.const 93)) ;; ']'
            (call $putc (i32.const 10))))
        (local.set $w (i32.add (local.get $w) (i32.const 1)))
        (br $next_group)))
    (call $flush)))
