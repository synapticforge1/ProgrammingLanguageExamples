;; Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. Run: wasmtime run --dir . main.wasm. Works in work_wasm/ on the
;; preopened folder (fd 3); the truncation is the WASI call fd_filestat_set_size.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_filestat_get"
    (func $fd_filestat_get (param i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_filestat_set_size"
    (func $fd_filestat_set_size (param i32 i64) (result i32)))
  (import "wasi_snapshot_preview1" "proc_exit"
    (func $proc_exit (param i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory"
    (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory"
    (func $path_remove_directory (param i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 result   16..63 int scratch   64..67 opened fd   128..191 filestat (size at +32)
  ;;   640..751 poll_oneoff subscription, event, count
  ;;   256.. NUL-terminated strings   1024..1279 file data buffer   4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 256) "rsc/test.txt\00")
  (data (i32.const 288) "work_wasm\00")
  (data (i32.const 320) "work_wasm/test.txt\00")
  (data (i32.const 352) "work_wasm/missing.txt\00")
  (data (i32.const 384) "before: test.txt has \00")
  (data (i32.const 416) " bytes\0a\00")
  (data (i32.const 432) "Truncated test.txt to \00")
  (data (i32.const 464) "Requested file size isn't less than existing size\0a\00")
  (data (i32.const 528) "File not found\0a\00")
  (data (i32.const 560) "after: test.txt has \00")
  (data (i32.const 592) ": \00")
  (data (i32.const 608) " bytes\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $strlen (param $p i32) (result i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $n)))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

  (func $put_bytes (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $puts (param $p i32)
    (call $put_bytes (local.get $p) (call $strlen (local.get $p))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (call $put_bytes (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- file helpers (paths are relative to the preopened folder, fd 3) ----
  ;; open a path; returns the fd or -1
  (func $open (param $path i32) (param $oflags i32) (result i32)
    (if (i32.ne (call $path_open (i32.const 3) (i32.const 1) (local.get $path)
                  (call $strlen (local.get $path)) (local.get $oflags)
                  (i64.const 0x1fffffff) (i64.const 0x1fffffff) (i32.const 0) (i32.const 64))
                (i32.const 0))
      (then (return (i32.const -1))))
    (i32.load (i32.const 64)))

  ;; size of the file, or -1 when it cannot be opened
  (func $file_size (param $path i32) (result i32) (local $fd i32) (local $size i32)
    (local.set $fd (call $open (local.get $path) (i32.const 0)))
    (if (i32.lt_s (local.get $fd) (i32.const 0)) (then (return (i32.const -1))))
    (drop (call $fd_filestat_get (local.get $fd) (i32.const 128)))
    (local.set $size (i32.load (i32.const 160)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $size))

  ;; read the file into the buffer at 1024; returns the byte count
  (func $read_file (param $path i32) (result i32) (local $fd i32) (local $n i32)
    (local.set $fd (call $open (local.get $path) (i32.const 0)))
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.const 256))
    (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (local.set $n (i32.load (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $n))

  ;; create or overwrite the file with the first n bytes of the buffer
  (func $write_file (param $path i32) (param $n i32) (local $fd i32)
    (local.set $fd (call $open (local.get $path) (i32.const 9))) ;; O_CREAT | O_TRUNC
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  ;; the task: the two error cases, then fd_filestat_set_size
  (func $truncate_file (param $path i32) (param $new_size i32) (local $size i32) (local $fd i32)
    (local.set $size (call $file_size (local.get $path)))
    (if (i32.lt_s (local.get $size) (i32.const 0))
      (then (call $puts (i32.const 528)) (return)))
    (if (i32.ge_s (local.get $new_size) (local.get $size))
      (then (call $puts (i32.const 464)) (return)))
    (local.set $fd (call $open (local.get $path) (i32.const 0)))
    (drop (call $fd_filestat_set_size (local.get $fd) (i64.extend_i32_u (local.get $new_size))))
    (drop (call $fd_close (local.get $fd)))
    (call $puts (i32.const 432))
    (call $put_int (local.get $new_size))
    (call $puts (i32.const 416)))

  ;; sleep 20 ms: one relative CLOCK subscription (48 bytes at 640) to poll_oneoff
  (func $sleep20
    (i64.store (i32.const 640) (i64.const 0))
    (i64.store (i32.const 648) (i64.const 0))
    (i32.store (i32.const 656) (i32.const 1))
    (i64.store (i32.const 664) (i64.const 20000000))
    (i64.store (i32.const 672) (i64.const 0))
    (i64.store (i32.const 680) (i64.const 0))
    (drop (call $poll_oneoff (i32.const 640) (i32.const 704) (i32.const 1) (i32.const 740))))

  ;; retries removal (Windows can briefly hold a deleted file): up to 50 tries, 20 ms apart
  (func $cleanup (local $i i32) (local $e i32)
    (loop $again
      (drop (call $path_unlink_file (i32.const 3) (i32.const 320) (i32.const 18)))
      (local.set $e (call $path_remove_directory (i32.const 3) (i32.const 288) (i32.const 9)))
      ;; 0 = removed, 44 = no such entry
      (if (i32.and (i32.ne (local.get $e) (i32.const 0)) (i32.ne (local.get $e) (i32.const 44)))
        (then
          (call $sleep20)
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $again (i32.lt_u (local.get $i) (i32.const 50))))))
    ;; still there after 50 tries: fail
    (if (i32.and (i32.ne (local.get $e) (i32.const 0)) (i32.ne (local.get $e) (i32.const 44)))
      (then (call $proc_exit (i32.const 1)))))

  (func $main (export "_start") (local $n i32)
    (call $cleanup)
    (drop (call $path_create_directory (i32.const 3) (i32.const 288) (i32.const 9)))
    (call $write_file (i32.const 320) (call $read_file (i32.const 256)))

    (call $puts (i32.const 384))
    (call $put_int (call $file_size (i32.const 320)))
    (call $puts (i32.const 416))

    (call $truncate_file (i32.const 320) (i32.const 10))

    (call $puts (i32.const 560))
    (call $put_int (call $file_size (i32.const 320)))
    (call $puts (i32.const 608))
    (call $puts (i32.const 592))
    (local.set $n (call $read_file (i32.const 320)))
    (call $put_bytes (i32.const 1024) (local.get $n))
    (call $putc (i32.const 10))

    (call $truncate_file (i32.const 320) (i32.const 10))
    (call $truncate_file (i32.const 352) (i32.const 5))
    (call $flush)
    (call $cleanup))
)
