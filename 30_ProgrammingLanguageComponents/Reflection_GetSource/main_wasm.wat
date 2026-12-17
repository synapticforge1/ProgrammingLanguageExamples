;; Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no reflection (D73), so the program reads its own source file, main_wasm.wat, from the preopened
;; directory, finds the definition of $some_func and prints its name, file, line and source text.
;; wat2wasm main_wasm.wat -o main.wasm && wasmtime run --dir . main.wasm
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "path_open"
    (func $path_open (param i32 i32 i32 i32 i32 i64 i64 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_close"
    (func $fd_close (param i32) (result i32)))
  (memory (export "memory") 2)

  ;; 256: "main_wasm.wat" (13)   288: "  (func $some_func" (18)   320: "  )" (3)
  ;; 352: the header lines up to the line number (81)   448: the end of the number line and "Source" (20)
  (data (i32.const 256) "main_wasm.wat")
  (data (i32.const 288) "  (func $some_func")
  (data (i32.const 320) "  )")
  (data (i32.const 352) "Name of function : some_func\nName of file     : main_wasm.wat\nLine number      : ")
  (data (i32.const 448) "\nSource           :\n")
  (data (i32.const 480) "some_func called\n")

  (func $some_func (export "some_func")
    (call $write (i32.const 480) (i32.const 16))
  )

  ;; write(ptr, len) to stdout
  (func $write (param $ptr i32) (param $len i32)
    (i32.store (i32.const 16) (local.get $ptr))
    (i32.store (i32.const 20) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 16) (i32.const 1) (i32.const 24)))
  )

  ;; 1 when the n bytes at a and b are equal
  (func $memeq (param $a i32) (param $b i32) (param $n i32) (result i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $a) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $b) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)
      )
    )
    (i32.const 1)
  )

  ;; print n (below 1000) in decimal
  (func $put_int (param $n i32)
    (local $p i32)
    (local.set $p (i32.const 200))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
      (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
      (br_if $digits (local.get $n))
    )
    (call $write (local.get $p) (i32.sub (i32.const 200) (local.get $p)))
  )

  (func $main (export "_start")
    (local $fd i32) (local $i i32) (local $end i32) (local $start i32) (local $len i32) (local $line i32) (local $found i32)
    ;; open the file (rights: fd_read only) and read it to offset 4096
    (if (call $path_open (i32.const 3) (i32.const 0) (i32.const 256) (i32.const 13) (i32.const 0)
          (i64.const 2) (i64.const 0) (i32.const 0) (i32.const 8))
      (then (return)))
    (local.set $fd (i32.load (i32.const 8)))
    (i32.store (i32.const 32) (i32.const 4096))
    (i32.store (i32.const 36) (i32.const 60000))
    (drop (call $fd_read (local.get $fd) (i32.const 32) (i32.const 1) (i32.const 8)))
    (drop (call $fd_close (local.get $fd)))
    (local.set $i (i32.const 4096))
    (local.set $end (i32.add (i32.const 4096) (i32.load (i32.const 8))))
    (local.set $start (local.get $i))
    (local.set $line (i32.const 1))
    (block $done
      (loop $scan
        (br_if $done (i32.ge_u (local.get $i) (local.get $end)))
        (if (i32.eq (i32.load8_u (local.get $i)) (i32.const 10))
          (then
            (local.set $len (i32.sub (local.get $i) (local.get $start)))
            (if (i32.and (i32.eqz (local.get $found))
                  (i32.and (i32.ge_u (local.get $len) (i32.const 18))
                           (call $memeq (local.get $start) (i32.const 288) (i32.const 18))))
              (then
                (local.set $found (i32.const 1))
                (call $write (i32.const 352) (i32.const 81))
                (call $put_int (local.get $line))
                (call $write (i32.const 448) (i32.const 20))))
            (if (local.get $found)
              (then
                (call $write (local.get $start) (i32.add (local.get $len) (i32.const 1)))
                (br_if $done (i32.and (i32.eq (local.get $len) (i32.const 3))
                                      (call $memeq (local.get $start) (i32.const 320) (i32.const 3))))))
            (local.set $start (i32.add (local.get $i) (i32.const 1)))
            (local.set $line (i32.add (local.get $line) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)
      )
    )
  )
)
