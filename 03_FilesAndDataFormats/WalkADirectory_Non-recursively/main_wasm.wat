;; Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI: path_open on rsc under the preopened directory (fd 3, run with --dir .), then fd_readdir; keeps the regular files whose names end in .mp3.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_readdir"
    (func $fd_readdir (param i32 i32 i32 i64 i32) (result i32)))

  (memory (export "memory") 2)
  (data (i32.const 2048) "rsc")                 ;; 3 bytes
  (data (i32.const 2064) ".mp3")                ;; 4 bytes
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written    16..19  bytes used by fd_readdir  20..23  fd of rsc
  ;;   4096..   output buffer (flushed once at the end)
  ;;   16384..  name table: (pointer, length) pairs of i32, up to 2048 names
  ;;   65536..  fd_readdir buffer (32768 bytes): 24-byte dirent headers followed by the names
  (global $out (mut i32) (i32.const 4096))
  (global $table i32 (i32.const 16384))
  (global $buf i32 (i32.const 65536))
  (global $count (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; 1 when the name at (p, n) ends with ".mp3"
  (func $ends_mp3 (param $p i32) (param $n i32) (result i32)
    (if (i32.lt_u (local.get $n) (i32.const 4)) (then (return (i32.const 0))))
    (i32.eq (i32.load (i32.sub (i32.add (local.get $p) (local.get $n)) (i32.const 4)))
            (i32.load (i32.const 2064))))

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

  (func $main (export "_start")
    (local $pos i32) (local $used i32) (local $len i32) (local $p i32)
    (local $i i32) (local $j i32) (local $e1 i32) (local $e2 i32) (local $tp i32) (local $tn i32) (local $k i32)
    ;; open rsc as a directory: oflags DIRECTORY = 2, rights fd_readdir = 1 << 14
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 3)
                       (i32.const 2) (i64.const 16384) (i64.const 0) (i32.const 0) (i32.const 20))
                (i32.const 0))
      (then (return)))
    (if (i32.ne (call $fd_readdir (i32.load (i32.const 20)) (global.get $buf) (i32.const 32768) (i64.const 0) (i32.const 16))
                (i32.const 0))
      (then (return)))
    (local.set $used (i32.load (i32.const 16)))
    ;; collect the names of the .mp3 files
    (block $parsed
      (loop $parse
        (br_if $parsed (i32.gt_u (i32.add (local.get $pos) (i32.const 24)) (local.get $used)))
        (local.set $len (i32.load (i32.add (i32.add (global.get $buf) (local.get $pos)) (i32.const 16))))
        (br_if $parsed (i32.gt_u (i32.add (i32.add (local.get $pos) (i32.const 24)) (local.get $len)) (local.get $used)))
        (local.set $p (i32.add (i32.add (global.get $buf) (local.get $pos)) (i32.const 24)))
        (if (i32.and (call $ends_mp3 (local.get $p) (local.get $len))
                     (i32.eq (i32.load8_u (i32.add (i32.add (global.get $buf) (local.get $pos)) (i32.const 20))) (i32.const 4))) ;; type 4 = regular file
          (then
            (i32.store (i32.add (global.get $table) (i32.shl (global.get $count) (i32.const 3))) (local.get $p))
            (i32.store (i32.add (i32.add (global.get $table) (i32.shl (global.get $count) (i32.const 3))) (i32.const 4))
                       (local.get $len))
            (global.set $count (i32.add (global.get $count) (i32.const 1)))))
        (local.set $pos (i32.add (i32.add (local.get $pos) (i32.const 24)) (local.get $len)))
        (br $parse)))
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
    ;; print one name per line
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
