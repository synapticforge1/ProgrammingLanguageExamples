;; Rosetta Code: Write language name in 3D ASCII - https://rosettacode.org/wiki/Write_language_name_in_3D_ASCII
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI: the shared art sits in a data segment and one fd_write prints it.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; iovec at 0 (pointer, length), bytes-written at 8, art at 16
  (data (i32.const 16) " ____                                      __         __\0a/\5c  _`\5c                                   /\5c \5c__     /\5c \5c__\0a\5c \5c \5cL\5c \5c      ___      ____     __       \5c \5c ,_\5c    \5c \5c ,_\5c      __\0a \5c \5c ,  /     / __`\5c   /',__\5c   /'__`\5c     \5c \5c \5c/     \5c \5c \5c/    /'__`\5c\0a  \5c \5c \5c\5c \5c   /\5c \5cL\5c \5c /\5c__, `\5c /\5c  __/      \5c \5c \5c_     \5c \5c \5c_  /\5c \5cL\5c.\5c_\0a   \5c \5c_\5c \5c_\5c \5c \5c____/ \5c/\5c____/ \5c \5c____\5c      \5c \5c__\5c     \5c \5c__\5c \5c \5c__/.\5c_\5c\0a    \5c/_/\5c/ /  \5c/___/   \5c/___/   \5c/____/       \5c/__/      \5c/__/  \5c/__/\5c/_/\0a")
  (func $main (export "_start")
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 478))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
