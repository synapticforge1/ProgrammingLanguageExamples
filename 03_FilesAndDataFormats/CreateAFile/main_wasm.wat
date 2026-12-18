;; Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: works in work_wasm/ on the preopened folder (fd 3, --dir .) and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory"
    (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory"
    (func $path_remove_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_filestat_get"
    (func $path_filestat_get (param i32 i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 16..19 opened fd, 2048.. strings
  (data (i32.const 2048) "work_wasm")                       ;; 9 bytes
  (data (i32.const 2064) "work_wasm/docs")                  ;; 14 bytes
  (data (i32.const 2080) "work_wasm/output.txt")            ;; 20 bytes
  (data (i32.const 2112) "docs successfully created\0a")      ;; 26 bytes
  (data (i32.const 2144) "output.txt successfully created\0a") ;; 32 bytes
  (data (i32.const 2192) "docs already exists\0a")           ;; 20 bytes
  (data (i32.const 2224) "output.txt already exists\0a")     ;; 26 bytes
  (data (i32.const 2272) "Filesystem root skipped (D82): creating files there needs administrator rights\0a")  ;; 79 bytes

  (func $print (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; sleep 20 ms with one relative clock subscription (poll_oneoff); subscription at 3000, events at 3100
  (func $sleep20ms
    (i64.store (i32.const 3000) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 3008) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 3016) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 3024) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 3032) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 3040) (i32.const 0))        ;; relative
    (drop (call $poll_oneoff (i32.const 3000) (i32.const 3100) (i32.const 1) (i32.const 3200))))

  ;; Windows can briefly hold a deleted file, so removal retries (up to 50 times, 20 ms apart)
  (func $remove_work (local $i i32)
    (block $done
      (loop $again
        (drop (call $path_unlink_file (i32.const 3) (i32.const 2080) (i32.const 20)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 2064) (i32.const 14)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
        ;; the folder is gone when path_filestat_get fails
        (br_if $done (i32.ne (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 9) (i32.const 3300)) (i32.const 0)))
        (call $sleep20ms)
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $again (i32.lt_u (local.get $i) (i32.const 50))))))

  (func $main (export "_start")
    (call $remove_work)
    (drop (call $path_create_directory (i32.const 3) (i32.const 2048) (i32.const 9)))

    ;; docs/
    (if (i32.eqz (call $path_create_directory (i32.const 3) (i32.const 2064) (i32.const 14)))
      (then (call $print (i32.const 2112) (i32.const 26)))
      (else (call $print (i32.const 2192) (i32.const 20))))

    ;; output.txt: oflags CREAT|EXCL = 1|4 = 5, rights fd_write = 64
    (if (i32.eqz (call $path_open (i32.const 3) (i32.const 0) (i32.const 2080) (i32.const 20)
                       (i32.const 5) (i64.const 64) (i64.const 0) (i32.const 0) (i32.const 16)))
      (then
        (drop (call $fd_close (i32.load (i32.const 16))))
        (call $print (i32.const 2144) (i32.const 32)))
      (else (call $print (i32.const 2224) (i32.const 26))))

    (call $print (i32.const 2272) (i32.const 79))
    (call $remove_work))
)
