;; Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no classes: an object is a block of linear memory from a bump allocator, the
;; constructor ($other_new) fills its fields and the method ($other_print) reads them. Output through WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; strings: offset 256 "Name: ", 272 "\tGender: ", 288 "\tAge: ", 304 "\n", 320 "John", 336 "Jane",
  ;; 352 "Female", 368 "Male", 384 "-", 400 "23"
  (data (i32.const 256) "Name: ")
  (data (i32.const 272) "\09Gender: ")
  (data (i32.const 288) "\09Age: ")
  (data (i32.const 304) "\0a")
  (data (i32.const 320) "John")
  (data (i32.const 336) "Jane")
  (data (i32.const 352) "Female")
  (data (i32.const 368) "Male")
  (data (i32.const 384) "-")
  (data (i32.const 400) "23")
  (global $heap (mut i32) (i32.const 1024))   ;; bump allocator
  (global $count (mut i32) (i32.const 0))     ;; population of MyOtherClass objects
  (global $name2 (mut i32) (i32.const 2))     ;; MyClass class attribute

  (func $alloc (param $n i32) (result i32)
    (local $p i32)
    (local.set $p (global.get $heap))
    (global.set $heap (i32.add (local.get $p) (local.get $n)))
    (local.get $p))

  ;; MyClass: one field, name1 at offset 0
  (func $myclass_new (result i32)
    (local $o i32)
    (local.set $o (call $alloc (i32.const 4)))
    (i32.store (local.get $o) (i32.const 0))
    (local.get $o))
  (func $myclass_some_method (param $o i32)
    (i32.store (local.get $o) (i32.const 1))
    (global.set $name2 (i32.const 3)))

  ;; MyOtherClass: six i32 fields (name ptr/len, gender ptr/len, age ptr/len).
  ;; A zero length for gender or age selects the default ("Male", "-").
  (func $other_new (param $np i32) (param $nl i32) (param $gp i32) (param $gl i32) (param $ap i32) (param $al i32) (result i32)
    (local $o i32)
    (global.set $count (i32.add (global.get $count) (i32.const 1)))
    (local.set $o (call $alloc (i32.const 24)))
    (i32.store offset=0 (local.get $o) (local.get $np))
    (i32.store offset=4 (local.get $o) (local.get $nl))
    (if (i32.eqz (local.get $gl))
      (then (local.set $gp (i32.const 368)) (local.set $gl (i32.const 4))))
    (i32.store offset=8 (local.get $o) (local.get $gp))
    (i32.store offset=12 (local.get $o) (local.get $gl))
    (if (i32.eqz (local.get $al))
      (then (local.set $ap (i32.const 384)) (local.set $al (i32.const 1))))
    (i32.store offset=16 (local.get $o) (local.get $ap))
    (i32.store offset=20 (local.get $o) (local.get $al))
    (local.get $o))

  ;; write len bytes at ptr to stdout
  (func $put (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $other_print (param $o i32)
    (call $put (i32.const 256) (i32.const 6))
    (call $put (i32.load offset=0 (local.get $o)) (i32.load offset=4 (local.get $o)))
    (call $put (i32.const 272) (i32.const 9))
    (call $put (i32.load offset=8 (local.get $o)) (i32.load offset=12 (local.get $o)))
    (call $put (i32.const 288) (i32.const 6))
    (call $put (i32.load offset=16 (local.get $o)) (i32.load offset=20 (local.get $o)))
    (call $put (i32.const 304) (i32.const 1)))

  (func (export "_start")
    (local $myclass i32)
    (local $person1 i32)
    (local $person2 i32)
    (local.set $myclass (call $myclass_new))
    (call $myclass_some_method (local.get $myclass))

    (local.set $person1 (call $other_new (i32.const 320) (i32.const 4) (i32.const 0) (i32.const 0) (i32.const 0) (i32.const 0)))
    (call $other_print (local.get $person1))
    (call $put (i32.const 304) (i32.const 1))

    (local.set $person2 (call $other_new (i32.const 336) (i32.const 4) (i32.const 352) (i32.const 6) (i32.const 400) (i32.const 2)))
    (call $other_print (local.get $person2))))
