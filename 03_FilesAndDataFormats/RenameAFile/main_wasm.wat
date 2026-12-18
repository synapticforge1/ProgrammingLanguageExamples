;; Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: path_create_directory, path_rename, path_unlink_file and path_remove_directory on the preopened directory (fd 3), so run it with the folder preopened: wasmtime run --dir . main_wasm.wat
;; Changed (D82): works in a fresh work_wasm/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried (poll_oneoff sleeps 20 ms). Removal of the work folder is retried too (Windows can briefly hold a deleted file).
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read" (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close" (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory" (func $path_mkdir (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory" (func $path_rmdir (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file" (func $path_unlink (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_rename" (func $path_rename (param i32 i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_filestat_get" (func $path_filestat_get (param i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff" (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7 iovec   8..11 byte count   12..15 fd   64..127 filestat   128..175 poll subscription   192..223 poll event   224 event count
  ;;   256.. names and messages (NUL-terminated)
  ;;   4096..8191 file buffer   16384.. output buffer
  (data (i32.const 256) "work_wasm\00")
  (data (i32.const 288) "work_wasm/docs\00")
  (data (i32.const 320) "docs/input.txt\00")
  (data (i32.const 352) "work_wasm/docs/input.txt\00")
  (data (i32.const 384) "work_wasm/docs/output.txt\00")
  (data (i32.const 416) "work_wasm/mydocs\00")
  (data (i32.const 448) "work_wasm/mydocs/output.txt\00")
  (data (i32.const 512) "Renamed docs/input.txt to docs/output.txt\0a\00")
  (data (i32.const 576) "Renamed docs to mydocs\0a\00")
  (data (i32.const 608) "mydocs/output.txt exists: \00")
  (data (i32.const 640) "true\0a\00")
  (data (i32.const 656) "false\0a\00")
  (data (i32.const 672) "Filesystem root: skipped (needs administrator rights)\0a\00")

  (global $out (mut i32) (i32.const 16384))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32)
    (loop $l
      (if (i32.load8_u (local.get $p))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $l)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  (func $strlen (param $p i32) (result i32)
    (local $n i32)
    (loop $l
      (if (i32.load8_u (i32.add (local.get $p) (local.get $n)))
        (then
          (local.set $n (i32.add (local.get $n) (i32.const 1)))
          (br $l))))
    (local.get $n))

  ;; Sleep 20 ms with a monotonic-clock subscription of poll_oneoff.
  (func $sleep20
    (i64.store (i32.const 128) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 136) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 144) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 152) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 160) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 168) (i32.const 0))        ;; flags: relative
    (drop (call $poll_oneoff (i32.const 128) (i32.const 192) (i32.const 1) (i32.const 224))))

  ;; Rename old to new (both NUL-terminated), retrying; returns 1 on success.
  (func $rename (param $old i32) (param $new i32) (result i32)
    (local $i i32)
    (loop $l
      (if (i32.eqz (call $path_rename (i32.const 3) (local.get $old) (call $strlen (local.get $old))
                         (i32.const 3) (local.get $new) (call $strlen (local.get $new))))
        (then (return (i32.const 1))))
      (call $sleep20)
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 100))))
    (i32.const 0))

  (func $exists (param $p i32) (result i32)
    (i32.eqz (call $path_filestat_get (i32.const 3) (i32.const 1) (local.get $p) (call $strlen (local.get $p)) (i32.const 64))))

  ;; Read a whole file into the file buffer; returns the byte count.
  (func $read_file (param $name i32) (result i32)
    (local $fd i32) (local $n i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $name) (call $strlen (local.get $name)) (i32.const 0)
            (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return (i32.const 0))))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.const 4096))
    (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (local.set $n (i32.load (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (local.get $n))

  ;; Write n bytes of the file buffer to a file, creating or truncating it (O_CREAT|O_TRUNC = 9).
  (func $write_file (param $name i32) (param $n i32)
    (local $fd i32)
    (if (i32.ne
          (call $path_open (i32.const 3) (i32.const 0) (local.get $name) (call $strlen (local.get $name)) (i32.const 9)
            (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12))
          (i32.const 0))
      (then (return)))
    (local.set $fd (i32.load (i32.const 12)))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd))))

  ;; Remove whatever the work folder holds (errors ignored), deepest first.
  (func $remove_work
    (drop (call $path_unlink (i32.const 3) (i32.const 448) (call $strlen (i32.const 448))))
    (drop (call $path_unlink (i32.const 3) (i32.const 384) (call $strlen (i32.const 384))))
    (drop (call $path_unlink (i32.const 3) (i32.const 352) (call $strlen (i32.const 352))))
    (drop (call $path_rmdir (i32.const 3) (i32.const 416) (call $strlen (i32.const 416))))
    (drop (call $path_rmdir (i32.const 3) (i32.const 288) (call $strlen (i32.const 288))))
    (drop (call $path_rmdir (i32.const 3) (i32.const 256) (call $strlen (i32.const 256)))))

  ;; Retry the removal while the work folder is still there (Windows can briefly hold a deleted file).
  (func $remove_work_retry
    (local $i i32)
    (loop $l
      (call $remove_work)
      (if (call $exists (i32.const 256))
        (then
          (call $sleep20)
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $l (i32.lt_u (local.get $i) (i32.const 50)))))))

  (func $main (export "_start")
    (call $remove_work_retry)
    (drop (call $path_mkdir (i32.const 3) (i32.const 256) (call $strlen (i32.const 256))))
    (drop (call $path_mkdir (i32.const 3) (i32.const 288) (call $strlen (i32.const 288))))
    (call $write_file (i32.const 352) (call $read_file (i32.const 320)))

    (if (call $rename (i32.const 352) (i32.const 384))
      (then (call $put_cstr (i32.const 512))))
    (if (call $rename (i32.const 288) (i32.const 416))
      (then (call $put_cstr (i32.const 576))))
    (call $put_cstr (i32.const 608))
    (if (call $exists (i32.const 448))
      (then (call $put_cstr (i32.const 640)))
      (else (call $put_cstr (i32.const 656))))
    (call $remove_work_retry)
    (call $put_cstr (i32.const 672))
    (call $flush)))
