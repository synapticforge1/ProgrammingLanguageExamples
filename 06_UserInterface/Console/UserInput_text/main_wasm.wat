;; Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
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
  ;;   600 "Enter a Number: "(16)   620 "Enter a String: "(16)
  ;;   640 "\n--- Results ---\nYour input:\n "(30)
  ;;   680 "Error: Please enter a valid integer for the number.\n"(52)
  ;;   8192.. stdin contents (up to 4000 bytes)   16384.. output buffer (flushed once at the end)
  (data (i32.const 600) "Enter a Number: ")
  (data (i32.const 620) "Enter a String: ")
  (data (i32.const 640) "\n--- Results ---\nYour input:\n ")
  (data (i32.const 680) "Error: Please enter a valid integer for the number.\n")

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

  ;; prints a non-negative number in decimal (digits are built backwards below address 1000)
  (func $put_int (param $v i32) (local $p i32)
    (if (i32.eqz (local.get $v))
      (then (call $putc (i32.const 48)) (return)))
    (local.set $p (i32.const 1000))
    (loop $digit
      (if (i32.gt_u (local.get $v) (i32.const 0))
        (then
          (local.set $p (i32.sub (local.get $p) (i32.const 1)))
          (i32.store8 (local.get $p)
            (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
          (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
          (br $digit))))
    (call $put_mem (local.get $p) (i32.sub (i32.const 1000) (local.get $p))))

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
  (func $read_number (result i32)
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
            (if (i32.gt_s (local.get $k) (i32.const 100000000)) (then (local.set $k (i32.const 100000000))))
            (local.set $digits (i32.add (local.get $digits) (i32.const 1))))
          (else
            (if (i32.and (i32.ne (local.get $c) (i32.const 32)) (i32.ne (local.get $c) (i32.const 13)))
              (then (local.set $bad (i32.const 1))))))
        (br $next)))
    (if (i32.or (local.get $bad) (i32.eqz (local.get $digits)))
      (then (return (i32.const -1))))
    (local.get $k))

  (func (export "_start") (local $k i32) (local $start i32) (local $end i32)
    (global.set $len (call $read_input))
    (call $put_mem (i32.const 600) (i32.const 16))
    (local.set $k (call $read_number))
    (if (i32.lt_s (local.get $k) (i32.const 0))
      (then
        (call $put_mem (i32.const 680) (i32.const 52))
        (call $flush)
        (return)))
    (call $put_mem (i32.const 620) (i32.const 16))
    ;; the string is the next line, without its CR LF
    (local.set $start (global.get $pos))
    (local.set $end (global.get $pos))
    (block $found
      (loop $scan
        (br_if $found (i32.ge_s (local.get $end) (global.get $len)))
        (br_if $found (i32.eq (i32.load8_u (i32.add (i32.const 8192) (local.get $end))) (i32.const 10)))
        (local.set $end (i32.add (local.get $end) (i32.const 1)))
        (br $scan)))
    (if (i32.and (i32.gt_s (local.get $end) (local.get $start))
                 (i32.eq (i32.load8_u (i32.add (i32.const 8191) (local.get $end))) (i32.const 13)))
      (then (local.set $end (i32.sub (local.get $end) (i32.const 1)))))
    (call $put_mem (i32.const 640) (i32.const 30))
    (call $put_int (local.get $k))
    (call $putc (i32.const 32))
    (call $put_mem (i32.add (i32.const 8192) (local.get $start)) (i32.sub (local.get $end) (local.get $start)))
    (call $putc (i32.const 10))
    (call $flush)))
