;; Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WASI preview 1 has no console screen-buffer read, so this has only the D65 fallback: the character is read from the program's own copy of the grid in memory.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 0..31 four iovecs, 40..43 bytes written
  ;; 64..173 the grid, ten rows of 10 characters and a newline (11 bytes each)
  (data (i32.const 64) "T@4;4G,XIJ\0a>C+PE0)RM;\0aJEV6B/8E?H\0aFSC>41UIGR\0aV>41JMXMOW\0aIY0*KH6M;B\0a-6<UL*>DU7\0aMZ))<5D:B8\0a.@UB/P6UQ)\0a<9HYH)<ZJF\0a")
  ;; 174..204 the text before the character (31 bytes), 205 a newline
  (data (i32.const 174) "Character at column 3, row 6 = ")
  (data (i32.const 205) "\0a")
  (func (export "_start")
    ;; the grid
    (i32.store (i32.const 0) (i32.const 64))
    (i32.store (i32.const 4) (i32.const 110))
    ;; the text
    (i32.store (i32.const 8) (i32.const 174))
    (i32.store (i32.const 12) (i32.const 31))
    ;; the character at column 3 (index 2), row 6 (index 5): 64 + 5 * 11 + 2
    (i32.store (i32.const 16) (i32.const 121))
    (i32.store (i32.const 20) (i32.const 1))
    ;; the newline
    (i32.store (i32.const 24) (i32.const 205))
    (i32.store (i32.const 28) (i32.const 1))
    ;; one fd_write per iovec: WASI may write only the first buffer of a call
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 40)))
    (drop (call $fd_write (i32.const 1) (i32.const 8) (i32.const 1) (i32.const 40)))
    (drop (call $fd_write (i32.const 1) (i32.const 16) (i32.const 1) (i32.const 40)))
    (drop (call $fd_write (i32.const 1) (i32.const 24) (i32.const 1) (i32.const 40)))))
