;; Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no objects or method-missing hook: the "object" is a table of method names and function-table
;; indexes in memory, and $call answers a name that is not in it. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (type $method (func))
  (memory (export "memory") 1)
  (table 2 funcref)
  (elem (i32.const 0) $foo $bar)

  ;; Memory layout:
  ;;   0..7 iovec for fd_write    8..11 bytes-written result    4096.. output buffer (flushed once)
  ;;   128 "foo"  132 "bar"  136 "grill"  144 "ding"  152 "dong"
  ;;   160 method table, 12 bytes per entry: name pointer, name length, function-table index
  ;;   256 "this is foo\n"  272 "this is bar\n"  288 "tried to handle unknown method "
  ;;   336 "it had arguments: ('"  368 "',)\n"
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 128) "foo")
  (data (i32.const 132) "bar")
  (data (i32.const 136) "grill")
  (data (i32.const 144) "ding")
  (data (i32.const 152) "dong")
  (data (i32.const 160)
    "\80\00\00\00" "\03\00\00\00" "\00\00\00\00"   ;; foo -> table index 0
    "\84\00\00\00" "\03\00\00\00" "\01\00\00\00")  ;; bar -> table index 1
  (data (i32.const 256) "this is foo\n")
  (data (i32.const 272) "this is bar\n")
  (data (i32.const 288) "tried to handle unknown method ")
  (data (i32.const 336) "it had arguments: ('")
  (data (i32.const 368) "',)\n")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the object's methods ----
  (func $foo (call $puts (i32.const 256) (i32.const 12)))
  (func $bar (call $puts (i32.const 272) (i32.const 12)))

  ;; 1 when the two byte strings are equal
  (func $streq (param $p i32) (param $n i32) (param $q i32) (param $m i32) (result i32) (local $i i32)
    (if (i32.ne (local.get $n) (local.get $m)) (then (return (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.ne (i32.load8_u (i32.add (local.get $p) (local.get $i)))
                    (i32.load8_u (i32.add (local.get $q) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; call the method called name (np, nl) with at most one argument (ap, al); al = 0 means none
  (func $call (param $np i32) (param $nl i32) (param $ap i32) (param $al i32) (local $i i32) (local $e i32)
    (block $unknown
      (loop $next
        (br_if $unknown (i32.ge_u (local.get $i) (i32.const 2)))
        (local.set $e (i32.add (i32.const 160) (i32.mul (local.get $i) (i32.const 12))))
        (if (call $streq (local.get $np) (local.get $nl)
                          (i32.load (local.get $e)) (i32.load (i32.add (local.get $e) (i32.const 4))))
          (then
            (call_indirect (type $method) (i32.load (i32.add (local.get $e) (i32.const 8))))
            (return)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $puts (i32.const 288) (i32.const 31))
    (call $puts (local.get $np) (local.get $nl))
    (call $putc (i32.const 10))
    (if (i32.ne (local.get $al) (i32.const 0))
      (then
        (call $puts (i32.const 336) (i32.const 20))
        (call $puts (local.get $ap) (local.get $al))
        (call $puts (i32.const 368) (i32.const 4)))))

  (func (export "_start")
    (call $call (i32.const 128) (i32.const 3) (i32.const 0) (i32.const 0))    ;; foo
    (call $call (i32.const 132) (i32.const 3) (i32.const 0) (i32.const 0))    ;; bar
    (call $call (i32.const 136) (i32.const 5) (i32.const 0) (i32.const 0))    ;; grill
    (call $call (i32.const 144) (i32.const 4) (i32.const 152) (i32.const 4))  ;; ding "dong"
    (call $flush)))
