;; Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 16)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write/fd_read   8..11  byte count result   12..15  fd result
  ;;   2048..    "rsc/unixdict.txt"           3000.. word and message constants (NUL terminated)
  ;;   8192..    output buffer (flushed once at the end)
  ;;   0x10000   file contents (each word ends up NUL terminated, in place)
  ;;   0x50000   word pointers   0x70000  parent index   0x90000  BFS queue   0xB0000  path buffer
  (global $out (mut i32) (i32.const 8192))
  (global $nwords (mut i32) (i32.const 0))
  (data (i32.const 2048) "rsc/unixdict.txt")
  (data (i32.const 3000) "boy\00") (data (i32.const 3010) "man\00")
  (data (i32.const 3020) "girl\00") (data (i32.const 3030) "lady\00")
  (data (i32.const 3040) "john\00") (data (i32.const 3050) "jane\00")
  (data (i32.const 3060) "alien\00") (data (i32.const 3070) "drool\00")
  (data (i32.const 3080) "child\00") (data (i32.const 3090) "adult\00")
  (data (i32.const 3100) " -> \00")
  (data (i32.const 3110) " can not be turned into \00")
  (data (i32.const 3140) "Word '\00")
  (data (i32.const 3150) "' not in dictionary.\0a\00")
  (data (i32.const 3180) "Error: Could not read rsc/unixdict.txt\0a\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; read whole file into memory at 0x10000; returns byte count or -1 on error
  (func $read_file (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 16)
                  (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
                (i32.const 0))
      (then (return (i32.const -1))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 0x10000) (local.get $total)))
      (i32.store (i32.const 4) (i32.const 0x10000))
      (if (i32.ne (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)) (i32.const 0))
        (then (return (i32.const -1))))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.gt_u (local.get $n) (i32.const 0))))
    (local.get $total))

  ;; split the file into words: bytes <= 32 become NUL, word pointers go to 0x50000
  (func $split (param $size i32) (local $pos i32) (local $end i32) (local $inword i32) (local $c i32)
    (local.set $pos (i32.const 0x10000))
    (local.set $end (i32.add (i32.const 0x10000) (local.get $size)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $pos) (local.get $end)))
        (local.set $c (i32.load8_u (local.get $pos)))
        (if (i32.le_u (local.get $c) (i32.const 32))
          (then
            (i32.store8 (local.get $pos) (i32.const 0))
            (local.set $inword (i32.const 0)))
          (else
            (if (i32.eqz (local.get $inword))
              (then
                (i32.store (i32.add (i32.const 0x50000) (i32.shl (global.get $nwords) (i32.const 2))) (local.get $pos))
                (global.set $nwords (i32.add (global.get $nwords) (i32.const 1)))
                (local.set $inword (i32.const 1))))))
        (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
        (br $next))))

  (func $word (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 0x50000) (i32.shl (local.get $i) (i32.const 2)))))

  ;; 1 when the NUL-terminated strings a and b are equal
  (func $streq (param $a i32) (param $b i32) (result i32) (local $ca i32) (local $cb i32)
    (loop $next
      (local.set $ca (i32.load8_u (local.get $a)))
      (local.set $cb (i32.load8_u (local.get $b)))
      (if (i32.ne (local.get $ca) (local.get $cb)) (then (return (i32.const 0))))
      (if (i32.eqz (local.get $ca)) (then (return (i32.const 1))))
      (local.set $a (i32.add (local.get $a) (i32.const 1)))
      (local.set $b (i32.add (local.get $b) (i32.const 1)))
      (br $next))
    (i32.const 0))

  ;; 1 when a and b have the same length and differ in exactly one position
  (func $one_away (param $a i32) (param $b i32) (result i32)
    (local $ca i32) (local $cb i32) (local $diff i32)
    (loop $next
      (local.set $ca (i32.load8_u (local.get $a)))
      (local.set $cb (i32.load8_u (local.get $b)))
      (if (i32.or (i32.eqz (local.get $ca)) (i32.eqz (local.get $cb)))
        (then (return (i32.and (i32.eq (local.get $ca) (local.get $cb))
                               (i32.eq (local.get $diff) (i32.const 1))))))
      (if (i32.ne (local.get $ca) (local.get $cb))
        (then
          (local.set $diff (i32.add (local.get $diff) (i32.const 1)))
          (if (i32.gt_u (local.get $diff) (i32.const 1)) (then (return (i32.const 0))))))
      (local.set $a (i32.add (local.get $a) (i32.const 1)))
      (local.set $b (i32.add (local.get $b) (i32.const 1)))
      (br $next))
    (i32.const 0))

  ;; index of the word equal to s, or -1
  (func $find (param $s i32) (result i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $nwords)))
        (if (call $streq (call $word (local.get $i)) (local.get $s))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  (func $parent_at (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 0x70000) (i32.shl (local.get $i) (i32.const 2)))))
  (func $set_parent (param $i i32) (param $v i32)
    (i32.store (i32.add (i32.const 0x70000) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; breadth-first search over the words, neighbours in word-list order
  (func $word_ladder (param $from i32) (param $to i32)
    (local $s i32) (local $t i32) (local $i i32) (local $cur i32) (local $head i32) (local $tail i32)
    (local $k i32) (local $n i32)
    (local.set $s (call $find (local.get $from)))
    (local.set $t (call $find (local.get $to)))
    (if (i32.lt_s (local.get $s) (i32.const 0))
      (then
        (call $put_cstr (i32.const 3140)) (call $put_cstr (local.get $from)) (call $put_cstr (i32.const 3150))
        (return)))
    (if (i32.lt_s (local.get $t) (i32.const 0))
      (then
        (call $put_cstr (i32.const 3140)) (call $put_cstr (local.get $to)) (call $put_cstr (i32.const 3150))
        (return)))
    (loop $init
      (call $set_parent (local.get $i) (i32.const -2))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $init (i32.lt_u (local.get $i) (global.get $nwords))))
    (call $set_parent (local.get $s) (i32.const -1))
    (i32.store (i32.const 0x90000) (local.get $s))
    (local.set $tail (i32.const 1))
    (block $exhausted
      (loop $pop
        (br_if $exhausted (i32.ge_u (local.get $head) (local.get $tail)))
        (local.set $cur (i32.load (i32.add (i32.const 0x90000) (i32.shl (local.get $head) (i32.const 2)))))
        (local.set $head (i32.add (local.get $head) (i32.const 1)))
        (local.set $i (i32.const 0))
        (block $scanned
          (loop $scan
            (br_if $scanned (i32.ge_u (local.get $i) (global.get $nwords)))
            (if (i32.and
                  (i32.eq (call $parent_at (local.get $i)) (i32.const -2))
                  (call $one_away (call $word (local.get $i)) (call $word (local.get $cur))))
              (then
                (call $set_parent (local.get $i) (local.get $cur))
                (if (i32.eq (local.get $i) (local.get $t))
                  (then
                    ;; walk back to the start, then print forwards
                    (local.set $k (local.get $i))
                    (local.set $n (i32.const 0))
                    (loop $back
                      (i32.store (i32.add (i32.const 0xB0000) (i32.shl (local.get $n) (i32.const 2))) (local.get $k))
                      (local.set $n (i32.add (local.get $n) (i32.const 1)))
                      (local.set $k (call $parent_at (local.get $k)))
                      (br_if $back (i32.ne (local.get $k) (i32.const -1))))
                    (loop $show
                      (local.set $n (i32.sub (local.get $n) (i32.const 1)))
                      (call $put_cstr (call $word (i32.load (i32.add (i32.const 0xB0000) (i32.shl (local.get $n) (i32.const 2))))))
                      (if (i32.gt_u (local.get $n) (i32.const 0))
                        (then (call $put_cstr (i32.const 3100))))
                      (br_if $show (i32.gt_u (local.get $n) (i32.const 0))))
                    (call $putc (i32.const 10))
                    (return)))
                (i32.store (i32.add (i32.const 0x90000) (i32.shl (local.get $tail) (i32.const 2))) (local.get $i))
                (local.set $tail (i32.add (local.get $tail) (i32.const 1)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $scan)))
        (br $pop)))
    (call $put_cstr (local.get $from))
    (call $put_cstr (i32.const 3110))
    (call $put_cstr (local.get $to))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $size i32)
    (local.set $size (call $read_file))
    (if (i32.lt_s (local.get $size) (i32.const 0))
      (then
        (call $put_cstr (i32.const 3180))
        (call $flush)
        (return)))
    (call $split (local.get $size))
    (call $word_ladder (i32.const 3000) (i32.const 3010))
    (call $word_ladder (i32.const 3020) (i32.const 3030))
    (call $word_ladder (i32.const 3040) (i32.const 3050))
    (call $word_ladder (i32.const 3060) (i32.const 3070))
    (call $word_ladder (i32.const 3080) (i32.const 3090))
    (call $flush))
)
