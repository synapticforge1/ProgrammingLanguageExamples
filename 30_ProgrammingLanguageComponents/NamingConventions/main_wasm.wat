;; Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no identifiers in the binary format: the names below are text-format names only, so this program
;; writes its listing from data segments (an emulation, D73) and computes the two numbers it prints.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..63 int scratch, 1024+ NUL-terminated lines 512 bytes apart, 4096+ more text
  (global $out (mut i32) (i32.const 8192))
  (global $SOLAR_DIAMETER i32 (i32.const 1390000))
  (global $planet_count i32 (i32.const 4))
  (data (i32.const 1024) "Naming conventions: WebAssembly")
  (data (i32.const 1536) "module: the text format has one (module ...); imports name a module and a field (wasi_snapshot_preview1 fd_write); files main_wasm.wat")
  (data (i32.const 2048) "type: value types are lower case (i32, i64, f32, f64); this program declares no named types")
  (data (i32.const 2560) "function: $snake_case identifiers ($solar_show_diameter, $put_str); the $ names exist only in the text format")
  (data (i32.const 3072) "variable: $snake_case locals and globals ($planet_count, $out)")
  (data (i32.const 3584) "constant: $UPPER_SNAKE_CASE immutable globals ($SOLAR_DIAMETER); nothing enforces it")
  (data (i32.const 4096) "private: no visibility keyword: only what is exported by name (memory, _start) is visible outside")
  (data (i32.const 4608) "use: ")
  (data (i32.const 5120) " planets, home is Earth\0a")
  (data (i32.const 5376) "use: The diameter of the sun is approximately ")
  (data (i32.const 5504) " km\0a")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; copy the NUL-terminated text at $p to the output buffer
  (func $put_str (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $put_line (param $p i32)
    (call $put_str (local.get $p))
    (call $putc (i32.const 10)))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $solar_show_diameter
    (call $put_str (i32.const 5376))
    (call $put_int (global.get $SOLAR_DIAMETER))
    (call $put_str (i32.const 5504)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func (export "_start") (local $i i32)
    (loop $lines
      (call $put_line (i32.add (i32.const 1024) (i32.mul (local.get $i) (i32.const 512))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $lines (i32.lt_u (local.get $i) (i32.const 7))))
    ;; the eighth text is the prefix of the planet line: "use: " then the count then the rest
    (call $put_str (i32.const 4608))
    (call $put_int (global.get $planet_count))
    (call $put_str (i32.const 5120))
    (call $solar_show_diameter)
    (call $flush)))
