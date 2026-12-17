;; Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. WebAssembly functions have fixed arity, so $print_all takes a
;; pointer and a count into linear memory (the same shape C's runtime-list call uses); the first call passes the
;; Mary list, the second the runtime list.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written; strings are (ptr,len) pairs at 256 (5 pairs) and 320 (4 pairs)
  (data (i32.const 512) "Mary")      ;; 512, 4
  (data (i32.const 520) "had")       ;; 520, 3
  (data (i32.const 528) "a")         ;; 528, 1
  (data (i32.const 536) "little")    ;; 536, 6
  (data (i32.const 544) "lamb")      ;; 544, 4
  (data (i32.const 552) "Rosetta")   ;; 552, 7
  (data (i32.const 560) "Code")      ;; 560, 4
  (data (i32.const 568) "Is")        ;; 568, 2
  (data (i32.const 576) "Awesome!")  ;; 576, 8
  (data (i32.const 584) "\0a")       ;; newline
  (data (i32.const 256)
    "\00\02\00\00" "\04\00\00\00"
    "\08\02\00\00" "\03\00\00\00"
    "\10\02\00\00" "\01\00\00\00"
    "\18\02\00\00" "\06\00\00\00"
    "\20\02\00\00" "\04\00\00\00")
  (data (i32.const 320)
    "\28\02\00\00" "\07\00\00\00"
    "\30\02\00\00" "\04\00\00\00"
    "\38\02\00\00" "\02\00\00\00"
    "\40\02\00\00" "\08\00\00\00")

  (func $write (param $p i32) (param $n i32)
    (i32.store (i32.const 0) (local.get $p))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; print each (ptr,len) pair of the list at $list on its own line
  (func $print_all (param $list i32) (param $count i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $count)))
        (call $write
          (i32.load (i32.add (local.get $list) (i32.shl (local.get $i) (i32.const 3))))
          (i32.load (i32.add (local.get $list) (i32.add (i32.shl (local.get $i) (i32.const 3)) (i32.const 4)))))
        (call $write (i32.const 584) (i32.const 1))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func (export "_start")
    (call $print_all (i32.const 256) (i32.const 5))
    (call $print_all (i32.const 320) (i32.const 4)))
)
