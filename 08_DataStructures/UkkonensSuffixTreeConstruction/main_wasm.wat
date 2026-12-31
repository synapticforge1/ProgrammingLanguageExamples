;; Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Reads rsc/piDigits.txt from the preopened directory "."; timings go to stderr:
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  ;; Memory layout (bytes):
  ;;   0..7 iovec   8 count result   12 opened fd   16..23 clock result
  ;;   0x100 "rsc/piDigits.txt"   0x120 heading   0x160 " is: "   0x170 "No repeated substring"   0x190 closing line
  ;;   0x1c0 "  (this took "   0x1d0 "ms)\n"   0x200 the test strings (one per line, ends at a 0 byte)
  ;;   0x300 labels of the pi cases (32 bytes each)
  ;;   0x1000 stdout buffer   0x3000 stderr buffer
  ;;   0x10000 the file rsc/piDigits.txt (up to 102400 bytes)   0x30000 the text of the current tree (up to 100100 bytes)
  ;;   node arrays (i32 per node, up to 200004 nodes, 0xC4000 bytes each): START 0x50000, END 0x114000, LINK 0x1D8000, SIDX 0x29C000
  ;;   CHILD 0x360000: maxNodes * maxChar i32 slots; node 0 is the root, so a child slot of 0 means "no child" (780 pages hold it)
  (memory (export "memory") 780)
  (data (i32.const 0x100) "rsc/piDigits.txt")
  (data (i32.const 0x120) "Longest Repeated Substring in:\n\n")
  (data (i32.const 0x160) " is: ")
  (data (i32.const 0x170) "No repeated substring")
  (data (i32.const 0x190) "\nTimings are written to stderr.\n")
  (data (i32.const 0x1c0) "  (this took ")
  (data (i32.const 0x1d0) "ms)\n")
  (data (i32.const 0x200)
    "GEEKSFORGEEKS$\n" "AAAAAAAAAA$\n" "ABCDEFG$\n" "ABABABA$\n" "ATCGATCGA$\n" "banana$\n" "abcpqrabpqpq$\n" "pqrpqpqabab$\n")
  (data (i32.const 0x300) "first 1000 d.p. of Pi")
  (data (i32.const 0x320) "first 10000 d.p. of Pi")
  (data (i32.const 0x340) "first 100000 d.p. of Pi")

  (global $LEAF i32 (i32.const -2))            ;; an end of LEAF means "the current leafEnd"
  (global $FILE i32 (i32.const 0x10000))
  (global $TEXT i32 (i32.const 0x30000))
  (global $START i32 (i32.const 0x50000))
  (global $END i32 (i32.const 0x114000))
  (global $LINK i32 (i32.const 0x1D8000))
  (global $SIDX i32 (i32.const 0x29C000))
  (global $CHILD i32 (i32.const 0x360000))

  (global $out (mut i32) (i32.const 0x1000))
  (global $maxChar (mut i32) (i32.const 128))
  (global $size (mut i32) (i32.const 0))
  (global $nodeCount (mut i32) (i32.const 0))
  (global $root (mut i32) (i32.const 0))
  (global $lastNew (mut i32) (i32.const -1))
  (global $activeNode (mut i32) (i32.const 0))
  (global $activeEdge (mut i32) (i32.const -1))
  (global $activeLength (mut i32) (i32.const 0))
  (global $remaining (mut i32) (i32.const 0))
  (global $leafEnd (mut i32) (i32.const -1))
  (global $maxHeight (mut i32) (i32.const 0))
  (global $subStart (mut i32) (i32.const 0))

  ;; ---- output ----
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

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; writes [base, $out) to fd and resets $out to base
  (func $flush (param $fd i32) (param $base i32)
    (i32.store (i32.const 0) (local.get $base))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (local.get $base)))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (local.get $base)))

  ;; ---- node arrays ----
  (func $ld (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $st (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $ch (param $i i32) (result i32)
    (i32.load8_u (i32.add (global.get $TEXT) (local.get $i))))

  ;; index of child slot (node n, character c)
  (func $slot (param $n i32) (param $c i32) (result i32)
    (i32.add (i32.mul (local.get $n) (global.get $maxChar)) (local.get $c)))

  ;; ---- Ukkonen's algorithm ----
  (func $newNode (param $s i32) (param $e i32) (result i32)
    (local $n i32)
    (local.set $n (global.get $nodeCount))
    (global.set $nodeCount (i32.add (local.get $n) (i32.const 1)))
    (call $st (global.get $START) (local.get $n) (local.get $s))
    (call $st (global.get $END) (local.get $n) (local.get $e))
    (call $st (global.get $LINK) (local.get $n) (global.get $root))
    (call $st (global.get $SIDX) (local.get $n) (i32.const -1))
    (local.get $n))

  (func $edgeLength (param $n i32) (result i32)
    (local $e i32)
    (if (i32.eq (local.get $n) (global.get $root)) (then (return (i32.const 0))))
    (local.set $e (call $ld (global.get $END) (local.get $n)))
    (if (i32.eq (local.get $e) (global.get $LEAF)) (then (local.set $e (global.get $leafEnd))))
    (i32.add (i32.sub (local.get $e) (call $ld (global.get $START) (local.get $n))) (i32.const 1)))

  (func $walkDown (param $curr i32) (result i32)
    (local $len i32)
    (local.set $len (call $edgeLength (local.get $curr)))
    (if (i32.ge_s (global.get $activeLength) (local.get $len))
      (then
        (global.set $activeEdge (i32.add (global.get $activeEdge) (local.get $len)))
        (global.set $activeLength (i32.sub (global.get $activeLength) (local.get $len)))
        (global.set $activeNode (local.get $curr))
        (return (i32.const 1))))
    (i32.const 0))

  (func $extend (param $pos i32)
    (local $c i32) (local $idx i32) (local $next i32) (local $split i32)
    (local.set $c (call $ch (local.get $pos)))
    (global.set $leafEnd (local.get $pos))
    (global.set $remaining (i32.add (global.get $remaining) (i32.const 1)))
    (global.set $lastNew (i32.const -1))
    (block $done
      (loop $while
        (br_if $done (i32.le_s (global.get $remaining) (i32.const 0)))
        (if (i32.eqz (global.get $activeLength)) (then (global.set $activeEdge (local.get $pos))))
        (local.set $idx (call $slot (global.get $activeNode) (call $ch (global.get $activeEdge))))
        (local.set $next (call $ld (global.get $CHILD) (local.get $idx)))
        (if (i32.eqz (local.get $next))
          (then
            (call $st (global.get $CHILD) (local.get $idx) (call $newNode (local.get $pos) (global.get $LEAF)))
            (if (i32.ne (global.get $lastNew) (i32.const -1))
              (then
                (call $st (global.get $LINK) (global.get $lastNew) (global.get $activeNode))
                (global.set $lastNew (i32.const -1)))))
          (else
            (if (call $walkDown (local.get $next)) (then (br $while)))
            (if (i32.eq
                  (call $ch (i32.add (call $ld (global.get $START) (local.get $next)) (global.get $activeLength)))
                  (local.get $c))
              (then
                (if (i32.and (i32.ne (global.get $lastNew) (i32.const -1))
                             (i32.ne (global.get $activeNode) (global.get $root)))
                  (then
                    (call $st (global.get $LINK) (global.get $lastNew) (global.get $activeNode))
                    (global.set $lastNew (i32.const -1))))
                (global.set $activeLength (i32.add (global.get $activeLength) (i32.const 1)))
                (br $done)))
            (local.set $split
              (call $newNode
                (call $ld (global.get $START) (local.get $next))
                (i32.sub (i32.add (call $ld (global.get $START) (local.get $next)) (global.get $activeLength)) (i32.const 1))))
            (call $st (global.get $CHILD) (local.get $idx) (local.get $split))
            (call $st (global.get $CHILD) (call $slot (local.get $split) (local.get $c))
              (call $newNode (local.get $pos) (global.get $LEAF)))
            (call $st (global.get $START) (local.get $next)
              (i32.add (call $ld (global.get $START) (local.get $next)) (global.get $activeLength)))
            (call $st (global.get $CHILD)
              (call $slot (local.get $split) (call $ch (call $ld (global.get $START) (local.get $next))))
              (local.get $next))
            (if (i32.ne (global.get $lastNew) (i32.const -1))
              (then (call $st (global.get $LINK) (global.get $lastNew) (local.get $split))))
            (global.set $lastNew (local.get $split))))
        (global.set $remaining (i32.sub (global.get $remaining) (i32.const 1)))
        (if (i32.and (i32.eq (global.get $activeNode) (global.get $root)) (i32.gt_s (global.get $activeLength) (i32.const 0)))
          (then
            (global.set $activeLength (i32.sub (global.get $activeLength) (i32.const 1)))
            (global.set $activeEdge
              (i32.add (i32.sub (local.get $pos) (global.get $remaining)) (i32.const 1))))
          (else
            (if (i32.ne (global.get $activeNode) (global.get $root))
              (then (global.set $activeNode (call $ld (global.get $LINK) (global.get $activeNode)))))))
        (br $while))))

  (func $setIdx (param $n i32) (param $lh i32)
    (local $leaf i32) (local $i i32) (local $c i32)
    (local.set $leaf (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $maxChar)))
        (local.set $c (call $ld (global.get $CHILD) (call $slot (local.get $n) (local.get $i))))
        (if (i32.ne (local.get $c) (i32.const 0))
          (then
            (local.set $leaf (i32.const 0))
            (call $setIdx (local.get $c) (i32.add (local.get $lh) (call $edgeLength (local.get $c))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (local.get $leaf)
      (then (call $st (global.get $SIDX) (local.get $n) (i32.sub (global.get $size) (local.get $lh))))))

  ;; the text is already at $TEXT with $size set
  (func $build (param $alphabet i32)
    (local $maxNodes i32) (local $i i32)
    (global.set $maxChar (local.get $alphabet))
    (local.set $maxNodes (i32.add (i32.mul (global.get $size) (i32.const 2)) (i32.const 2)))
    (memory.fill (global.get $CHILD) (i32.const 0)
      (i32.shl (i32.mul (local.get $maxNodes) (local.get $alphabet)) (i32.const 2)))
    (global.set $nodeCount (i32.const 0))
    (global.set $root (i32.const 0))
    (global.set $root (call $newNode (i32.const -1) (i32.const -1)))
    (global.set $activeNode (global.get $root))
    (global.set $activeEdge (i32.const -1))
    (global.set $activeLength (i32.const 0))
    (global.set $remaining (i32.const 0))
    (global.set $leafEnd (i32.const -1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $size)))
        (call $extend (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $setIdx (global.get $root) (i32.const 0)))

  (func $doTraversal (param $n i32) (param $lh i32)
    (local $i i32) (local $c i32)
    (if (i32.eq (call $ld (global.get $SIDX) (local.get $n)) (i32.const -1))
      (then
        (block $done
          (loop $next
            (br_if $done (i32.ge_s (local.get $i) (global.get $maxChar)))
            (local.set $c (call $ld (global.get $CHILD) (call $slot (local.get $n) (local.get $i))))
            (if (i32.ne (local.get $c) (i32.const 0))
              (then (call $doTraversal (local.get $c) (i32.add (local.get $lh) (call $edgeLength (local.get $c))))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $next))))
      (else
        (if (i32.and
              (i32.gt_s (call $ld (global.get $SIDX) (local.get $n)) (i32.const -1))
              (i32.lt_s (global.get $maxHeight) (i32.sub (local.get $lh) (call $edgeLength (local.get $n)))))
          (then
            (global.set $maxHeight (i32.sub (local.get $lh) (call $edgeLength (local.get $n))))
            (global.set $subStart (call $ld (global.get $SIDX) (local.get $n))))))))

  ;; prints "  <label> is: <longest repeated substring>\n" for the tree just built
  (func $report (param $lp i32) (param $ll i32)
    (global.set $maxHeight (i32.const 0))
    (global.set $subStart (i32.const 0))
    (call $doTraversal (global.get $root) (i32.const 0))
    (call $putc (i32.const 32))
    (call $putc (i32.const 32))
    (call $put_str (local.get $lp) (local.get $ll))
    (call $put_str (i32.const 0x160) (i32.const 5))
    (if (i32.eqz (global.get $maxHeight))
      (then (call $put_str (i32.const 0x170) (i32.const 21)))
      (else (call $put_str (i32.add (global.get $TEXT) (global.get $subStart)) (global.get $maxHeight))))
    (call $putc (i32.const 10)))

  (func $now_ms (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1000) (i32.const 16)))
    (i64.div_u (i64.load (i32.const 16)) (i64.const 1000000)))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $total i32) (local $p i32) (local $len i32)
    (local $k i32) (local $number i32) (local $t0 i64) (local $saved i32)
    ;; read rsc/piDigits.txt (relative to preopened fd 3) into $FILE
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 0x100) (i32.const 16) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (unreachable)))
    (local.set $fd (i32.load (i32.const 12)))
    (block $eof
      (loop $read
        (i32.store (i32.const 0) (i32.add (global.get $FILE) (local.get $total)))
        (i32.store (i32.const 4) (i32.sub (i32.const 102400) (local.get $total)))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (local.set $n (i32.load (i32.const 8)))
        (br_if $eof (i32.eqz (local.get $n)))
        (local.set $total (i32.add (local.get $total) (local.get $n)))
        (br $read)))
    (drop (call $fd_close (local.get $fd)))

    (call $put_str (i32.const 0x120) (i32.const 32))

    ;; the test strings, one per line from 0x200
    (local.set $p (i32.const 0x200))
    (block $tests_done
      (loop $tests
        (br_if $tests_done (i32.eqz (i32.load8_u (local.get $p))))
        (local.set $len (i32.const 0))
        (block $eol
          (loop $scan
            (br_if $eol (i32.eq (i32.load8_u (i32.add (local.get $p) (local.get $len))) (i32.const 10)))
            (local.set $len (i32.add (local.get $len) (i32.const 1)))
            (br $scan)))
        (memory.copy (global.get $TEXT) (local.get $p) (local.get $len))
        (global.set $size (local.get $len))
        (call $build (i32.const 128))
        (call $report (global.get $TEXT) (local.get $len))
        (local.set $p (i32.add (i32.add (local.get $p) (local.get $len)) (i32.const 1)))
        (br $tests)))
    (call $putc (i32.const 10))

    ;; the first 1000, 10000 and 100000 decimals of pi, then '$'
    (local.set $number (i32.const 1000))
    (block $pi_done
      (loop $pi
        (br_if $pi_done (i32.ge_s (local.get $k) (i32.const 3)))
        (local.set $t0 (call $now_ms))
        (memory.copy (global.get $TEXT) (global.get $FILE) (local.get $number))
        (i32.store8 (i32.add (global.get $TEXT) (local.get $number)) (i32.const 36))
        (global.set $size (i32.add (local.get $number) (i32.const 1)))
        (call $build (i32.const 58))
        (call $report (i32.add (i32.const 0x300) (i32.shl (local.get $k) (i32.const 5)))
                      (i32.add (i32.const 21) (local.get $k)))
        ;; the time goes to stderr
        (local.set $saved (global.get $out))
        (global.set $out (i32.const 0x3000))
        (call $put_str (i32.const 0x1c0) (i32.const 13))
        (call $put_int (i32.wrap_i64 (i64.sub (call $now_ms) (local.get $t0))))
        (call $put_str (i32.const 0x1d0) (i32.const 4))
        (call $flush (i32.const 2) (i32.const 0x3000))
        (global.set $out (local.get $saved))
        (local.set $number (i32.mul (local.get $number) (i32.const 10)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $pi)))
    (call $put_str (i32.const 0x190) (i32.const 32))
    (call $flush (i32.const 1) (i32.const 0x1000)))
)
