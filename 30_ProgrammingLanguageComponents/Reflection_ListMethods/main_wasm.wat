;; Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no classes, methods or reflection (D73): the five methods are functions in a funcref table, and the program
;; keeps its own method table (name, visibility, table index), sorts it by name, calls each method through call_indirect and lists it.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the method table: 5 entries of 20 bytes (name ptr, name len, visibility ptr, visibility len, table index)
  ;;   1536..   scratch entry for the sort
  ;;   2048..   the strings    4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $tab i32 (i32.const 1024))
  (global $count i32 (i32.const 5))

  (data (i32.const 2048)
    "mySuperClassMethod" "myPublicMethod" "myInternalMethod" "myProtectedMethod" "myPrivateMethod"
    "public" "internal" "protected" "private")
  (data (i32.const 2176) "List of methods declared in MyClass and its superclasses:\n\n")

  ;; the five methods; each returns 1 so that the call through the table can be checked
  (type $method (func (result i32)))
  (func $mySuperClassMethod (result i32) (i32.const 1))
  (func $myPublicMethod (result i32) (i32.const 1))
  (func $myInternalMethod (result i32) (i32.const 1))
  (func $myProtectedMethod (result i32) (i32.const 1))
  (func $myPrivateMethod (result i32) (i32.const 1))
  (table 5 funcref)
  (elem (i32.const 0) $mySuperClassMethod $myPublicMethod $myInternalMethod $myProtectedMethod $myPrivateMethod)

  ;; ---- output helpers ----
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the method table ----
  (func $entry (param $i i32) (param $name i32) (param $nlen i32) (param $vis i32) (param $vlen i32) (param $fn i32)
    (local $p i32)
    (local.set $p (i32.add (global.get $tab) (i32.mul (local.get $i) (i32.const 20))))
    (i32.store (local.get $p) (local.get $name))
    (i32.store offset=4 (local.get $p) (local.get $nlen))
    (i32.store offset=8 (local.get $p) (local.get $vis))
    (i32.store offset=12 (local.get $p) (local.get $vlen))
    (i32.store offset=16 (local.get $p) (local.get $fn)))

  ;; compare the names of entries a and b: 1 when a sorts after b
  (func $after (param $a i32) (param $b i32) (result i32)
    (local $pa i32) (local $pb i32) (local $la i32) (local $lb i32) (local $i i32) (local $ca i32) (local $cb i32)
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
          (then (return (i32.gt_u (local.get $ca) (local.get $cb)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.gt_u (local.get $la) (local.get $lb)))

  (func $copy20 (param $dst i32) (param $src i32)
    (local $k i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (i32.const 20)))
        (i32.store8 (i32.add (local.get $dst) (local.get $k)) (i32.load8_u (i32.add (local.get $src) (local.get $k))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next))))

  ;; insertion sort of the entries by name
  (func $sort (local $i i32) (local $j i32)
    (local.set $i (i32.const 1))
    (block $outer
      (loop $next_i
        (br_if $outer (i32.ge_u (local.get $i) (global.get $count)))
        (call $copy20 (i32.const 1536) (i32.add (global.get $tab) (i32.mul (local.get $i) (i32.const 20))))
        (local.set $j (local.get $i))
        (block $inner
          (loop $next_j
            (br_if $inner (i32.eqz (local.get $j)))
            (br_if $inner (i32.eqz (call $after
              (i32.add (global.get $tab) (i32.mul (i32.sub (local.get $j) (i32.const 1)) (i32.const 20)))
              (i32.const 1536))))
            (call $copy20
              (i32.add (global.get $tab) (i32.mul (local.get $j) (i32.const 20)))
              (i32.add (global.get $tab) (i32.mul (i32.sub (local.get $j) (i32.const 1)) (i32.const 20))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $next_j)))
        (call $copy20 (i32.add (global.get $tab) (i32.mul (local.get $j) (i32.const 20))) (i32.const 1536))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next_i))))

  (func (export "_start") (local $i i32) (local $p i32)
    ;; offsets in the string data: names 2048 (18), 2066 (14), 2080 (16), 2096 (17), 2113 (15); visibilities 2128 (6), 2134 (8), 2142 (9), 2151 (7)
    (call $entry (i32.const 0) (i32.const 2048) (i32.const 18) (i32.const 2128) (i32.const 6) (i32.const 0))
    (call $entry (i32.const 1) (i32.const 2066) (i32.const 14) (i32.const 2128) (i32.const 6) (i32.const 1))
    (call $entry (i32.const 2) (i32.const 2080) (i32.const 16) (i32.const 2134) (i32.const 8) (i32.const 2))
    (call $entry (i32.const 3) (i32.const 2096) (i32.const 17) (i32.const 2142) (i32.const 9) (i32.const 3))
    (call $entry (i32.const 4) (i32.const 2113) (i32.const 15) (i32.const 2151) (i32.const 7) (i32.const 4))
    (call $sort)
    (call $put_str (i32.const 2176) (i32.const 59))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $count)))
        (local.set $p (i32.add (global.get $tab) (i32.mul (local.get $i) (i32.const 20))))
        ;; call the method through the table: it must answer 1
        (if (i32.ne (call_indirect (type $method) (i32.load offset=16 (local.get $p))) (i32.const 1))
          (then unreachable))
        (call $put_str (i32.load (local.get $p)) (i32.load offset=4 (local.get $p)))
        (call $putc (i32.const 44))
        (call $putc (i32.const 32))
        (call $put_str (i32.load offset=8 (local.get $p)) (i32.load offset=12 (local.get $p)))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $flush)))
