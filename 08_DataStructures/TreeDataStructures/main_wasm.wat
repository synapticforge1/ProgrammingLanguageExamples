;; Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   128..359 string literals
  ;;   1024..   nest nodes, 32 bytes each: name_ptr, name_len, nkids, kid0..kid3
  ;;   3072..   indent items, 12 bytes each: depth, name_ptr, name_len
  ;;   8192..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  (global $heap (mut i32) (i32.const 1024))
  (global $fcount (mut i32) (i32.const 0))
  (global $fpos (mut i32) (i32.const 0))

  (data (i32.const 128) "RosettaCode")
  (data (i32.const 144) "rocks")
  (data (i32.const 152) "code")
  (data (i32.const 160) "comparison")
  (data (i32.const 176) "wiki")
  (data (i32.const 184) "mocks")
  (data (i32.const 192) "trolling")
  (data (i32.const 208) "('")
  (data (i32.const 212) "', ")
  (data (i32.const 216) "',\n")
  (data (i32.const 220) ", ")
  (data (i32.const 224) ",\n")
  (data (i32.const 228) "')")
  (data (i32.const 232) ", '")
  (data (i32.const 240) ",\n ")
  (data (i32.const 248) "Start Nest format:\n")
  (data (i32.const 272) "\n... To Indent format:\n")
  (data (i32.const 304) "\n... To Nest format:\n")
  (data (i32.const 328) "Whoops round-trip issues\n")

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

  (func $spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; ---- nest form: a name and a (possibly empty) list of child nodes ----
  (func $new_node (param $p i32) (param $n i32) (result i32) (local $a i32)
    (local.set $a (global.get $heap))
    (i32.store (local.get $a) (local.get $p))
    (i32.store offset=4 (local.get $a) (local.get $n))
    (i32.store offset=8 (local.get $a) (i32.const 0))
    (global.set $heap (i32.add (local.get $a) (i32.const 32)))
    (local.get $a))

  (func $add_kid (param $parent i32) (param $kid i32) (local $n i32)
    (local.set $n (i32.load offset=8 (local.get $parent)))
    (i32.store
      (i32.add (i32.add (local.get $parent) (i32.const 12)) (i32.shl (local.get $n) (i32.const 2)))
      (local.get $kid))
    (i32.store offset=8 (local.get $parent) (i32.add (local.get $n) (i32.const 1))))

  (func $kid (param $n i32) (param $i i32) (result i32)
    (i32.load (i32.add (i32.add (local.get $n) (i32.const 12)) (i32.shl (local.get $i) (i32.const 2)))))

  (func $put_name (param $n i32)
    (call $puts (i32.load (local.get $n)) (i32.load offset=4 (local.get $n))))

  ;; Python repr of a nest node: ('name', [child, ...])
  (func $repr_node (param $n i32)
    (call $puts (i32.const 208) (i32.const 2))
    (call $put_name (local.get $n))
    (call $puts (i32.const 212) (i32.const 3))
    (call $repr_list (local.get $n))
    (call $putc (i32.const 41)))

  (func $repr_list (param $n i32) (local $i i32)
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.load offset=8 (local.get $n))))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $puts (i32.const 220) (i32.const 2))))
        (call $repr_node (call $kid (local.get $n) (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)))

  ;; pprint with width 25: write the repr; when it does not fit, rewind and break it
  (func $pp_node (param $n i32) (param $indent i32) (param $allow i32) (local $saved i32)
    (local.set $saved (global.get $out))
    (call $repr_node (local.get $n))
    (if (i32.le_s (i32.sub (global.get $out) (local.get $saved))
                  (i32.sub (i32.sub (i32.const 25) (local.get $indent)) (local.get $allow)))
      (then (return)))
    (global.set $out (local.get $saved))
    (call $puts (i32.const 208) (i32.const 2))
    (call $put_name (local.get $n))
    (call $puts (i32.const 216) (i32.const 3))
    (call $spaces (i32.add (local.get $indent) (i32.const 1)))
    (call $pp_list (local.get $n) (i32.add (local.get $indent) (i32.const 1)) (i32.add (local.get $allow) (i32.const 1)))
    (call $putc (i32.const 41)))

  (func $pp_list (param $n i32) (param $indent i32) (param $allow i32) (local $saved i32) (local $i i32) (local $a i32)
    (local.set $saved (global.get $out))
    (call $repr_list (local.get $n))
    (if (i32.le_s (i32.sub (global.get $out) (local.get $saved))
                  (i32.sub (i32.sub (i32.const 25) (local.get $indent)) (local.get $allow)))
      (then (return)))
    (global.set $out (local.get $saved))
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.load offset=8 (local.get $n))))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then
            (call $puts (i32.const 224) (i32.const 2))
            (call $spaces (i32.add (local.get $indent) (i32.const 1)))))
        (local.set $a (i32.const 1))
        (if (i32.eq (local.get $i) (i32.sub (i32.load offset=8 (local.get $n)) (i32.const 1)))
          (then (local.set $a (i32.add (local.get $allow) (i32.const 1)))))
        (call $pp_node (call $kid (local.get $n) (local.get $i)) (i32.add (local.get $indent) (i32.const 1)) (local.get $a))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)))

  ;; ---- indent form: an ordered list of (depth, name) ----
  (func $item (param $i i32) (result i32)
    (i32.add (i32.const 3072) (i32.mul (local.get $i) (i32.const 12))))

  (func $to_indent (param $node i32) (param $depth i32) (local $a i32) (local $i i32)
    (local.set $a (call $item (global.get $fcount)))
    (i32.store (local.get $a) (local.get $depth))
    (i32.store offset=4 (local.get $a) (i32.load (local.get $node)))
    (i32.store offset=8 (local.get $a) (i32.load offset=4 (local.get $node)))
    (global.set $fcount (i32.add (global.get $fcount) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.load offset=8 (local.get $node))))
        (call $to_indent (call $kid (local.get $node) (local.get $i)) (i32.add (local.get $depth) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; Consumes the items at this depth from $fpos on, adding them (and their descendants) to parent.
  (func $to_nest (param $parent i32) (param $depth i32) (local $it i32) (local $child i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (global.get $fpos) (global.get $fcount)))
        (local.set $it (call $item (global.get $fpos)))
        (br_if $done (i32.ne (i32.load (local.get $it)) (local.get $depth)))
        (local.set $child (call $new_node (i32.load offset=4 (local.get $it)) (i32.load offset=8 (local.get $it))))
        (global.set $fpos (i32.add (global.get $fpos) (i32.const 1)))
        (call $add_kid (local.get $parent) (local.get $child))
        (call $to_nest (local.get $child) (i32.add (local.get $depth) (i32.const 1)))
        (br $next))))

  (func $put_item (param $i i32) (local $it i32)
    (local.set $it (call $item (local.get $i)))
    (call $putc (i32.const 40))
    (call $put_int (i32.load (local.get $it)))
    (call $puts (i32.const 232) (i32.const 3))
    (call $puts (i32.load offset=4 (local.get $it)) (i32.load offset=8 (local.get $it)))
    (call $puts (i32.const 228) (i32.const 2)))

  (func $pp_indent (local $saved i32) (local $i i32)
    (local.set $saved (global.get $out))
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $fcount)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $puts (i32.const 220) (i32.const 2))))
        (call $put_item (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))
    (if (i32.le_s (i32.sub (global.get $out) (local.get $saved)) (i32.const 25))
      (then (return)))
    (global.set $out (local.get $saved))
    (local.set $i (i32.const 0))
    (call $putc (i32.const 91))
    (block $done2
      (loop $next2
        (br_if $done2 (i32.ge_u (local.get $i) (global.get $fcount)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $puts (i32.const 240) (i32.const 3))))
        (call $put_item (local.get $i))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next2)))
    (call $putc (i32.const 93)))

  ;; ---- comparison of two nests ----
  (func $same (param $a i32) (param $b i32) (result i32) (local $i i32)
    (if (i32.ne (i32.load offset=4 (local.get $a)) (i32.load offset=4 (local.get $b)))
      (then (return (i32.const 0))))
    (if (i32.ne (i32.load offset=8 (local.get $a)) (i32.load offset=8 (local.get $b)))
      (then (return (i32.const 0))))
    (block $done
      (loop $bytes
        (br_if $done (i32.ge_u (local.get $i) (i32.load offset=4 (local.get $a))))
        (if (i32.ne (i32.load8_u (i32.add (i32.load (local.get $a)) (local.get $i)))
                    (i32.load8_u (i32.add (i32.load (local.get $b)) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $bytes)))
    (local.set $i (i32.const 0))
    (block $done2
      (loop $kids
        (br_if $done2 (i32.ge_u (local.get $i) (i32.load offset=8 (local.get $a))))
        (if (i32.eqz (call $same (call $kid (local.get $a) (local.get $i)) (call $kid (local.get $b) (local.get $i))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $kids)))
    (i32.const 1))

  (func (export "_start") (local $root i32) (local $rocks i32) (local $mocks i32) (local $back i32)
    ;; RosettaCode(rocks(code, comparison, wiki), mocks(trolling))
    (local.set $rocks (call $new_node (i32.const 144) (i32.const 5)))
    (call $add_kid (local.get $rocks) (call $new_node (i32.const 152) (i32.const 4)))
    (call $add_kid (local.get $rocks) (call $new_node (i32.const 160) (i32.const 10)))
    (call $add_kid (local.get $rocks) (call $new_node (i32.const 176) (i32.const 4)))
    (local.set $mocks (call $new_node (i32.const 184) (i32.const 5)))
    (call $add_kid (local.get $mocks) (call $new_node (i32.const 192) (i32.const 8)))
    (local.set $root (call $new_node (i32.const 128) (i32.const 11)))
    (call $add_kid (local.get $root) (local.get $rocks))
    (call $add_kid (local.get $root) (local.get $mocks))

    (call $puts (i32.const 248) (i32.const 19))
    (call $pp_node (local.get $root) (i32.const 0) (i32.const 0))
    (call $putc (i32.const 10))

    (call $puts (i32.const 272) (i32.const 23))
    (call $to_indent (local.get $root) (i32.const 0))
    (call $pp_indent)
    (call $putc (i32.const 10))

    (call $puts (i32.const 304) (i32.const 21))
    (local.set $back (call $new_node (i32.load offset=4 (call $item (i32.const 0))) (i32.load offset=8 (call $item (i32.const 0)))))
    (global.set $fpos (i32.const 1))
    (call $to_nest (local.get $back) (i32.const 1))
    (call $pp_node (local.get $back) (i32.const 0) (i32.const 0))
    (call $putc (i32.const 10))

    (if (i32.eqz (call $same (local.get $root) (local.get $back)))
      (then (call $puts (i32.const 328) (i32.const 25))))
    (call $flush)))
