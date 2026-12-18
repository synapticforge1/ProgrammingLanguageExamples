;; Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI: path_open + fd_readdir walk the fixture tree rsc/music below the preopened directory (fd 3, run with --dir .).
;; Rights asked for each directory: path_open and fd_readdir only (a directory opened with write rights fails with EISDIR).
;; Run: wat2wasm main_wasm.wat -o walk.wasm; wasmtime run --dir . walk.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_readdir"
    (func $fd_readdir (param i32 i32 i32 i64 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))

  (memory (export "memory") 4)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written    16..19  bytes used by fd_readdir    20..23  opened fd
  ;;   1024     "rsc/music" (9 bytes)   1040   ".mp3" (4 bytes)
  ;;   4096..   output buffer (flushed once at the end)
  ;;   16384..  table of the matches: (pointer, length) pairs of i32, up to 256
  ;;   32768..  the relative path of the folder being read, with a trailing "/" (prefix)
  ;;   36864..  store of the matching paths (bump allocated)
  ;;   65536..  fd_readdir buffers, 8192 bytes per depth: 24-byte dirent headers followed by the names
  (data (i32.const 1024) "rsc/music")
  (data (i32.const 1040) ".mp3")
  (global $out (mut i32) (i32.const 4096))
  (global $table i32 (i32.const 16384))
  (global $prefix i32 (i32.const 32768))
  (global $plen (mut i32) (i32.const 0))
  (global $sp (mut i32) (i32.const 36864))
  (global $count (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; copy n bytes from src to dst
  (func $copy (param $dst i32) (param $src i32) (param $n i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8 (i32.add (local.get $dst) (local.get $i))
                    (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; 1 when the name at (p, n) is "." or ".."
  (func $is_dots (param $p i32) (param $n i32) (result i32)
    (if (i32.eq (local.get $n) (i32.const 1))
      (then (return (i32.eq (i32.load8_u (local.get $p)) (i32.const 46)))))
    (if (i32.eq (local.get $n) (i32.const 2))
      (then (return (i32.and
        (i32.eq (i32.load8_u (local.get $p)) (i32.const 46))
        (i32.eq (i32.load8_u (i32.add (local.get $p) (i32.const 1))) (i32.const 46))))))
    (i32.const 0))

  ;; 1 when the name at (p, n) ends with ".mp3"
  (func $is_mp3 (param $p i32) (param $n i32) (result i32)
    (local $i i32)
    (if (i32.lt_u (local.get $n) (i32.const 4)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 4)))
        (if (i32.ne
              (i32.load8_u (i32.add (i32.add (local.get $p) (i32.sub (local.get $n) (i32.const 4))) (local.get $i)))
              (i32.load8_u (i32.add (i32.const 1040) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; byte-wise comparison: 1 when name (pa, na) sorts after name (pb, nb)
  (func $greater (param $pa i32) (param $na i32) (param $pb i32) (param $nb i32) (result i32)
    (local $i i32) (local $m i32) (local $a i32) (local $b i32)
    (local.set $m (select (local.get $na) (local.get $nb) (i32.lt_u (local.get $na) (local.get $nb))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $m)))
        (local.set $a (i32.load8_u (i32.add (local.get $pa) (local.get $i))))
        (local.set $b (i32.load8_u (i32.add (local.get $pb) (local.get $i))))
        (if (i32.ne (local.get $a) (local.get $b))
          (then (return (i32.gt_u (local.get $a) (local.get $b)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.gt_u (local.get $na) (local.get $nb)))

  ;; open the directory at path (p, n) below directory fd; returns the new fd, or -1 on error
  (func $open_dir (param $fd i32) (param $p i32) (param $n i32) (result i32)
    (if (i32.ne
          (call $path_open (local.get $fd) (i32.const 0) (local.get $p) (local.get $n)
                           (i32.const 2) (i64.const 24576) (i64.const 24576) (i32.const 0) (i32.const 20))
          (i32.const 0))
      (then (return (i32.const -1))))
    (i32.load (i32.const 20)))

  ;; walk the directory open as fd (recursion depth $depth), collecting the *.mp3 files into the table
  (func $walk (param $fd i32) (param $depth i32)
    (local $buf i32) (local $pos i32) (local $used i32) (local $len i32) (local $p i32) (local $type i32)
    (local $saved i32) (local $sub i32) (local $e i32) (local $start i32)
    (local.set $buf (i32.add (i32.const 65536) (i32.mul (local.get $depth) (i32.const 8192))))
    (if (i32.ne (call $fd_readdir (local.get $fd) (local.get $buf) (i32.const 8192) (i64.const 0) (i32.const 16))
                (i32.const 0))
      (then (return)))
    (local.set $used (i32.load (i32.const 16)))
    (block $parsed
      (loop $parse
        (br_if $parsed (i32.gt_u (i32.add (local.get $pos) (i32.const 24)) (local.get $used)))
        (local.set $len (i32.load (i32.add (i32.add (local.get $buf) (local.get $pos)) (i32.const 16))))
        (local.set $type (i32.load8_u (i32.add (i32.add (local.get $buf) (local.get $pos)) (i32.const 20))))
        (br_if $parsed (i32.gt_u (i32.add (i32.add (local.get $pos) (i32.const 24)) (local.get $len)) (local.get $used)))
        (local.set $p (i32.add (i32.add (local.get $buf) (local.get $pos)) (i32.const 24)))
        (if (i32.eqz (call $is_dots (local.get $p) (local.get $len)))
          (then
            (if (i32.eq (local.get $type) (i32.const 3))
              (then
                ;; a directory: extend the prefix with "name/", walk it, restore the prefix
                (local.set $saved (global.get $plen))
                (call $copy (i32.add (global.get $prefix) (global.get $plen)) (local.get $p) (local.get $len))
                (global.set $plen (i32.add (global.get $plen) (local.get $len)))
                (i32.store8 (i32.add (global.get $prefix) (global.get $plen)) (i32.const 47))
                (global.set $plen (i32.add (global.get $plen) (i32.const 1)))
                (local.set $sub (call $open_dir (local.get $fd) (local.get $p) (local.get $len)))
                (if (i32.ne (local.get $sub) (i32.const -1))
                  (then
                    (call $walk (local.get $sub) (i32.add (local.get $depth) (i32.const 1)))
                    (drop (call $fd_close (local.get $sub)))))
                (global.set $plen (local.get $saved)))
              (else
                (if (call $is_mp3 (local.get $p) (local.get $len))
                  (then
                    ;; a match: store prefix + name and add it to the table
                    (local.set $start (global.get $sp))
                    (call $copy (global.get $sp) (global.get $prefix) (global.get $plen))
                    (global.set $sp (i32.add (global.get $sp) (global.get $plen)))
                    (call $copy (global.get $sp) (local.get $p) (local.get $len))
                    (global.set $sp (i32.add (global.get $sp) (local.get $len)))
                    (local.set $e (i32.add (global.get $table) (i32.shl (global.get $count) (i32.const 3))))
                    (i32.store (local.get $e) (local.get $start))
                    (i32.store (i32.add (local.get $e) (i32.const 4)) (i32.sub (global.get $sp) (local.get $start)))
                    (global.set $count (i32.add (global.get $count) (i32.const 1)))))))))
        (local.set $pos (i32.add (i32.add (local.get $pos) (i32.const 24)) (local.get $len)))
        (br $parse))))

  (func $main (export "_start")
    (local $root i32) (local $i i32) (local $j i32) (local $e1 i32) (local $e2 i32)
    (local $tp i32) (local $tn i32) (local $p i32) (local $len i32) (local $k i32)
    (local.set $root (call $open_dir (i32.const 3) (i32.const 1024) (i32.const 9)))
    (if (i32.eq (local.get $root) (i32.const -1)) (then (return)))
    (call $walk (local.get $root) (i32.const 0))
    (drop (call $fd_close (local.get $root)))
    ;; insertion sort of the table
    (local.set $i (i32.const 1))
    (block $sorted
      (loop $outer
        (br_if $sorted (i32.ge_u (local.get $i) (global.get $count)))
        (local.set $j (local.get $i))
        (block $placed
          (loop $inner
            (br_if $placed (i32.eqz (local.get $j)))
            (local.set $e1 (i32.add (global.get $table) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 3))))
            (local.set $e2 (i32.add (global.get $table) (i32.shl (local.get $j) (i32.const 3))))
            (br_if $placed (i32.eqz (call $greater
              (i32.load (local.get $e1)) (i32.load (i32.add (local.get $e1) (i32.const 4)))
              (i32.load (local.get $e2)) (i32.load (i32.add (local.get $e2) (i32.const 4))))))
            (local.set $tp (i32.load (local.get $e1)))
            (local.set $tn (i32.load (i32.add (local.get $e1) (i32.const 4))))
            (i32.store (local.get $e1) (i32.load (local.get $e2)))
            (i32.store (i32.add (local.get $e1) (i32.const 4)) (i32.load (i32.add (local.get $e2) (i32.const 4))))
            (i32.store (local.get $e2) (local.get $tp))
            (i32.store (i32.add (local.get $e2) (i32.const 4)) (local.get $tn))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer)))
    ;; print one path per line
    (local.set $i (i32.const 0))
    (block $printed
      (loop $print
        (br_if $printed (i32.ge_u (local.get $i) (global.get $count)))
        (local.set $e1 (i32.add (global.get $table) (i32.shl (local.get $i) (i32.const 3))))
        (local.set $p (i32.load (local.get $e1)))
        (local.set $len (i32.load (i32.add (local.get $e1) (i32.const 4))))
        (local.set $k (i32.const 0))
        (block $named
          (loop $chars
            (br_if $named (i32.ge_u (local.get $k) (local.get $len)))
            (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $k))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $chars)))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $print)))
    (call $flush))
)
