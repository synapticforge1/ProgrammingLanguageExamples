;; Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write          8..11   bytes-written result
  ;;   16..63    scratch for int->text       128..    header text (27 bytes)
  ;;   256..     the text to encode (39 bytes)
  ;;   512..     freq: i32 x 128             1024..   nodes, 16 bytes each: weight, key, left, right
  ;;   2048..    queue: i32 node indexes     2304..   prefix buffer (bytes)
  ;;   2400..    lens: i32 x 128             3072..   codes: 32 bytes per symbol
  ;;   8192..    output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  (global $nnodes (mut i32) (i32.const 0))
  (global $qn (mut i32) (i32.const 0))

  (data (i32.const 128) "Symbol\09Weight\09Huffman Code\0a")
  (data (i32.const 256) "this is an example for huffman encoding")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $put_bytes (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; ---- nodes: 1024 + 16 * index ----
  (func $node_addr (param $n i32) (result i32)
    (i32.add (i32.const 1024) (i32.shl (local.get $n) (i32.const 4))))

  (func $new_node (param $weight i32) (param $key i32) (param $left i32) (param $right i32) (result i32)
    (local $n i32) (local $a i32)
    (local.set $n (global.get $nnodes))
    (global.set $nnodes (i32.add (local.get $n) (i32.const 1)))
    (local.set $a (call $node_addr (local.get $n)))
    (i32.store (local.get $a) (local.get $weight))
    (i32.store offset=4 (local.get $a) (local.get $key))
    (i32.store offset=8 (local.get $a) (local.get $left))
    (i32.store offset=12 (local.get $a) (local.get $right))
    (local.get $n))

  ;; 1 when node a comes before node b: lower weight, then lower first symbol
  (func $less (param $a i32) (param $b i32) (result i32)
    (local $pa i32) (local $pb i32)
    (local.set $pa (call $node_addr (local.get $a)))
    (local.set $pb (call $node_addr (local.get $b)))
    (if (result i32) (i32.ne (i32.load (local.get $pa)) (i32.load (local.get $pb)))
      (then (i32.lt_u (i32.load (local.get $pa)) (i32.load (local.get $pb))))
      (else (i32.lt_u (i32.load offset=4 (local.get $pa)) (i32.load offset=4 (local.get $pb))))))

  ;; ---- priority queue (a plain array; the least node is found by a scan) ----
  (func $enqueue (param $n i32)
    (i32.store (i32.add (i32.const 2048) (i32.shl (global.get $qn) (i32.const 2))) (local.get $n))
    (global.set $qn (i32.add (global.get $qn) (i32.const 1))))

  (func $dequeue (result i32)
    (local $i i32) (local $best i32) (local $result i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $scan
        (br_if $done (i32.ge_u (local.get $i) (global.get $qn)))
        (if (call $less
              (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2))))
              (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $best) (i32.const 2)))))
          (then (local.set $best (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    (local.set $result
      (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $best) (i32.const 2)))))
    (global.set $qn (i32.sub (global.get $qn) (i32.const 1)))
    (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $best) (i32.const 2)))
      (i32.load (i32.add (i32.const 2048) (i32.shl (global.get $qn) (i32.const 2)))))
    (local.get $result))

  ;; ---- walk the tree and put 0s and 1s ----
  (func $build_code (param $n i32) (param $depth i32)
    (local $a i32) (local $sym i32) (local $i i32)
    (local.set $a (call $node_addr (local.get $n)))
    (if (i32.lt_s (i32.load offset=8 (local.get $a)) (i32.const 0))
      (then
        ;; a leaf: copy the prefix into its code slot
        (local.set $sym (i32.load offset=4 (local.get $a)))
        (i32.store (i32.add (i32.const 2400) (i32.shl (local.get $sym) (i32.const 2))) (local.get $depth))
        (block $done
          (loop $copy
            (br_if $done (i32.ge_u (local.get $i) (local.get $depth)))
            (i32.store8
              (i32.add (i32.add (i32.const 3072) (i32.shl (local.get $sym) (i32.const 5))) (local.get $i))
              (i32.load8_u (i32.add (i32.const 2304) (local.get $i))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $copy)))
        (return)))
    (i32.store8 (i32.add (i32.const 2304) (local.get $depth)) (i32.const 48)) ;; '0'
    (call $build_code (i32.load offset=8 (local.get $a)) (i32.add (local.get $depth) (i32.const 1)))
    (i32.store8 (i32.add (i32.const 2304) (local.get $depth)) (i32.const 49)) ;; '1'
    (call $build_code (i32.load offset=12 (local.get $a)) (i32.add (local.get $depth) (i32.const 1))))

  (func (export "_start")
    (local $i i32) (local $c i32) (local $len i32) (local $lo i32) (local $hi i32) (local $f i32)
    ;; count the symbols of the text
    (block $counted
      (loop $count
        (br_if $counted (i32.ge_u (local.get $i) (i32.const 39)))
        (local.set $c (i32.load8_u (i32.add (i32.const 256) (local.get $i))))
        (i32.store (i32.add (i32.const 512) (i32.shl (local.get $c) (i32.const 2)))
          (i32.add (i32.load (i32.add (i32.const 512) (i32.shl (local.get $c) (i32.const 2)))) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $count)))
    ;; one leaf per symbol
    (local.set $c (i32.const 0))
    (block $leaves
      (loop $leaf
        (br_if $leaves (i32.ge_u (local.get $c) (i32.const 128)))
        (local.set $f (i32.load (i32.add (i32.const 512) (i32.shl (local.get $c) (i32.const 2)))))
        (if (i32.ne (local.get $f) (i32.const 0))
          (then (call $enqueue (call $new_node (local.get $f) (local.get $c) (i32.const -1) (i32.const -1)))))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br $leaf)))
    ;; merge the two least nodes until one is left
    (block $merged
      (loop $merge
        (br_if $merged (i32.le_u (global.get $qn) (i32.const 1)))
        (local.set $lo (call $dequeue))
        (local.set $hi (call $dequeue))
        (call $enqueue
          (call $new_node
            (i32.add
              (i32.load (call $node_addr (local.get $lo)))
              (i32.load (call $node_addr (local.get $hi))))
            (i32.load offset=4 (call $node_addr (local.get $lo)))
            (local.get $lo)
            (local.get $hi)))
        (br $merge)))
    (call $build_code (i32.load (i32.const 2048)) (i32.const 0))
    ;; shortest code first, then by symbol
    (call $put_bytes (i32.const 128) (i32.const 27))
    (local.set $len (i32.const 1))
    (block $all
      (loop $by_len
        (br_if $all (i32.ge_u (local.get $len) (i32.const 32)))
        (local.set $c (i32.const 0))
        (block $syms
          (loop $by_sym
            (br_if $syms (i32.ge_u (local.get $c) (i32.const 128)))
            (if (i32.eq
                  (i32.load (i32.add (i32.const 2400) (i32.shl (local.get $c) (i32.const 2))))
                  (local.get $len))
              (then
                (call $putc (local.get $c))
                (call $putc (i32.const 9))
                (call $putc (i32.const 9))
                (call $put_int (i32.load (i32.add (i32.const 512) (i32.shl (local.get $c) (i32.const 2)))))
                (call $putc (i32.const 9))
                (call $putc (i32.const 9))
                (call $put_bytes
                  (i32.add (i32.const 3072) (i32.shl (local.get $c) (i32.const 5)))
                  (local.get $len))
                (call $putc (i32.const 10))))
            (local.set $c (i32.add (local.get $c) (i32.const 1)))
            (br $by_sym)))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $by_len)))
    (call $flush)))
