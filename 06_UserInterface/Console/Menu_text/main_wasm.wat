;; Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI: all of stdin is read with fd_read (file descriptor 0) and the output is written with one fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 result of fd_write / fd_read
  ;;   600.. the items: "fee fie"(7) "huff and puff"(13) "mirror mirror"(13) "tick tock"(9) "Exit"(4)
  ;;   700 pointers of the items (5 x i32)   724 lengths of the items (5 x i32)
  ;;   760 "\n   M E N U\n\n"(13)   780 "\nEnter your choice 1 - "(23)   810 " : "(3)
  ;;   820 "\nGoodbye!\n"(10)   840 "\nYou chose : "(13)
  ;;   8192.. stdin contents (up to 4000 bytes)   16384.. output buffer (flushed once at the end)
  (data (i32.const 600) "fee fie")
  (data (i32.const 616) "huff and puff")
  (data (i32.const 640) "mirror mirror")
  (data (i32.const 664) "tick tock")
  (data (i32.const 680) "Exit")
  (data (i32.const 700) "\58\02\00\00\68\02\00\00\80\02\00\00\98\02\00\00\a8\02\00\00")
  (data (i32.const 724) "\07\00\00\00\0d\00\00\00\0d\00\00\00\09\00\00\00\04\00\00\00")
  (data (i32.const 760) "\n   M E N U\n\n")
  (data (i32.const 780) "\nEnter your choice 1 - ")
  (data (i32.const 810) " : ")
  (data (i32.const 820) "\nGoodbye!\n")
  (data (i32.const 840) "\nYou chose : ")

  (global $out (mut i32) (i32.const 16384))
  (global $pos (mut i32) (i32.const 0))
  (global $len (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_mem (param $p i32) (param $n i32)
    (loop $copy
      (if (i32.gt_s (local.get $n) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (local.set $n (i32.sub (local.get $n) (i32.const 1)))
          (br $copy)))))

  (func $put_item (param $i i32)
    (call $put_mem
      (i32.load (i32.add (i32.const 700) (i32.mul (local.get $i) (i32.const 4))))
      (i32.load (i32.add (i32.const 724) (i32.mul (local.get $i) (i32.const 4))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; read all of stdin into 8192.., return its length
  (func $read_input (result i32) (local $total i32) (local $n i32)
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 8192) (local.get $total)))
      (i32.store (i32.const 4) (i32.sub (i32.const 4000) (local.get $total)))
      (drop (call $fd_read (i32.const 0) (i32.const 0) (i32.const 1) (i32.const 8)))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.ne (local.get $n) (i32.const 0))))
    (local.get $total))

  ;; the number on the next input line (spaces and CR ignored), or -1 when it is not all digits;
  ;; moves $pos past the line
  (func $read_choice (result i32)
    (local $c i32) (local $k i32) (local $digits i32) (local $bad i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (global.get $pos) (global.get $len)))
        (local.set $c (i32.load8_u (i32.add (i32.const 8192) (global.get $pos))))
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (br_if $done (i32.eq (local.get $c) (i32.const 10)))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
          (then
            (local.set $k (i32.add (i32.mul (local.get $k) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
            (if (i32.gt_s (local.get $k) (i32.const 1000)) (then (local.set $k (i32.const 1000))))
            (local.set $digits (i32.add (local.get $digits) (i32.const 1))))
          (else
            (if (i32.and (i32.ne (local.get $c) (i32.const 32)) (i32.ne (local.get $c) (i32.const 13)))
              (then (local.set $bad (i32.const 1))))))
        (br $next)))
    (if (i32.or (local.get $bad) (i32.eqz (local.get $digits)))
      (then (return (i32.const -1))))
    (local.get $k))

  ;; shows the menu until a valid choice; returns the item index (4 is Exit, also when stdin ends)
  (func $menu (result i32) (local $i i32) (local $k i32)
    (loop $again
      (call $put_mem (i32.const 760) (i32.const 13))
      (local.set $i (i32.const 0))
      (block $listed
        (loop $list
          (br_if $listed (i32.ge_s (local.get $i) (i32.const 5)))
          (call $putc (i32.add (i32.const 49) (local.get $i)))
          (call $putc (i32.const 58))
          (call $putc (i32.const 32))
          (call $put_item (local.get $i))
          (call $putc (i32.const 10))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $list)))
      (call $put_mem (i32.const 780) (i32.const 23))
      (call $putc (i32.const 53))
      (call $put_mem (i32.const 810) (i32.const 3))
      (if (i32.ge_s (global.get $pos) (global.get $len))
        (then (return (i32.const 4))))
      (local.set $k (call $read_choice))
      (br_if $again (i32.lt_s (local.get $k) (i32.const 1)))
      (br_if $again (i32.gt_s (local.get $k) (i32.const 5))))
    (i32.sub (local.get $k) (i32.const 1)))

  (func (export "_start") (local $choice i32)
    (global.set $len (call $read_input))
    (block $quit
      (loop $main
        (local.set $choice (call $menu))
        (if (i32.eq (local.get $choice) (i32.const 4))
          (then
            (call $put_mem (i32.const 820) (i32.const 10))
            (br $quit)))
        (call $put_mem (i32.const 840) (i32.const 13))
        (call $put_item (local.get $choice))
        (call $putc (i32.const 10))
        (br $main)))
    (call $flush)))
