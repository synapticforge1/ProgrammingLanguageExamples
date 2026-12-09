;; Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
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

  ;; names sorted alphabetically (index 0..14): des_system_lib dw01..dw07 dware gtech ieee ramlib std std_cell_lib synopsys
  (data (i32.const 2000) "des_system_libdw01dw02dw03dw04dw05dw06dw07dwaregtechieeeramlibstdstd_cell_libsynopsys")
  ;; (ptr,len) record per name at 1100
  (data (i32.const 1100) "\d0\07\00\00\0e\00\00\00\de\07\00\00\04\00\00\00\e2\07\00\00\04\00\00\00\e6\07\00\00\04\00\00\00\ea\07\00\00\04\00\00\00\ee\07\00\00\04\00\00\00\f2\07\00\00\04\00\00\00\f6\07\00\00\04\00\00\00\fa\07\00\00\05\00\00\00\ff\07\00\00\05\00\00\00\04\08\00\00\04\00\00\00\08\08\00\00\06\00\00\00\0e\08\00\00\03\00\00\00\11\08\00\00\0c\00\00\00\1d\08\00\00\08\00\00\00")
  ;; dependency bitmask per name at 1024 (bit j = depends on name j; self dependencies already dropped)
  (data (i32.const 1024) "\06\7c\00\00\00\07\00\00\00\05\00\00\06\57\00\00\02\07\00\00\00\05\00\00\00\05\00\00\00\05\00\00\00\04\00\00\00\04\00\00\00\00\00\00\00\14\00\00\00\00\00\00\00\04\00\00\00\00\00\00")
  (data (i32.const 3000) "Compile order, one dependency level per line:\0a")   ;; 46 bytes
  (data (i32.const 3060) "\0aWith dw04 added to the dependencies of dw01:\0a") ;; 47 bytes
  (data (i32.const 3120) "orderable\0a")                                        ;; 10 bytes
  (data (i32.const 3140) "unorderable: dependency cycle detected\0a")          ;; 39 bytes

  ;; Kahn's algorithm, one dependency level at a time; names are already in alphabetical order,
  ;; so scanning indexes upward gives each level sorted. Returns 0 when the data cannot be ordered.
  (func $levels (param $print i32) (result i32)
    (local $done i32) (local $ready i32) (local $i i32) (local $level i32) (local $first i32) (local $rec i32)
    (loop $lvl
      (if (i32.eq (local.get $done) (i32.const 32767))
        (then (return (i32.const 1))))
      (local.set $ready (i32.const 0))
      (local.set $i (i32.const 0))
      (loop $scan
        (if (i32.and
              (i32.eqz (i32.and (i32.shr_u (local.get $done) (local.get $i)) (i32.const 1)))
              (i32.eqz (i32.and (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2))))
                                (i32.xor (local.get $done) (i32.const -1)))))
          (then (local.set $ready (i32.or (local.get $ready) (i32.shl (i32.const 1) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $scan (i32.lt_u (local.get $i) (i32.const 15))))
      (if (i32.eqz (local.get $ready)) (then (return (i32.const 0))))
      (if (local.get $print)
        (then
          (local.set $level (i32.add (local.get $level) (i32.const 1)))
          (call $put_int (local.get $level))
          (call $putc (i32.const 58))
          (local.set $i (i32.const 0))
          (loop $pr
            (if (i32.and (i32.shr_u (local.get $ready) (local.get $i)) (i32.const 1))
              (then
                (local.set $rec (i32.add (i32.const 1100) (i32.shl (local.get $i) (i32.const 3))))
                (call $putc (i32.const 32))
                (call $put_str (i32.load (local.get $rec)) (i32.load offset=4 (local.get $rec)))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br_if $pr (i32.lt_u (local.get $i) (i32.const 15))))
          (call $putc (i32.const 10))))
      (local.set $done (i32.or (local.get $done) (local.get $ready)))
      (br $lvl))
    (i32.const 1))

  (func (export "_start")
    (call $put_str (i32.const 3000) (i32.const 46))
    (drop (call $levels (i32.const 1)))
    (call $put_str (i32.const 3060) (i32.const 46))
    ;; add dw04 (bit 4) to the dependencies of dw01 (index 1)
    (i32.store (i32.const 1028) (i32.or (i32.load (i32.const 1028)) (i32.shl (i32.const 1) (i32.const 4))))
    (if (call $levels (i32.const 0))
      (then (call $put_str (i32.const 3120) (i32.const 10)))
      (else (call $put_str (i32.const 3140) (i32.const 39))))
    (call $flush)))
