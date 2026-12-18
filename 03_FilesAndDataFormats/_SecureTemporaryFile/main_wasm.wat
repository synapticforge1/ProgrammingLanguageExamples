;; Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1: WASI cannot reach the OS temp folder, so the file is created in work_wasm/ on the preopened folder (fd 3, --dir .) with path_open O_CREAT|O_EXCL under a random name (random_get), a name collision picks a new name, and work_wasm/ is removed at the end; removal retries (Windows can briefly hold a deleted file).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_seek"
    (func $fd_seek (param i32 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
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
  (import "wasi_snapshot_preview1" "random_get"
    (func $random_get (param i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes transferred, 16..19 opened fd, 20..23 random bytes,
  ;; 2048.. strings, 3000.. poll_oneoff buffers, 3304 filestat, 3400 seek result, 3500.. read buffer
  (data (i32.const 2048) "work_wasm")                                    ;; 9 bytes
  (data (i32.const 2064) "work_wasm/example_00000000.tmp")                ;; 30 bytes (the 8 zeros become random hex)
  (data (i32.const 2112) "Temporary file created exclusively - Exists: ") ;; 45 bytes
  (data (i32.const 2176) "true\0a")                                       ;; 5 bytes
  (data (i32.const 2192) "false\0a")                                      ;; 6 bytes
  (data (i32.const 2208) "Wrote and read back: ")                         ;; 21 bytes
  (data (i32.const 2240) "Cleanup Check - Exists: ")                      ;; 24 bytes
  (data (i32.const 2272) "Hello, temporary file")                         ;; 21 bytes
  (data (i32.const 2304) "\0a")                                           ;; 1 byte

  (func $print (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; the file named by the temp path is there when path_filestat_get succeeds: print true or false
  (func $print_exists
    (if (i32.eqz (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2064) (i32.const 30) (i32.const 3304)))
      (then (call $print (i32.const 2176) (i32.const 5)))
      (else (call $print (i32.const 2192) (i32.const 6)))))

  (func $hex (param $n i32) (result i32)
    (if (result i32) (i32.lt_u (local.get $n) (i32.const 10))
      (then (i32.add (local.get $n) (i32.const 48)))
      (else (i32.add (local.get $n) (i32.const 87)))))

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
        (drop (call $path_unlink_file (i32.const 3) (i32.const 2064) (i32.const 30)))
        (drop (call $path_remove_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
        ;; the folder is gone when path_filestat_get fails
        (br_if $done (i32.ne (call $path_filestat_get (i32.const 3) (i32.const 0) (i32.const 2048) (i32.const 9) (i32.const 3304)) (i32.const 0)))
        (call $sleep20ms)
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $again (i32.lt_u (local.get $i) (i32.const 50))))))

  ;; create the file exclusively under a random name; returns 1 when it exists now (its fd is at 16)
  (func $create_temp (result i32) (local $try i32) (local $k i32) (local $b i32)
    (loop $again
      (drop (call $random_get (i32.const 20) (i32.const 4)))
      (local.set $k (i32.const 0))
      (loop $hexloop
        (local.set $b (i32.load8_u (i32.add (i32.const 20) (local.get $k))))
        (i32.store8 (i32.add (i32.const 2082) (i32.shl (local.get $k) (i32.const 1)))
                    (call $hex (i32.shr_u (local.get $b) (i32.const 4))))
        (i32.store8 (i32.add (i32.const 2083) (i32.shl (local.get $k) (i32.const 1)))
                    (call $hex (i32.and (local.get $b) (i32.const 15))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br_if $hexloop (i32.lt_u (local.get $k) (i32.const 4))))
      ;; oflags CREAT|EXCL = 1|4 = 5, rights fd_read|fd_seek|fd_write = 2|4|64 = 70
      (if (i32.eqz (call $path_open (i32.const 3) (i32.const 0) (i32.const 2064) (i32.const 30)
                         (i32.const 5) (i64.const 70) (i64.const 0) (i32.const 0) (i32.const 16)))
        (then (return (i32.const 1))))
      (local.set $try (i32.add (local.get $try) (i32.const 1)))
      (br_if $again (i32.lt_u (local.get $try) (i32.const 100))))
    (i32.const 0))

  (func $main (export "_start") (local $fd i32)
    (call $remove_work)
    (drop (call $path_create_directory (i32.const 3) (i32.const 2048) (i32.const 9)))
    (if (call $create_temp)
      (then
        (local.set $fd (i32.load (i32.const 16)))
        (call $print (i32.const 2112) (i32.const 45))
        (call $print_exists)

        ;; write the text, seek back to the start, read it again
        (i32.store (i32.const 0) (i32.const 2272))
        (i32.store (i32.const 4) (i32.const 21))
        (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (drop (call $fd_seek (local.get $fd) (i64.const 0) (i32.const 0) (i32.const 3400)))
        (i32.store (i32.const 0) (i32.const 3500))
        (i32.store (i32.const 4) (i32.const 64))
        (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (call $print (i32.const 2208) (i32.const 21))
        (call $print (i32.const 3500) (i32.load (i32.const 8)))
        (call $print (i32.const 2304) (i32.const 1))
        (drop (call $fd_close (local.get $fd)))

        (drop (call $path_unlink_file (i32.const 3) (i32.const 2064) (i32.const 30)))
        (call $print (i32.const 2240) (i32.const 24))
        (call $print_exists)))
    (call $remove_work))
)
