;; Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
;; Transliterated from main_rs.rs (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 16..63 scratch for int->text,
  ;; 1024.. the 5x5 matrix of i32 (row-major), 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))
  (global $m i32 (i32.const 1024))
  (global $n i32 (i32.const 5))

  ;; 1 3 7 8 10 / 2 4 16 14 4 / 3 1 9 18 11 / 12 14 17 18 20 / 7 1 3 9 5 as little-endian i32
  (data (i32.const 1024)
    "\01\00\00\00" "\03\00\00\00" "\07\00\00\00" "\08\00\00\00" "\0a\00\00\00"
    "\02\00\00\00" "\04\00\00\00" "\10\00\00\00" "\0e\00\00\00" "\04\00\00\00"
    "\03\00\00\00" "\01\00\00\00" "\09\00\00\00" "\12\00\00\00" "\0b\00\00\00"
    "\0c\00\00\00" "\0e\00\00\00" "\11\00\00\00" "\12\00\00\00" "\14\00\00\00"
    "\07\00\00\00" "\01\00\00\00" "\03\00\00\00" "\09\00\00\00" "\05\00\00\00")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; sum of m[row][col] for col < row
  (func $sum_below (result i32)
    (local $row i32) (local $col i32) (local $sum i32)
    (local.set $row (i32.const 1))
    (block $done
      (loop $rows
        (br_if $done (i32.ge_u (local.get $row) (global.get $n)))
        (local.set $col (i32.const 0))
        (block $rowdone
          (loop $cols
            (br_if $rowdone (i32.ge_u (local.get $col) (local.get $row)))
            (local.set $sum
              (i32.add (local.get $sum)
                (i32.load
                  (i32.add (global.get $m)
                    (i32.shl
                      (i32.add (i32.mul (local.get $row) (global.get $n)) (local.get $col))
                      (i32.const 2))))))
            (local.set $col (i32.add (local.get $col) (i32.const 1)))
            (br $cols)))
        (local.set $row (i32.add (local.get $row) (i32.const 1)))
        (br $rows)))
    (local.get $sum))

  (func (export "_start")
    (call $put_int (call $sum_below))
    (call $putc (i32.const 10))
    (call $flush))
)
