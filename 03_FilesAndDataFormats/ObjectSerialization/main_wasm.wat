;; Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI preview 1. WebAssembly has no classes or serialization library: an object is a 12-byte record
;; in linear memory (tag, name pointer, name length), Person's constructor calls Entity's and overrides the name, and the objects are
;; written by hand (tag byte, 32-bit length, name) to work_wasm/objects.dat on the preopened folder (fd 3, --dir .) (D82); removal retries (Windows can briefly hold a deleted file).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_create_directory"
    (func $path_create_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_remove_directory"
    (func $path_remove_directory (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_unlink_file"
    (func $path_unlink_file (param i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "poll_oneoff"
    (func $poll_oneoff (param i32 i32 i32 i32) (result i32)))

  ;; Memory layout: 0..7 iovec, 8..11 count result, 12..15 opened fd, 128 poll subscription, 192 poll event, 224 event count,
  ;; 256 "work_wasm" (9), 288 "work_wasm/objects.dat" (21), 320 "Cletus" (6), 336 "Entity" (6),
  ;; 352 "Serialized...\n" (14), 384 "Unserialized...\n" (16), 416 "\n" (1),
  ;; 512 instance1, 528 instance2 (objects), 544 and 560 the objects read back, 4096 bytes to write, 8192 bytes read
  (memory (export "memory") 1)
  (data (i32.const 256) "work_wasm")
  (data (i32.const 288) "work_wasm/objects.dat")
  (data (i32.const 320) "Cletus")
  (data (i32.const 336) "Entity")
  (data (i32.const 352) "Serialized...\0a")
  (data (i32.const 384) "Unserialized...\0a")
  (data (i32.const 416) "\0a")

  ;; print len bytes at ptr on stdout
  (func $puts (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; Entity: tag 0, name "Entity"
  (func $new_entity (param $obj i32)
    (i32.store (local.get $obj) (i32.const 0))
    (i32.store offset=4 (local.get $obj) (i32.const 336))
    (i32.store offset=8 (local.get $obj) (i32.const 6)))

  ;; Person inherits from Entity and overrides the constructor: tag 1, name "Cletus"
  (func $new_person (param $obj i32)
    (call $new_entity (local.get $obj))
    (i32.store (local.get $obj) (i32.const 1))
    (i32.store offset=4 (local.get $obj) (i32.const 320)))

  ;; print the object's name and a newline
  (func $print_name (param $obj i32)
    (call $puts (i32.load offset=4 (local.get $obj)) (i32.load offset=8 (local.get $obj)))
    (call $puts (i32.const 416) (i32.const 1)))

  ;; serialize: tag byte, 32-bit little-endian length, name bytes at 4096+pos; returns the new pos
  (func $serialize (param $obj i32) (param $pos i32) (result i32)
    (local $dst i32) (local $src i32) (local $len i32) (local $i i32)
    (local.set $dst (i32.add (i32.const 4096) (local.get $pos)))
    (local.set $src (i32.load offset=4 (local.get $obj)))
    (local.set $len (i32.load offset=8 (local.get $obj)))
    (i32.store8 (local.get $dst) (i32.load (local.get $obj)))
    (i32.store offset=1 (local.get $dst) (local.get $len))
    (loop $copy
      (if (i32.lt_u (local.get $i) (local.get $len))
        (then
          (i32.store8 (i32.add (local.get $dst) (i32.add (i32.const 5) (local.get $i)))
                      (i32.load8_u (i32.add (local.get $src) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $copy))))
    (i32.add (local.get $pos) (i32.add (i32.const 5) (local.get $len))))

  ;; unserialize one object from the bytes at src into obj (the tag byte decides the class); returns the pos after it
  (func $unserialize (param $obj i32) (param $src i32) (result i32)
    (local $len i32)
    (local.set $len (i32.load offset=1 (local.get $src)))
    (i32.store (local.get $obj) (i32.load8_u (local.get $src)))
    (i32.store offset=4 (local.get $obj) (i32.add (local.get $src) (i32.const 5)))
    (i32.store offset=8 (local.get $obj) (local.get $len))
    (i32.add (local.get $src) (i32.add (i32.const 5) (local.get $len))))

  ;; Sleep 20 ms with a monotonic-clock subscription of poll_oneoff.
  (func $sleep20
    (i64.store (i32.const 128) (i64.const 0))          ;; userdata
    (i32.store8 (i32.const 136) (i32.const 0))         ;; tag: clock
    (i32.store (i32.const 144) (i32.const 1))          ;; clock id: monotonic
    (i64.store (i32.const 152) (i64.const 20000000))   ;; timeout in ns
    (i64.store (i32.const 160) (i64.const 0))          ;; precision
    (i32.store16 (i32.const 168) (i32.const 0))        ;; flags: relative
    (drop (call $poll_oneoff (i32.const 128) (i32.const 192) (i32.const 1) (i32.const 224))))

  ;; Remove work_wasm/objects.dat and work_wasm, retrying up to 50 times with a 20 ms sleep until the folder is gone
  ;; (errno 0 = removed, 44 = not there); Windows can briefly hold a deleted file.
  (func $cleanup (local $i i32) (local $rc i32)
    (loop $again
      (drop (call $path_unlink_file (i32.const 3) (i32.const 288) (i32.const 21)))
      (local.set $rc (call $path_remove_directory (i32.const 3) (i32.const 256) (i32.const 9)))
      (if (i32.and (i32.ne (local.get $rc) (i32.const 0)) (i32.ne (local.get $rc) (i32.const 44)))
        (then
          (call $sleep20)
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $again (i32.lt_u (local.get $i) (i32.const 50)))))))

  (func $main (export "_start")
    (local $fd i32) (local $n i32) (local $len i32) (local $pos i32)
    (call $new_person (i32.const 512))
    (call $print_name (i32.const 512))
    (call $new_entity (i32.const 528))
    (call $print_name (i32.const 528))

    (call $cleanup)
    (drop (call $path_create_directory (i32.const 3) (i32.const 256) (i32.const 9)))

    ;; Serialize: oflags 9 = create + truncate; rights: everything
    (local.set $pos (call $serialize (i32.const 512) (i32.const 0)))
    (local.set $pos (call $serialize (i32.const 528) (local.get $pos)))
    (if (i32.eqz
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 288) (i32.const 21) (i32.const 9)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12)))
      (then
        (local.set $fd (i32.load (i32.const 12)))
        (i32.store (i32.const 0) (i32.const 4096))
        (i32.store (i32.const 4) (local.get $pos))
        (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
        (drop (call $fd_close (local.get $fd)))))
    (call $puts (i32.const 352) (i32.const 14))

    ;; Unserialize: read the file back to 8192
    (if (i32.eqz
          (call $path_open (i32.const 3) (i32.const 0) (i32.const 288) (i32.const 21) (i32.const 0)
                           (i64.const 0x1fffffff) (i64.const 0) (i32.const 0) (i32.const 12)))
      (then
        (local.set $fd (i32.load (i32.const 12)))
        (block $eof
          (loop $read
            (i32.store (i32.const 0) (i32.add (i32.const 8192) (local.get $len)))
            (i32.store (i32.const 4) (i32.sub (i32.const 4000) (local.get $len)))
            (drop (call $fd_read (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8)))
            (local.set $n (i32.load (i32.const 8)))
            (br_if $eof (i32.eqz (local.get $n)))
            (local.set $len (i32.add (local.get $len) (local.get $n)))
            (br $read)))
        (drop (call $fd_close (local.get $fd)))))
    (local.set $pos (call $unserialize (i32.const 544) (i32.const 8192)))
    (drop (call $unserialize (i32.const 560) (local.get $pos)))
    (call $puts (i32.const 384) (i32.const 16))

    (call $print_name (i32.const 544))
    (call $print_name (i32.const 560))
    (call $cleanup))
)
