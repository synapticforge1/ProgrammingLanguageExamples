;; Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Each machine is data: a table of state names (NUL-separated, so a state is its index) and rules of five bytes
;; (state, read symbol, write symbol, direction L/R/S, next state), searched in order like main_py.py does.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   128..    machine data and headings (below)
  ;;   2048..2559  the tape window, the head starts at 2304; lo..hi is the part visited so far
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; incrementer: states q0=0 qf=1; rules at 160 (2)
  (data (i32.const 128) "q0\00qf\00")
  (data (i32.const 160)
    "\00" "1" "1" "R" "\00"
    "\00" "B" "1" "S" "\01")
  ;; three-state busy beaver: states a=0 b=1 c=2 halt=3; rules at 224 (6)
  (data (i32.const 192) "a\00b\00c\00halt\00")
  (data (i32.const 224)
    "\00" "0" "1" "R" "\01"
    "\00" "1" "1" "L" "\02"
    "\01" "0" "1" "L" "\00"
    "\01" "1" "1" "R" "\01"
    "\02" "0" "1" "L" "\01"
    "\02" "1" "1" "S" "\03")
  ;; sorting: states A=0 B=1 C=2 D=3 E=4 STOP=5; rules at 320 (14)
  (data (i32.const 288) "A\00B\00C\00D\00E\00STOP\00")
  (data (i32.const 320)
    "\00" "1" "1" "R" "\00"
    "\00" "2" "3" "R" "\01"
    "\00" "0" "0" "L" "\04"
    "\01" "1" "1" "R" "\01"
    "\01" "2" "2" "R" "\01"
    "\01" "0" "0" "L" "\02"
    "\02" "1" "2" "L" "\03"
    "\02" "2" "2" "L" "\02"
    "\02" "3" "2" "L" "\04"
    "\03" "1" "1" "L" "\03"
    "\03" "2" "2" "L" "\03"
    "\03" "3" "1" "R" "\00"
    "\04" "1" "1" "L" "\04"
    "\04" "0" "0" "R" "\05")
  ;; tapes and headings
  (data (i32.const 400) "111")
  (data (i32.const 416) "22212212121212")  ;; 2 2 2 1 2 2 1 2 1 2 1 2 1 2
  (data (i32.const 448) "incr machine\0a\0a")           ;; 14 bytes
  (data (i32.const 464) "\0abusy beaver\0a\0a")           ;; 14 bytes
  (data (i32.const 480) "\0asorting test\0a\0a")          ;; 15 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (local $e i32)
    (local.set $e (i32.add (local.get $p) (local.get $n)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $p) (local.get $e)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  ;; prints the name of state $id from the NUL-separated table at $names
  (func $put_name (param $names i32) (param $id i32)
    (block $found
      (loop $skip
        (br_if $found (i32.eqz (local.get $id)))
        (loop $past
          (local.set $names (i32.add (local.get $names) (i32.const 1)))
          (br_if $past (i32.ne (i32.load8_u (i32.sub (local.get $names) (i32.const 1))) (i32.const 0))))
        (local.set $id (i32.sub (local.get $id) (i32.const 1)))
        (br $skip)))
    (block $end
      (loop $emit
        (br_if $end (i32.eqz (i32.load8_u (local.get $names))))
        (call $putc (i32.load8_u (local.get $names)))
        (local.set $names (i32.add (local.get $names) (i32.const 1)))
        (br $emit))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the universal machine ----
  (func $run_utm (param $names i32) (param $rules i32) (param $nrules i32) (param $halt i32)
                 (param $start i32) (param $blank i32) (param $inp i32) (param $inplen i32)
    (local $lo i32) (local $hi i32) (local $pos i32) (local $st i32) (local $i i32)
    (local $p i32) (local $rp i32) (local $found i32) (local $d i32)
    ;; blank tape
    (local.set $i (i32.const 0))
    (block $filled
      (loop $fill
        (br_if $filled (i32.ge_u (local.get $i) (i32.const 512)))
        (i32.store8 (i32.add (i32.const 2048) (local.get $i)) (local.get $blank))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $fill)))
    (local.set $lo (i32.const 2304))
    (local.set $hi (i32.const 2304))
    (local.set $pos (i32.const 2304))
    ;; input
    (local.set $i (i32.const 0))
    (block $copied
      (loop $copy
        (br_if $copied (i32.ge_u (local.get $i) (local.get $inplen)))
        (i32.store8 (i32.add (i32.const 2304) (local.get $i))
                    (i32.load8_u (i32.add (local.get $inp) (local.get $i))))
        (local.set $hi (i32.add (i32.const 2304) (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $copy)))
    (local.set $st (local.get $start))
    (block $stop
      (loop $step
        ;; state, " \t ", then the visited cells
        (call $put_name (local.get $names) (local.get $st))
        (call $putc (i32.const 32))
        (call $putc (i32.const 9))
        (call $putc (i32.const 32))
        (local.set $p (local.get $lo))
        (block $shown
          (loop $cells
            (br_if $shown (i32.gt_u (local.get $p) (local.get $hi)))
            (if (i32.eq (local.get $p) (local.get $pos))
              (then
                (call $putc (i32.const 91))
                (call $putc (i32.load8_u (local.get $p)))
                (call $putc (i32.const 93)))
              (else
                (call $putc (i32.load8_u (local.get $p)))))
            (call $putc (i32.const 32))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $cells)))
        (call $putc (i32.const 10))

        (br_if $stop (i32.eq (local.get $st) (local.get $halt)))
        ;; find the first rule for (state, symbol under the head)
        (local.set $found (i32.const 0))
        (local.set $i (i32.const 0))
        (block $searched
          (loop $search
            (br_if $searched (i32.ge_u (local.get $i) (local.get $nrules)))
            (local.set $rp (i32.add (local.get $rules) (i32.mul (local.get $i) (i32.const 5))))
            (if (i32.and
                  (i32.eq (i32.load8_u (local.get $rp)) (local.get $st))
                  (i32.eq (i32.load8_u (i32.add (local.get $rp) (i32.const 1)))
                          (i32.load8_u (local.get $pos))))
              (then
                (local.set $found (local.get $rp))
                (br $searched)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $search)))
        (br_if $stop (i32.eqz (local.get $found)))
        (i32.store8 (local.get $pos) (i32.load8_u (i32.add (local.get $found) (i32.const 2))))
        (local.set $d (i32.load8_u (i32.add (local.get $found) (i32.const 3))))
        (if (i32.eq (local.get $d) (i32.const 76)) ;; 'L'
          (then (local.set $pos (i32.sub (local.get $pos) (i32.const 1)))))
        (if (i32.eq (local.get $d) (i32.const 82)) ;; 'R'
          (then (local.set $pos (i32.add (local.get $pos) (i32.const 1)))))
        (if (i32.lt_u (local.get $pos) (local.get $lo)) (then (local.set $lo (local.get $pos))))
        (if (i32.gt_u (local.get $pos) (local.get $hi)) (then (local.set $hi (local.get $pos))))
        (local.set $st (i32.load8_u (i32.add (local.get $found) (i32.const 4))))
        (br $step))))

  (func (export "_start")
    (call $put_str (i32.const 448) (i32.const 14))
    (call $run_utm (i32.const 128) (i32.const 160) (i32.const 2) (i32.const 1) (i32.const 0)
                   (i32.const 66) (i32.const 400) (i32.const 3))       ;; blank 'B'
    (call $put_str (i32.const 464) (i32.const 14))
    (call $run_utm (i32.const 192) (i32.const 224) (i32.const 6) (i32.const 3) (i32.const 0)
                   (i32.const 48) (i32.const 0) (i32.const 0))         ;; blank '0', empty tape
    (call $put_str (i32.const 480) (i32.const 15))
    (call $run_utm (i32.const 288) (i32.const 320) (i32.const 14) (i32.const 5) (i32.const 0)
                   (i32.const 48) (i32.const 416) (i32.const 14))
    (call $flush)))
