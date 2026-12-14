;; Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   960..    vertex names "abcdef"   1024.. the 9 edges, 3 bytes each: start, end, cost
  ;;   2048..   dist (6 x i32)          2112.. prev (6 x i32)
  ;;   2176..   visited (6 x i32)       2240.. path, collected from the destination back (6 x i32)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $inf i32 (i32.const 1000000000))

  (data (i32.const 960) "abcdef")
  ;; Directed graph from the task, a=0 b=1 c=2 d=3 e=4 f=5:
  ;; a-b 7, a-c 9, a-f 14, b-c 10, b-d 15, c-d 11, c-f 2, d-e 6, e-f 9
  (data (i32.const 1024)
    "\00\01\07" "\00\02\09" "\00\05\0e"
    "\01\02\0a" "\01\03\0f" "\02\03\0b"
    "\02\05\02" "\03\04\06" "\04\05\09")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- i32 arrays: base + index * 4 ----
  (func $ld (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $st (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; ---- the algorithm: returns the number of vertices stored in the path array ----
  (func $dijkstra (param $source i32) (param $dest i32) (result i32)
    (local $i i32) (local $u i32) (local $k i32) (local $v i32) (local $alt i32)
    (local $n i32) (local $cur i32) (local $e i32)
    ;; dist = inf, prev = -1, visited = 0
    (block $init_done
      (loop $init
        (br_if $init_done (i32.ge_s (local.get $i) (i32.const 6)))
        (call $st (i32.const 2048) (local.get $i) (global.get $inf))
        (call $st (i32.const 2112) (local.get $i) (i32.const -1))
        (call $st (i32.const 2176) (local.get $i) (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $init)))
    (call $st (i32.const 2048) (local.get $source) (i32.const 0))

    (block $done
      (loop $main
        ;; u = the unvisited vertex with the smallest distance
        (local.set $u (i32.const -1))
        (local.set $i (i32.const 0))
        (block $scan_done
          (loop $scan
            (br_if $scan_done (i32.ge_s (local.get $i) (i32.const 6)))
            (if (i32.eqz (call $ld (i32.const 2176) (local.get $i)))
              (then
                (if (i32.eq (local.get $u) (i32.const -1))
                  (then (local.set $u (local.get $i)))
                  (else
                    (if (i32.lt_s (call $ld (i32.const 2048) (local.get $i))
                                  (call $ld (i32.const 2048) (local.get $u)))
                      (then (local.set $u (local.get $i))))))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $scan)))
        (br_if $done (i32.eq (local.get $u) (i32.const -1)))
        (call $st (i32.const 2176) (local.get $u) (i32.const 1))
        (br_if $done (i32.eq (call $ld (i32.const 2048) (local.get $u)) (global.get $inf)))
        (br_if $done (i32.eq (local.get $u) (local.get $dest)))
        ;; relax the edges leaving u
        (local.set $k (i32.const 0))
        (block $edges_done
          (loop $edges
            (br_if $edges_done (i32.ge_s (local.get $k) (i32.const 9)))
            (local.set $e (i32.add (i32.const 1024) (i32.mul (local.get $k) (i32.const 3))))
            (if (i32.eq (i32.load8_u (local.get $e)) (local.get $u))
              (then
                (local.set $v (i32.load8_u (i32.add (local.get $e) (i32.const 1))))
                (local.set $alt (i32.add (call $ld (i32.const 2048) (local.get $u))
                                         (i32.load8_u (i32.add (local.get $e) (i32.const 2)))))
                (if (i32.lt_s (local.get $alt) (call $ld (i32.const 2048) (local.get $v)))
                  (then
                    (call $st (i32.const 2048) (local.get $v) (local.get $alt))
                    (call $st (i32.const 2112) (local.get $v) (local.get $u))))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $edges)))
        (br $main)))

    ;; collect the path from the destination back to the source
    (local.set $cur (local.get $dest))
    (block $path_done
      (loop $path
        (br_if $path_done (i32.eq (local.get $cur) (i32.const -1)))
        (call $st (i32.const 2240) (local.get $n) (local.get $cur))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (local.set $cur (call $ld (i32.const 2112) (local.get $cur)))
        (br $path)))
    (local.get $n))

  (func $print_path (param $n i32)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (call $putc (i32.const 39)) ;; '\''
        (call $putc (i32.load8_u (i32.add (i32.const 960) (call $ld (i32.const 2240) (local.get $n)))))
        (call $putc (i32.const 39))
        (if (i32.gt_s (local.get $n) (i32.const 0))
          (then
            (call $putc (i32.const 44)) ;; ','
            (call $putc (i32.const 32)))) ;; ' '
        (br $next)))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10))) ;; '\n'

  (func $main (export "_start")
    (call $print_path (call $dijkstra (i32.const 0) (i32.const 4)))
    (call $flush))
)
