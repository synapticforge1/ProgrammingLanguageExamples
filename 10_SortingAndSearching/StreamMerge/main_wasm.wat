;; Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  ;; write the len bytes at ptr to the output buffer
  (func $put_str (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; word text, then (ptr,len) records at 1024: stream A (4 words), B (5), C (5), concatenated
  ;; A: ant cat emu hen   B: bee cat dog hen owl   C: ape bat dog fox yak
  (data (i32.const 2000) "antcatemuhenbeecatdoghenowlapebatdogfoxyak")
  (data (i32.const 1024) "\d0\07\00\00\03\00\00\00\d3\07\00\00\03\00\00\00\d6\07\00\00\03\00\00\00\d9\07\00\00\03\00\00\00\dc\07\00\00\03\00\00\00\df\07\00\00\03\00\00\00\e2\07\00\00\03\00\00\00\e5\07\00\00\03\00\00\00\e8\07\00\00\03\00\00\00\eb\07\00\00\03\00\00\00\ee\07\00\00\03\00\00\00\f1\07\00\00\03\00\00\00\f4\07\00\00\03\00\00\00\f7\07\00\00\03\00\00\00")
  ;; per-stream cursor (next record index) at 1400+4*i, end index at 1420+4*i

  ;; peek: address of the head record of stream s, or 0 when exhausted
  (func $peek (param $s i32) (result i32)
    (local $p i32)
    (local.set $p (i32.load (i32.add (i32.const 1400) (i32.shl (local.get $s) (i32.const 2)))))
    (if (result i32) (i32.lt_u (local.get $p) (i32.load (i32.add (i32.const 1420) (i32.shl (local.get $s) (i32.const 2)))))
      (then (i32.add (i32.const 1024) (i32.shl (local.get $p) (i32.const 3))))
      (else (i32.const 0))))

  (func $strcmp (param $a i32) (param $b i32) (result i32)
    (local $pa i32) (local $la i32) (local $pb i32) (local $lb i32) (local $i i32) (local $ca i32) (local $cb i32)
    (local.set $pa (i32.load (local.get $a)))
    (local.set $la (i32.load offset=4 (local.get $a)))
    (local.set $pb (i32.load (local.get $b)))
    (local.set $lb (i32.load offset=4 (local.get $b)))
    (block $done
      (loop $next
        (br_if $done (i32.or (i32.ge_u (local.get $i) (local.get $la)) (i32.ge_u (local.get $i) (local.get $lb))))
        (local.set $ca (i32.load8_u (i32.add (local.get $pa) (local.get $i))))
        (local.set $cb (i32.load8_u (i32.add (local.get $pb) (local.get $i))))
        (if (i32.ne (local.get $ca) (local.get $cb))
          (then (return (i32.sub (local.get $ca) (local.get $cb)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.sub (local.get $la) (local.get $lb)))

  (func (export "_start") (local $best i32) (local $bh i32) (local $i i32) (local $h i32) (local $slot i32)
    ;; cursors: A 0..4, B 4..9, C 9..14
    (i32.store (i32.const 1400) (i32.const 0))  (i32.store (i32.const 1420) (i32.const 4))
    (i32.store (i32.const 1404) (i32.const 4))  (i32.store (i32.const 1424) (i32.const 9))
    (i32.store (i32.const 1408) (i32.const 9))  (i32.store (i32.const 1428) (i32.const 14))
    (loop $merge
      (local.set $best (i32.const -1))
      (local.set $bh (i32.const 0))
      (local.set $i (i32.const 0))
      (loop $scan
        (local.set $h (call $peek (local.get $i)))
        (if (local.get $h)
          (then
            (if (i32.or (i32.lt_s (local.get $best) (i32.const 0))
                        (i32.lt_s (call $strcmp (local.get $h) (local.get $bh)) (i32.const 0)))
              (then (local.set $best (local.get $i)) (local.set $bh (local.get $h))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $scan (i32.lt_u (local.get $i) (i32.const 3))))
      (if (i32.ge_s (local.get $best) (i32.const 0))
        (then
          (call $put_str (i32.load (local.get $bh)) (i32.load offset=4 (local.get $bh)))
          (call $putc (i32.const 10))
          (local.set $slot (i32.add (i32.const 1400) (i32.shl (local.get $best) (i32.const 2))))
          (i32.store (local.get $slot) (i32.add (i32.load (local.get $slot)) (i32.const 1)))
          (br $merge))))
    (call $flush)))
