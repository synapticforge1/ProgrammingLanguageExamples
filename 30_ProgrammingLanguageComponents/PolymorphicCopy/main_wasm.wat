;; Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no classes: an object is 12 bytes in linear memory (class id, pointer and length of myValue), and
;; the class id picks the speak function out of a function table (call_indirect), the polymorphic call. clone copies
;; the 12 bytes, so the copy keeps the class id and so the class. Output via WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  (data (i32.const 16) "T")  ;; T, 1 bytes
  (data (i32.const 24) "S1")  ;; S1, 2 bytes
  (data (i32.const 32) "S2")  ;; S2, 2 bytes
  (data (i32.const 40) "Hello")  ;; hello, 5 bytes
  (data (i32.const 48) "Meow")  ;; meow, 4 bytes
  (data (i32.const 56) "Woof")  ;; woof, 4 bytes
  (data (i32.const 64) " ")  ;; sp, 1 bytes
  (data (i32.const 72) "\0a")  ;; nl, 1 bytes
  (data (i32.const 80) "I'm a T.")  ;; v0, 8 bytes
  (data (i32.const 88) "Green")  ;; green, 5 bytes
  (data (i32.const 96) "Blue")  ;; blue, 4 bytes
  (data (i32.const 104) "Purple")  ;; purple, 6 bytes
  (data (i32.const 112) "Orange")  ;; orange, 6 bytes
  (data (i32.const 120) "Yellow")  ;; yellow, 6 bytes
  (data (i32.const 128) "creating initial objects of types S1, S2, and T\0a")  ;; m1, 48 bytes
  (data (i32.const 176) "Making copy of a as u, colors and types should match\0a")  ;; m2, 53 bytes
  (data (i32.const 232) "Assigning new color to u, A's color should be unchanged.\0a")  ;; m3, 57 bytes
  (data (i32.const 296) "Assigning u to reference same object as b, colors and types should match\0a")  ;; m4, 73 bytes
  (data (i32.const 376) "Assigning new color to u. Since u,b references same object b's color changes as well\0a")  ;; m5, 85 bytes

  (type $speak_t (func (param i32)))
  (table 3 funcref)
  (elem (i32.const 0) $speak_t $speak_s1 $speak_s2)

  ;; the heap of objects: a bump pointer from address 4096; the iovec for fd_write sits at address 0
  (global $hp (mut i32) (i32.const 4096))

  (func $print (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; prints "<name> <word> <myValue>\n" for object $o
  (func $emit (param $o i32) (param $np i32) (param $nl i32) (param $wp i32) (param $wl i32)
    (call $print (local.get $np) (local.get $nl))
    (call $print (i32.const 64) (i32.const 1))
    (call $print (local.get $wp) (local.get $wl))
    (call $print (i32.const 64) (i32.const 1))
    (call $print (i32.load offset=4 (local.get $o)) (i32.load offset=8 (local.get $o)))
    (call $print (i32.const 72) (i32.const 1)))

  (func $speak_t (param $o i32)
    (call $emit (local.get $o) (i32.const 16) (i32.const 1) (i32.const 40) (i32.const 5)))
  (func $speak_s1 (param $o i32)
    (call $emit (local.get $o) (i32.const 24) (i32.const 2) (i32.const 48) (i32.const 4)))
  (func $speak_s2 (param $o i32)
    (call $emit (local.get $o) (i32.const 32) (i32.const 2) (i32.const 56) (i32.const 4)))

  ;; the polymorphic call: the class id (first word) indexes the function table
  (func $speak (param $o i32)
    (call_indirect (type $speak_t) (local.get $o) (i32.load (local.get $o))))

  (func $new (param $cls i32) (result i32)
    (local $o i32)
    (local.set $o (global.get $hp))
    (global.set $hp (i32.add (global.get $hp) (i32.const 12)))
    (i32.store (local.get $o) (local.get $cls))
    (i32.store offset=4 (local.get $o) (i32.const 80))
    (i32.store offset=8 (local.get $o) (i32.const 8))
    (local.get $o))

  (func $setv (param $o i32) (param $ptr i32) (param $len i32)
    (i32.store offset=4 (local.get $o) (local.get $ptr))
    (i32.store offset=8 (local.get $o) (local.get $len)))

  (func $clone (param $o i32) (result i32)
    (local $c i32)
    (local.set $c (call $new (i32.load (local.get $o))))
    (call $setv (local.get $c) (i32.load offset=4 (local.get $o)) (i32.load offset=8 (local.get $o)))
    (local.get $c))

  (func (export "_start")
    (local $a i32) (local $b i32) (local $u i32)
    (call $print (i32.const 128) (i32.const 48))
    (local.set $a (call $new (i32.const 1)))
    (call $setv (local.get $a) (i32.const 88) (i32.const 5))
    (call $speak (local.get $a))
    (local.set $b (call $new (i32.const 2)))
    (call $setv (local.get $b) (i32.const 96) (i32.const 4))
    (call $speak (local.get $b))
    (local.set $u (call $new (i32.const 0)))
    (call $setv (local.get $u) (i32.const 104) (i32.const 6))
    (call $speak (local.get $u))

    (call $print (i32.const 176) (i32.const 53))
    (local.set $u (call $clone (local.get $a)))
    (call $speak (local.get $u))
    (call $speak (local.get $a))
    (call $print (i32.const 232) (i32.const 57))
    (call $setv (local.get $u) (i32.const 112) (i32.const 6))
    (call $speak (local.get $u))
    (call $speak (local.get $a))

    (call $print (i32.const 296) (i32.const 73))
    (local.set $u (local.get $b))
    (call $speak (local.get $u))
    (call $speak (local.get $b))
    (call $print (i32.const 376) (i32.const 85))
    (call $setv (local.get $u) (i32.const 120) (i32.const 6))
    (call $speak (local.get $u))
    (call $speak (local.get $b))
  )
)
