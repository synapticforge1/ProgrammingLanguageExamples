;; Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run --dir . main_wasm.wasm (after wat2wasm)
;; Instead of a map keyed by the sorted letters, each word is compared with the earlier words of the same length.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 16)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result   12..15  opened fd
  ;;   16..63   scratch for int->text   1024..2047  letter counts (256 x i32)   2048.. string constants
  ;;   8192..   output buffer (flushed once at the end)
  ;;   65536..  file contents   393216.. word start addresses (i32)   524288.. word lengths (i32)
  (global $out (mut i32) (i32.const 8192))
  (global $starts i32 (i32.const 393216))
  (global $lens i32 (i32.const 524288))
  ;; The dictionary is read through the WASI preopened directory (fd 3 = ".", granted by wasmtime --dir .)
  (data (i32.const 2048) "\72\73\63\2f\75\6e\69\78\64\69\63\74\2e\74\78\74") ;; "rsc/unixdict.txt"
  (data (i32.const 2064) "\45\72\72\6f\72\3a\20\43\6f\75\6c\64\20\6e\6f\74\20\66\69\6e\64\20\74\68\65\20\66\69\6c\65\20\61\74\20\72\73\63\2f\75\6e\69\78\64\69\63\74\2e\74\78\74\0a") ;; "Error: Could not find the file at rsc/unixdict.txt\n"

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; read whole file into memory at 65536; returns byte count or -1 on error
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 16)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 65536) (local.get $total)))
      (i32.store (i32.const 4) (i32.const 65536))
      (if (i32.ne (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)) (i32.const 0))
        (then (return (i32.const -1))))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.gt_u (local.get $n) (i32.const 0))))
    (local.get $total))

  ;; 1 when no position holds the same byte in both words (equal lengths assumed)
  (func $deranged (param $a i32) (param $b i32) (param $len i32) (result i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (if (i32.eq (i32.load8_u (i32.add (local.get $a) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $b) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; 1 when both words hold the same multiset of bytes (equal lengths assumed)
  (func $anagram (param $a i32) (param $b i32) (param $len i32) (result i32) (local $i i32) (local $p i32)
    (local.set $i (i32.const 0))
    (block $zdone
      (loop $zero
        (br_if $zdone (i32.ge_u (local.get $i) (i32.const 256)))
        (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $zero)))
    (local.set $i (i32.const 0))
    (block $cdone
      (loop $count
        (br_if $cdone (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $p (i32.add (i32.const 1024)
          (i32.shl (i32.load8_u (i32.add (local.get $a) (local.get $i))) (i32.const 2))))
        (i32.store (local.get $p) (i32.add (i32.load (local.get $p)) (i32.const 1)))
        (local.set $p (i32.add (i32.const 1024)
          (i32.shl (i32.load8_u (i32.add (local.get $b) (local.get $i))) (i32.const 2))))
        (i32.store (local.get $p) (i32.sub (i32.load (local.get $p)) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $count)))
    (local.set $i (i32.const 0))
    (block $vdone
      (loop $verify
        (br_if $vdone (i32.ge_u (local.get $i) (i32.const 256)))
        (if (i32.ne (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))) (i32.const 0))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $verify)))
    (i32.const 1))

  (func (export "_start")
    (local $size i32) (local $pos i32) (local $start i32) (local $n i32)
    (local $k i32) (local $c i32) (local $len i32) (local $best i32) (local $w1 i32) (local $w2 i32)
    (local.set $size (call $read_file))
    (if (i32.lt_s (local.get $size) (i32.const 0))
      (then
        (call $put_str (i32.const 2064) (i32.const 51))
        (call $flush)
        (return)))
    (local.set $size (i32.add (local.get $size) (i32.const 65536)))   ;; end address
    (local.set $pos (i32.const 65536))
    ;; split the file into words (runs of bytes > 32)
    (block $done
      (loop $next
        (block $skipped
          (loop $skip
            (br_if $skipped (i32.ge_u (local.get $pos) (local.get $size)))
            (br_if $skipped (i32.gt_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $skip)))
        (br_if $done (i32.ge_u (local.get $pos) (local.get $size)))
        (local.set $start (local.get $pos))
        (block $scanned
          (loop $scan
            (br_if $scanned (i32.ge_u (local.get $pos) (local.get $size)))
            (br_if $scanned (i32.le_u (i32.load8_u (local.get $pos)) (i32.const 32)))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (br $scan)))
        (i32.store (i32.add (global.get $starts) (i32.shl (local.get $n) (i32.const 2))) (local.get $start))
        (i32.store (i32.add (global.get $lens) (i32.shl (local.get $n) (i32.const 2)))
                   (i32.sub (local.get $pos) (local.get $start)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    ;; for each word that could beat the record, look for an earlier deranged anagram
    (local.set $w1 (i32.const -1))
    (block $kdone
      (loop $knext
        (br_if $kdone (i32.ge_u (local.get $k) (local.get $n)))
        (local.set $len (i32.load (i32.add (global.get $lens) (i32.shl (local.get $k) (i32.const 2)))))
        (if (i32.gt_u (local.get $len) (local.get $best))
          (then
            (local.set $c (i32.const 0))
            (block $cdone
              (loop $cnext
                (br_if $cdone (i32.ge_u (local.get $c) (local.get $k)))
                (if (i32.eq (i32.load (i32.add (global.get $lens) (i32.shl (local.get $c) (i32.const 2))))
                            (local.get $len))
                  (then
                    (if (call $deranged
                          (i32.load (i32.add (global.get $starts) (i32.shl (local.get $c) (i32.const 2))))
                          (i32.load (i32.add (global.get $starts) (i32.shl (local.get $k) (i32.const 2))))
                          (local.get $len))
                      (then
                        (if (call $anagram
                              (i32.load (i32.add (global.get $starts) (i32.shl (local.get $c) (i32.const 2))))
                              (i32.load (i32.add (global.get $starts) (i32.shl (local.get $k) (i32.const 2))))
                              (local.get $len))
                          (then
                            (local.set $best (local.get $len))
                            (local.set $w1 (local.get $c))
                            (local.set $w2 (local.get $k))
                            (br $cdone)))))))
                (local.set $c (i32.add (local.get $c) (i32.const 1)))
                (br $cnext)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $knext)))
    (if (i32.ge_s (local.get $w1) (i32.const 0))
      (then
        (call $put_str (i32.load (i32.add (global.get $starts) (i32.shl (local.get $w1) (i32.const 2))))
                       (i32.load (i32.add (global.get $lens) (i32.shl (local.get $w1) (i32.const 2)))))
        (call $putc (i32.const 32))
        (call $put_str (i32.load (i32.add (global.get $starts) (i32.shl (local.get $w2) (i32.const 2))))
                       (i32.load (i32.add (global.get $lens) (i32.shl (local.get $w2) (i32.const 2)))))
        (call $putc (i32.const 10))))
    (call $flush)))
