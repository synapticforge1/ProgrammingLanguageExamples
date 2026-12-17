;; Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has module `global`s and function `local`s but no nested functions or closures, so the outer x is passed as a parameter.
;; Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)

  ;; prefixes: 0 (29 bytes), 32 (32), 64 (30), 96 (41); values: 144 "scope local" (11),
  ;; 160 "From scope at outerfunc" (23), 192 "From global scope" (17); 224 newline
  (data (i32.const 0)   "scoped_local scope gives x = ")
  (data (i32.const 32)  "scoped_nonlocal scope gives x = ")
  (data (i32.const 64)  "scoped_global scope gives x = ")
  (data (i32.const 96)  "scoped_notdefinedlocally scope gives x = ")
  (data (i32.const 144) "scope local")
  (data (i32.const 160) "From scope at outerfunc")
  (data (i32.const 192) "From global scope")
  (data (i32.const 224) "\0a")

  ;; the global x: a module-level variable (offset and length of its text)
  (global $x_ptr (mut i32) (i32.const 192))
  (global $x_len (mut i32) (i32.const 17))

  (func $puts (param $ptr i32) (param $len i32)
    (i32.store (i32.const 512) (local.get $ptr))
    (i32.store (i32.const 516) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 512) (i32.const 1) (i32.const 520))))

  (func $line (param $pp i32) (param $pl i32) (param $vp i32) (param $vl i32)
    (call $puts (local.get $pp) (local.get $pl))
    (call $puts (local.get $vp) (local.get $vl))
    (call $puts (i32.const 224) (i32.const 1)))

  (func $scoped_local
    (local $x_ptr i32) (local $x_len i32)   ;; local $x_ptr and global $x_ptr are separate namespaces
    (local.set $x_ptr (i32.const 144))
    (local.set $x_len (i32.const 11))
    (call $line (i32.const 0) (i32.const 29) (local.get $x_ptr) (local.get $x_len)))

  (func $scoped_nonlocal (param $outer_ptr i32) (param $outer_len i32)
    (call $line (i32.const 32) (i32.const 32) (local.get $outer_ptr) (local.get $outer_len)))

  (func $scoped_global
    (call $line (i32.const 64) (i32.const 30) (global.get $x_ptr) (global.get $x_len)))

  (func $scoped_notdefinedlocally (param $outer_ptr i32) (param $outer_len i32)
    (call $line (i32.const 96) (i32.const 41) (local.get $outer_ptr) (local.get $outer_len)))

  (func $outerfunc
    (local $x_ptr i32) (local $x_len i32)
    (local.set $x_ptr (i32.const 160))
    (local.set $x_len (i32.const 23))
    (call $scoped_local)
    (call $scoped_nonlocal (local.get $x_ptr) (local.get $x_len))
    (call $scoped_global)
    (call $scoped_notdefinedlocally (local.get $x_ptr) (local.get $x_len)))

  (func (export "_start")
    (call $outerfunc))
)
