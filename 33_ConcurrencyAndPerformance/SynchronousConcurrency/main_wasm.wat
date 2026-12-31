;; Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
;; Written for this collection from the task description (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WASI preview 1 has no threads, so the reader and the printer are two separate functions that hand lines
;; over through a channel-like slot (globals), taking turns: the reader sends a line, the printer receives it.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 result of fd_write / fd_read   12..15 opened fd   16..63 scratch for int->text
  ;;   512 "rsc/input.txt"   528 "Printed "   544 " lines.\n"
  ;;   8192.. input file contents (up to 8000 bytes)   16384.. output buffer (flushed once at the end)
  (data (i32.const 512) "rsc/input.txt")
  (data (i32.const 528) "Printed ")
  (data (i32.const 544) " lines.\n")

  (global $out (mut i32) (i32.const 16384))

  ;; The channel between the two units: a slot holding one line, an end-of-input flag and the reply.
  (global $slot_ptr (mut i32) (i32.const 0))
  (global $slot_len (mut i32) (i32.const 0))
  (global $slot_eof (mut i32) (i32.const 0))
  (global $reply (mut i32) (i32.const 0))
  ;; The printer's own state.
  (global $count (mut i32) (i32.const 0))

  ;; ---- output helpers ----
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

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (call $put_mem (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  ;; ---- the printer unit: takes whatever is in the slot ----
  (func $printer_receive
    (if (global.get $slot_eof)
      (then
        ;; end of input: send the count back through the reply
        (global.set $reply (global.get $count)))
      (else
        (call $put_mem (global.get $slot_ptr) (global.get $slot_len))
        (call $putc (i32.const 10))
        (global.set $count (i32.add (global.get $count) (i32.const 1))))))

  ;; ---- the reader unit's send: fill the slot, then let the printer take its turn ----
  (func $send (param $p i32) (param $n i32)
    (global.set $slot_ptr (local.get $p))
    (global.set $slot_len (local.get $n))
    (call $printer_receive))

  ;; read all of rsc/input.txt (preopened directory is fd 3) to 8192; returns its length
  (func $read_input (result i32) (local $fd i32) (local $total i32) (local $n i32)
    (if (call $path_open (i32.const 3) (i32.const 0) (i32.const 512) (i32.const 13)
          (i32.const 0) (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
      (then (return (i32.const 0))))
    (local.set $fd (i32.load (i32.const 12)))
    (loop $more
      (i32.store (i32.const 0) (i32.add (i32.const 8192) (local.get $total)))
      (i32.store (i32.const 4) (i32.sub (i32.const 8000) (local.get $total)))
      (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
      (local.set $n (i32.load (i32.const 8)))
      (local.set $total (i32.add (local.get $total) (local.get $n)))
      (br_if $more (i32.ne (local.get $n) (i32.const 0))))
    (drop (call $fd_close (local.get $fd)))
    (local.get $total))

  ;; ---- the reader unit ----
  (func (export "_start") (local $len i32) (local $pos i32) (local $end i32)
    (local.set $len (call $read_input))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $pos) (local.get $len)))
        ;; find the end of this line
        (local.set $end (local.get $pos))
        (block $found
          (loop $scan
            (br_if $found (i32.ge_s (local.get $end) (local.get $len)))
            (br_if $found (i32.eq (i32.load8_u (i32.add (i32.const 8192) (local.get $end))) (i32.const 10)))
            (local.set $end (i32.add (local.get $end) (i32.const 1)))
            (br $scan)))
        (call $send (i32.add (i32.const 8192) (local.get $pos)) (i32.sub (local.get $end) (local.get $pos)))
        (local.set $pos (i32.add (local.get $end) (i32.const 1)))
        (br $next)))
    ;; no more lines: tell the printer, then print the count it sends back
    (global.set $slot_eof (i32.const 1))
    (call $printer_receive)
    (call $put_mem (i32.const 528) (i32.const 8))
    (call $put_int (global.get $reply))
    (call $put_mem (i32.const 544) (i32.const 8))
    (call $flush)))
