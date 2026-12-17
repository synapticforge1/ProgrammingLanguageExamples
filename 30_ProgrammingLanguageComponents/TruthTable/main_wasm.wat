;; Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no eval, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
;; All of stdin is read with fd_read (file descriptor 0) into memory, then taken one line per prompt.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   256..511  the current expression (NUL-terminated)    384  "\nThank you\n"    400  the prompt
  ;;   1024..4095  stdin
  ;;   512..767 variable values by character code    800..825  variable names
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $text (mut i32) (i32.const 0))
  (global $pos (mut i32) (i32.const 0))

  (global $in_pos (mut i32) (i32.const 1024))
  (data (i32.const 400) "\0aBoolean expression: \00")
  (data (i32.const 384) "\0aThank you\0a\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the evaluator ----
  ;; skips spaces, returns the current byte (0 at the end)
  (func $peek (result i32)
    (block $done
      (loop $skip
        (br_if $done (i32.ne (i32.load8_u (i32.add (global.get $text) (global.get $pos))) (i32.const 32)))
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (br $skip)))
    (i32.load8_u (i32.add (global.get $text) (global.get $pos))))

  (func $advance
    (global.set $pos (i32.add (global.get $pos) (i32.const 1))))

  (func $parse_or (result i32) (local $v i32)
    (local.set $v (call $parse_xor))
    (block $done
      (loop $more
        (br_if $done (i32.ne (call $peek) (i32.const 124))) ;; '|'
        (call $advance)
        (local.set $v (i32.or (local.get $v) (call $parse_xor)))
        (br $more)))
    (local.get $v))

  (func $parse_xor (result i32) (local $v i32)
    (local.set $v (call $parse_and))
    (block $done
      (loop $more
        (br_if $done (i32.ne (call $peek) (i32.const 94))) ;; '^'
        (call $advance)
        (local.set $v (i32.xor (local.get $v) (call $parse_and)))
        (br $more)))
    (local.get $v))

  (func $parse_and (result i32) (local $v i32)
    (local.set $v (call $parse_atom))
    (block $done
      (loop $more
        (br_if $done (i32.ne (call $peek) (i32.const 38))) ;; '&'
        (call $advance)
        (local.set $v (i32.and (local.get $v) (call $parse_atom)))
        (br $more)))
    (local.get $v))

  (func $parse_atom (result i32) (local $c i32) (local $v i32)
    (local.set $c (call $peek))
    (call $advance)
    (if (i32.eq (local.get $c) (i32.const 40)) ;; '('
      (then
        (local.set $v (call $parse_or))
        (drop (call $peek))
        (call $advance) ;; the closing parenthesis
        (return (local.get $v))))
    (i32.load8_u (i32.add (i32.const 512) (local.get $c))))

  ;; ---- the table ----
  (func $table (param $expr i32)
    (local $n i32) (local $i i32) (local $j i32) (local $c i32) (local $seen i32) (local $mask i32) (local $v i32)
    ;; collect the variable names in order of appearance
    (local.set $j (i32.const 0))
    (block $scan_done
      (loop $scan
        (local.set $c (i32.load8_u (i32.add (local.get $expr) (local.get $j))))
        (br_if $scan_done (i32.eqz (local.get $c)))
        (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
          (then
            (local.set $seen (i32.const 0))
            (local.set $i (i32.const 0))
            (block $found_done
              (loop $found
                (br_if $found_done (i32.ge_u (local.get $i) (local.get $n)))
                (if (i32.eq (i32.load8_u (i32.add (i32.const 800) (local.get $i))) (local.get $c))
                  (then (local.set $seen (i32.const 1))))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (br $found)))
            (if (i32.eqz (local.get $seen))
              (then
                (i32.store8 (i32.add (i32.const 800) (local.get $n)) (local.get $c))
                (local.set $n (i32.add (local.get $n) (i32.const 1)))))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $scan)))
    ;; header: blank line, names, " : ", expression
    (call $putc (i32.const 10))
    (local.set $i (i32.const 0))
    (block $h_done
      (loop $h
        (br_if $h_done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $putc (i32.const 32))))
        (call $putc (i32.load8_u (i32.add (i32.const 800) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $h)))
    (call $putc (i32.const 32)) (call $putc (i32.const 58)) (call $putc (i32.const 32))
    (call $put_str (local.get $expr))
    (call $putc (i32.const 10))
    ;; one row per assignment, the first variable is the most significant bit
    (local.set $mask (i32.const 0))
    (block $rows_done
      (loop $rows
        (br_if $rows_done (i32.ge_u (local.get $mask) (i32.shl (i32.const 1) (local.get $n))))
        (local.set $i (i32.const 0))
        (block $r_done
          (loop $r
            (br_if $r_done (i32.ge_u (local.get $i) (local.get $n)))
            (local.set $v (i32.and
              (i32.shr_u (local.get $mask) (i32.sub (i32.sub (local.get $n) (i32.const 1)) (local.get $i)))
              (i32.const 1)))
            (i32.store8
              (i32.add (i32.const 512) (i32.load8_u (i32.add (i32.const 800) (local.get $i))))
              (local.get $v))
            (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $putc (i32.const 32))))
            (call $putc (i32.add (i32.const 48) (local.get $v)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $r)))
        (call $putc (i32.const 32)) (call $putc (i32.const 58)) (call $putc (i32.const 32))
        (global.set $text (local.get $expr))
        (global.set $pos (i32.const 0))
        (call $putc (i32.add (i32.const 48) (call $parse_or)))
        (call $putc (i32.const 10))
        (local.set $mask (i32.add (local.get $mask) (i32.const 1)))
        (br $rows))))

  ;; copies the next input line, trimmed, to 256 (NUL-terminated); returns its length
  (func $next_line (result i32) (local $c i32) (local $n i32) (local $p i32)
    (local.set $p (global.get $in_pos))
    (block $lead_done
      (loop $lead
        (local.set $c (i32.load8_u (local.get $p)))
        (br_if $lead_done (i32.and (i32.ne (local.get $c) (i32.const 32)) (i32.ne (local.get $c) (i32.const 9))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $lead)))
    (block $copy_done
      (loop $copy
        (local.set $c (i32.load8_u (local.get $p)))
        (br_if $copy_done (i32.or (i32.eqz (local.get $c)) (i32.eq (local.get $c) (i32.const 10))))
        (i32.store8 (i32.add (i32.const 256) (local.get $n)) (local.get $c))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $copy)))
    (if (i32.eq (local.get $c) (i32.const 10)) (then (local.set $p (i32.add (local.get $p) (i32.const 1)))))
    (global.set $in_pos (local.get $p))
    ;; trim trailing blanks and carriage returns
    (block $trim_done
      (loop $trim
        (br_if $trim_done (i32.eqz (local.get $n)))
        (local.set $c (i32.load8_u (i32.add (i32.const 255) (local.get $n))))
        (br_if $trim_done (i32.and (i32.and (i32.ne (local.get $c) (i32.const 32)) (i32.ne (local.get $c) (i32.const 13))) (i32.ne (local.get $c) (i32.const 9))))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $trim)))
    (i32.store8 (i32.add (i32.const 256) (local.get $n)) (i32.const 0))
    (local.get $n))

  (func $main (export "_start")
    ;; read stdin into 1024.. (one fd_read; the fixture is a few dozen bytes)
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.const 3000))
    (drop (call $fd_read (i32.const 0) (i32.const 0) (i32.const 1) (i32.const 8)))
    (block $quit
      (loop $again
        (call $put_str (i32.const 400))
        (br_if $quit (i32.eqz (call $next_line)))
        (call $table (i32.const 256))
        (br $again)))
    (call $put_str (i32.const 384))
    (call $flush))
)
