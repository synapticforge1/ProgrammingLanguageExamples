;; Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: a hand-written DOM (a node table in linear memory) and writer for the task's fixed document.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 2048.. strings, 4096.. node table (6 i32 per node)
  (data (i32.const 2048) "<?xml version=\"1.0\" ?>\0a")  ;; 23 bytes
  (data (i32.const 2080) "root")                          ;; 4 bytes
  (data (i32.const 2088) "element")                       ;; 7 bytes
  (data (i32.const 2096) "Some text here")                ;; 14 bytes
  (data (i32.const 2112) "    ")                          ;; 4 spaces (one indent step)
  (data (i32.const 2120) "<")
  (data (i32.const 2124) ">")
  (data (i32.const 2128) "</")
  (data (i32.const 2132) "\0a")

  (func $print (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; node record: name ptr, name len, text ptr, text len, first child (-1 none), next sibling (-1 none)
  (func $node_addr (param $i i32) (result i32)
    (i32.add (i32.const 4096) (i32.mul (local.get $i) (i32.const 24))))

  (func $new_node (param $i i32) (param $name i32) (param $nlen i32) (param $text i32) (param $tlen i32)
    (local $a i32)
    (local.set $a (call $node_addr (local.get $i)))
    (i32.store (local.get $a) (local.get $name))
    (i32.store offset=4 (local.get $a) (local.get $nlen))
    (i32.store offset=8 (local.get $a) (local.get $text))
    (i32.store offset=12 (local.get $a) (local.get $tlen))
    (i32.store offset=16 (local.get $a) (i32.const -1))
    (i32.store offset=20 (local.get $a) (i32.const -1)))

  ;; append child $c as the last child of $p
  (func $append_child (param $p i32) (param $c i32)
    (local $a i32) (local $k i32)
    (local.set $a (call $node_addr (local.get $p)))
    (local.set $k (i32.load offset=16 (local.get $a)))
    (if (i32.lt_s (local.get $k) (i32.const 0))
      (then (i32.store offset=16 (local.get $a) (local.get $c)))
      (else
        (block $found
          (loop $next
            (local.set $a (call $node_addr (local.get $k)))
            (br_if $found (i32.lt_s (i32.load offset=20 (local.get $a)) (i32.const 0)))
            (local.set $k (i32.load offset=20 (local.get $a)))
            (br $next)))
        (i32.store offset=20 (local.get $a) (local.get $c)))))

  (func $indent (param $depth i32)
    (local $i i32)
    (block $done
      (loop $again
        (br_if $done (i32.ge_u (local.get $i) (local.get $depth)))
        (call $print (i32.const 2112) (i32.const 4))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $again))))

  ;; prints <name>, </name> or the whole text-only element, like Python's minidom
  (func $serialize (param $i i32) (param $depth i32)
    (local $a i32) (local $k i32)
    (local.set $a (call $node_addr (local.get $i)))
    (call $indent (local.get $depth))
    (call $print (i32.const 2120) (i32.const 1))
    (call $print (i32.load (local.get $a)) (i32.load offset=4 (local.get $a)))
    (call $print (i32.const 2124) (i32.const 1))
    (local.set $k (i32.load offset=16 (local.get $a)))
    (if (i32.lt_s (local.get $k) (i32.const 0))
      (then
        ;; text-only element: text and closing tag on the same line
        (call $print (i32.load offset=8 (local.get $a)) (i32.load offset=12 (local.get $a)))
        (call $print (i32.const 2128) (i32.const 2))
        (call $print (i32.load (local.get $a)) (i32.load offset=4 (local.get $a)))
        (call $print (i32.const 2124) (i32.const 1))
        (call $print (i32.const 2132) (i32.const 1)))
      (else
        (call $print (i32.const 2132) (i32.const 1))
        (block $done
          (loop $again
            (br_if $done (i32.lt_s (local.get $k) (i32.const 0)))
            (call $serialize (local.get $k) (i32.add (local.get $depth) (i32.const 1)))
            (local.set $k (i32.load offset=20 (call $node_addr (local.get $k))))
            (br $again)))
        (call $indent (local.get $depth))
        (call $print (i32.const 2128) (i32.const 2))
        (call $print (i32.load (local.get $a)) (i32.load offset=4 (local.get $a)))
        (call $print (i32.const 2124) (i32.const 1))
        (call $print (i32.const 2132) (i32.const 1)))))

  (func (export "_start")
    ;; build the DOM: root (node 0) with one child element (node 1)
    (call $new_node (i32.const 0) (i32.const 2080) (i32.const 4) (i32.const 0) (i32.const 0))
    (call $new_node (i32.const 1) (i32.const 2088) (i32.const 7) (i32.const 2096) (i32.const 14))
    (call $append_child (i32.const 0) (i32.const 1))

    (call $print (i32.const 2048) (i32.const 23))
    (call $serialize (i32.const 0) (i32.const 0)))
)
