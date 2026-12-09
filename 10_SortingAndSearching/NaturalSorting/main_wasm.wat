;; Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024..  data   2048.. string constants
  ;;   8192..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  ;; Strings are NUL-terminated UTF-8; selector keys are built at 16384 + 256*i; byte order of UTF-8 == code point order.
  (data (i32.const 1024) "\c3\80\00")
  (data (i32.const 1027) "\41\00")
  (data (i32.const 1029) "\c3\81\00")
  (data (i32.const 1032) "\41\00")
  (data (i32.const 1034) "\c3\82\00")
  (data (i32.const 1037) "\41\00")
  (data (i32.const 1039) "\c3\83\00")
  (data (i32.const 1042) "\41\00")
  (data (i32.const 1044) "\c3\84\00")
  (data (i32.const 1047) "\41\00")
  (data (i32.const 1049) "\c3\85\00")
  (data (i32.const 1052) "\41\00")
  (data (i32.const 1054) "\c3\87\00")
  (data (i32.const 1057) "\43\00")
  (data (i32.const 1059) "\c3\88\00")
  (data (i32.const 1062) "\45\00")
  (data (i32.const 1064) "\c3\89\00")
  (data (i32.const 1067) "\45\00")
  (data (i32.const 1069) "\c3\8a\00")
  (data (i32.const 1072) "\45\00")
  (data (i32.const 1074) "\c3\8b\00")
  (data (i32.const 1077) "\45\00")
  (data (i32.const 1079) "\c3\8c\00")
  (data (i32.const 1082) "\49\00")
  (data (i32.const 1084) "\c3\8d\00")
  (data (i32.const 1087) "\49\00")
  (data (i32.const 1089) "\c3\8e\00")
  (data (i32.const 1092) "\49\00")
  (data (i32.const 1094) "\c3\8f\00")
  (data (i32.const 1097) "\49\00")
  (data (i32.const 1099) "\c3\91\00")
  (data (i32.const 1102) "\4e\00")
  (data (i32.const 1104) "\c3\92\00")
  (data (i32.const 1107) "\4f\00")
  (data (i32.const 1109) "\c3\93\00")
  (data (i32.const 1112) "\4f\00")
  (data (i32.const 1114) "\c3\94\00")
  (data (i32.const 1117) "\4f\00")
  (data (i32.const 1119) "\c3\95\00")
  (data (i32.const 1122) "\4f\00")
  (data (i32.const 1124) "\c3\96\00")
  (data (i32.const 1127) "\4f\00")
  (data (i32.const 1129) "\c3\98\00")
  (data (i32.const 1132) "\4f\00")
  (data (i32.const 1134) "\c3\99\00")
  (data (i32.const 1137) "\55\00")
  (data (i32.const 1139) "\c3\9a\00")
  (data (i32.const 1142) "\55\00")
  (data (i32.const 1144) "\c3\9b\00")
  (data (i32.const 1147) "\55\00")
  (data (i32.const 1149) "\c3\9c\00")
  (data (i32.const 1152) "\55\00")
  (data (i32.const 1154) "\c3\9d\00")
  (data (i32.const 1157) "\59\00")
  (data (i32.const 1159) "\c5\b8\00")
  (data (i32.const 1162) "\59\00")
  (data (i32.const 1164) "\c3\a0\00")
  (data (i32.const 1167) "\61\00")
  (data (i32.const 1169) "\c3\a1\00")
  (data (i32.const 1172) "\61\00")
  (data (i32.const 1174) "\c3\a2\00")
  (data (i32.const 1177) "\61\00")
  (data (i32.const 1179) "\c3\a3\00")
  (data (i32.const 1182) "\61\00")
  (data (i32.const 1184) "\c3\a4\00")
  (data (i32.const 1187) "\61\00")
  (data (i32.const 1189) "\c3\a5\00")
  (data (i32.const 1192) "\61\00")
  (data (i32.const 1194) "\c3\a7\00")
  (data (i32.const 1197) "\63\00")
  (data (i32.const 1199) "\c3\a8\00")
  (data (i32.const 1202) "\65\00")
  (data (i32.const 1204) "\c3\a9\00")
  (data (i32.const 1207) "\65\00")
  (data (i32.const 1209) "\c3\aa\00")
  (data (i32.const 1212) "\65\00")
  (data (i32.const 1214) "\c3\ab\00")
  (data (i32.const 1217) "\65\00")
  (data (i32.const 1219) "\c3\ac\00")
  (data (i32.const 1222) "\69\00")
  (data (i32.const 1224) "\c3\ad\00")
  (data (i32.const 1227) "\69\00")
  (data (i32.const 1229) "\c3\ae\00")
  (data (i32.const 1232) "\69\00")
  (data (i32.const 1234) "\c3\af\00")
  (data (i32.const 1237) "\69\00")
  (data (i32.const 1239) "\c3\b1\00")
  (data (i32.const 1242) "\6e\00")
  (data (i32.const 1244) "\c3\b2\00")
  (data (i32.const 1247) "\6f\00")
  (data (i32.const 1249) "\c3\b3\00")
  (data (i32.const 1252) "\6f\00")
  (data (i32.const 1254) "\c3\b4\00")
  (data (i32.const 1257) "\6f\00")
  (data (i32.const 1259) "\c3\b5\00")
  (data (i32.const 1262) "\6f\00")
  (data (i32.const 1264) "\c3\b6\00")
  (data (i32.const 1267) "\6f\00")
  (data (i32.const 1269) "\c3\b8\00")
  (data (i32.const 1272) "\6f\00")
  (data (i32.const 1274) "\c3\b9\00")
  (data (i32.const 1277) "\75\00")
  (data (i32.const 1279) "\c3\ba\00")
  (data (i32.const 1282) "\75\00")
  (data (i32.const 1284) "\c3\bb\00")
  (data (i32.const 1287) "\75\00")
  (data (i32.const 1289) "\c3\bc\00")
  (data (i32.const 1292) "\75\00")
  (data (i32.const 1294) "\c3\bd\00")
  (data (i32.const 1297) "\79\00")
  (data (i32.const 1299) "\c3\bf\00")
  (data (i32.const 1302) "\79\00")
  (data (i32.const 1304) "\00\04\00\00\02\00\00\00\03\04\00\00\01\00\00\00\05\04\00\00\02\00\00\00\08\04\00\00\01\00\00\00\0a\04\00\00\02\00\00\00\0d\04\00\00\01\00\00\00\0f\04\00\00\02\00\00\00\12\04\00\00\01\00\00\00\14\04\00\00\02\00\00\00\17\04\00\00\01\00\00\00\19\04\00\00\02\00\00\00\1c\04\00\00\01\00\00\00\1e\04\00\00\02\00\00\00\21\04\00\00\01\00\00\00\23\04\00\00\02\00\00\00\26\04\00\00\01\00\00\00\28\04\00\00\02\00\00\00\2b\04\00\00\01\00\00\00\2d\04\00\00\02\00\00\00\30\04\00\00\01\00\00\00\32\04\00\00\02\00\00\00\35\04\00\00\01\00\00\00\37\04\00\00\02\00\00\00\3a\04\00\00\01\00\00\00\3c\04\00\00\02\00\00\00\3f\04\00\00\01\00\00\00\41\04\00\00\02\00\00\00\44\04\00\00\01\00\00\00\46\04\00\00\02\00\00\00\49\04\00\00\01\00\00\00\4b\04\00\00\02\00\00\00\4e\04\00\00\01\00\00\00\50\04\00\00\02\00\00\00\53\04\00\00\01\00\00\00\55\04\00\00\02\00\00\00\58\04\00\00\01\00\00\00\5a\04\00\00\02\00\00\00\5d\04\00\00\01\00\00\00\5f\04\00\00\02\00\00\00\62\04\00\00\01\00\00\00\64\04\00\00\02\00\00\00\67\04\00\00\01\00\00\00\69\04\00\00\02\00\00\00\6c\04\00\00\01\00\00\00\6e\04\00\00\02\00\00\00\71\04\00\00\01\00\00\00\73\04\00\00\02\00\00\00\76\04\00\00\01\00\00\00\78\04\00\00\02\00\00\00\7b\04\00\00\01\00\00\00\7d\04\00\00\02\00\00\00\80\04\00\00\01\00\00\00\82\04\00\00\02\00\00\00\85\04\00\00\01\00\00\00\87\04\00\00\02\00\00\00\8a\04\00\00\01\00\00\00\8c\04\00\00\02\00\00\00\8f\04\00\00\01\00\00\00\91\04\00\00\02\00\00\00\94\04\00\00\01\00\00\00\96\04\00\00\02\00\00\00\99\04\00\00\01\00\00\00\9b\04\00\00\02\00\00\00\9e\04\00\00\01\00\00\00\a0\04\00\00\02\00\00\00\a3\04\00\00\01\00\00\00\a5\04\00\00\02\00\00\00\a8\04\00\00\01\00\00\00\aa\04\00\00\02\00\00\00\ad\04\00\00\01\00\00\00\af\04\00\00\02\00\00\00\b2\04\00\00\01\00\00\00\b4\04\00\00\02\00\00\00\b7\04\00\00\01\00\00\00\b9\04\00\00\02\00\00\00\bc\04\00\00\01\00\00\00\be\04\00\00\02\00\00\00\c1\04\00\00\01\00\00\00\c3\04\00\00\02\00\00\00\c6\04\00\00\01\00\00\00\c8\04\00\00\02\00\00\00\cb\04\00\00\01\00\00\00\cd\04\00\00\02\00\00\00\d0\04\00\00\01\00\00\00\d2\04\00\00\02\00\00\00\d5\04\00\00\01\00\00\00\d7\04\00\00\02\00\00\00\da\04\00\00\01\00\00\00\dc\04\00\00\02\00\00\00\df\04\00\00\01\00\00\00\e1\04\00\00\02\00\00\00\e4\04\00\00\01\00\00\00\e6\04\00\00\02\00\00\00\e9\04\00\00\01\00\00\00\eb\04\00\00\02\00\00\00\ee\04\00\00\01\00\00\00\f0\04\00\00\02\00\00\00\f3\04\00\00\01\00\00\00\f5\04\00\00\02\00\00\00\f8\04\00\00\01\00\00\00\fa\04\00\00\02\00\00\00\fd\04\00\00\01\00\00\00\ff\04\00\00\02\00\00\00\02\05\00\00\01\00\00\00\04\05\00\00\02\00\00\00\07\05\00\00\01\00\00\00\09\05\00\00\02\00\00\00\0c\05\00\00\01\00\00\00\0e\05\00\00\02\00\00\00\11\05\00\00\01\00\00\00\13\05\00\00\02\00\00\00\16\05\00\00\01\00\00\00") ;; accent table: 56 (from_ptr, from_len, to_ptr, to_len) records
  (data (i32.const 2200) "\c3\86\00")
  (data (i32.const 2203) "\41\45\00")
  (data (i32.const 2206) "\c4\b2\00")
  (data (i32.const 2209) "\49\4a\00")
  (data (i32.const 2212) "\c5\92\00")
  (data (i32.const 2215) "\4f\45\00")
  (data (i32.const 2218) "\c3\a6\00")
  (data (i32.const 2221) "\61\65\00")
  (data (i32.const 2224) "\c4\b3\00")
  (data (i32.const 2227) "\69\6a\00")
  (data (i32.const 2230) "\c5\93\00")
  (data (i32.const 2233) "\6f\65\00")
  (data (i32.const 2236) "\98\08\00\00\02\00\00\00\9b\08\00\00\02\00\00\00\9e\08\00\00\02\00\00\00\a1\08\00\00\02\00\00\00\a4\08\00\00\02\00\00\00\a7\08\00\00\02\00\00\00\aa\08\00\00\02\00\00\00\ad\08\00\00\02\00\00\00\b0\08\00\00\02\00\00\00\b3\08\00\00\02\00\00\00\b6\08\00\00\02\00\00\00\b9\08\00\00\02\00\00\00") ;; ligature table: 6 (from_ptr, from_len, to_ptr, to_len) records
  (data (i32.const 2332) "\c3\9f\00")
  (data (i32.const 2335) "\73\73\00")
  (data (i32.const 2338) "\c5\bf\00")
  (data (i32.const 2341) "\73\00")
  (data (i32.const 2343) "\ca\92\00")
  (data (i32.const 2346) "\73\00")
  (data (i32.const 2348) "\1c\09\00\00\02\00\00\00\1f\09\00\00\02\00\00\00\22\09\00\00\02\00\00\00\25\09\00\00\01\00\00\00\27\09\00\00\02\00\00\00\2a\09\00\00\01\00\00\00") ;; misc replacement table: 3 (from_ptr, from_len, to_ptr, to_len) records
  (data (i32.const 2396) "\69\67\6e\6f\72\65\20\6c\65\61\64\69\6e\67\20\73\70\61\63\65\73\3a\20\32\2d\32\00") ;; "ignore leading spaces: 2-2"
  (data (i32.const 2423) "\20\69\67\6e\6f\72\65\20\6c\65\61\64\69\6e\67\20\73\70\61\63\65\73\3a\20\32\2d\31\00") ;; " ignore leading spaces: 2-1"
  (data (i32.const 2451) "\20\20\69\67\6e\6f\72\65\20\6c\65\61\64\69\6e\67\20\73\70\61\63\65\73\3a\20\32\2b\30\00") ;; "  ignore leading spaces: 2+0"
  (data (i32.const 2480) "\20\20\20\69\67\6e\6f\72\65\20\6c\65\61\64\69\6e\67\20\73\70\61\63\65\73\3a\20\32\2b\31\00") ;; "   ignore leading spaces: 2+1"
  (data (i32.const 2510) "\69\67\6e\6f\72\65\20\6d\2e\61\2e\73\20\73\70\61\63\65\73\3a\20\32\2d\32\00") ;; "ignore m.a.s spaces: 2-2"
  (data (i32.const 2535) "\69\67\6e\6f\72\65\20\6d\2e\61\2e\73\20\20\73\70\61\63\65\73\3a\20\32\2d\31\00") ;; "ignore m.a.s  spaces: 2-1"
  (data (i32.const 2561) "\69\67\6e\6f\72\65\20\6d\2e\61\2e\73\20\20\20\73\70\61\63\65\73\3a\20\32\2b\30\00") ;; "ignore m.a.s   spaces: 2+0"
  (data (i32.const 2588) "\69\67\6e\6f\72\65\20\6d\2e\61\2e\73\20\20\20\20\73\70\61\63\65\73\3a\20\32\2b\31\00") ;; "ignore m.a.s    spaces: 2+1"
  (data (i32.const 2616) "\45\71\75\69\76\2e\20\73\70\61\63\65\73\3a\20\33\2d\33\00") ;; "Equiv. spaces: 3-3"
  (data (i32.const 2635) "\45\71\75\69\76\2e\0d\73\70\61\63\65\73\3a\20\33\2d\32\00") ;; "Equiv.\rspaces: 3-2"
  (data (i32.const 2654) "\45\71\75\69\76\2e\0c\73\70\61\63\65\73\3a\20\33\2d\31\00") ;; "Equiv.\fspaces: 3-1"
  (data (i32.const 2673) "\45\71\75\69\76\2e\0b\73\70\61\63\65\73\3a\20\33\2b\30\00") ;; "Equiv.\u000bspaces: 3+0"
  (data (i32.const 2692) "\45\71\75\69\76\2e\0a\73\70\61\63\65\73\3a\20\33\2b\31\00") ;; "Equiv.\nspaces: 3+1"
  (data (i32.const 2711) "\45\71\75\69\76\2e\09\73\70\61\63\65\73\3a\20\33\2b\32\00") ;; "Equiv.\tspaces: 3+2"
  (data (i32.const 2730) "\63\41\53\45\20\49\4e\44\45\50\45\4e\45\4e\54\3a\20\33\2d\32\00") ;; "cASE INDEPENENT: 3-2"
  (data (i32.const 2751) "\63\61\53\45\20\49\4e\44\45\50\45\4e\45\4e\54\3a\20\33\2d\31\00") ;; "caSE INDEPENENT: 3-1"
  (data (i32.const 2772) "\63\61\73\45\20\49\4e\44\45\50\45\4e\45\4e\54\3a\20\33\2b\30\00") ;; "casE INDEPENENT: 3+0"
  (data (i32.const 2793) "\63\61\73\65\20\49\4e\44\45\50\45\4e\45\4e\54\3a\20\33\2b\31\00") ;; "case INDEPENENT: 3+1"
  (data (i32.const 2814) "\66\6f\6f\31\30\30\62\61\72\39\39\62\61\7a\30\2e\74\78\74\00") ;; "foo100bar99baz0.txt"
  (data (i32.const 2834) "\66\6f\6f\31\30\30\62\61\72\31\30\62\61\7a\30\2e\74\78\74\00") ;; "foo100bar10baz0.txt"
  (data (i32.const 2854) "\66\6f\6f\31\30\30\30\62\61\72\39\39\62\61\7a\31\30\2e\74\78\74\00") ;; "foo1000bar99baz10.txt"
  (data (i32.const 2876) "\66\6f\6f\31\30\30\30\62\61\72\39\39\62\61\7a\39\2e\74\78\74\00") ;; "foo1000bar99baz9.txt"
  (data (i32.const 2897) "\54\68\65\20\57\69\6e\64\20\69\6e\20\74\68\65\20\57\69\6c\6c\6f\77\73\00") ;; "The Wind in the Willows"
  (data (i32.const 2921) "\54\68\65\20\34\30\74\68\20\73\74\65\70\20\6d\6f\72\65\00") ;; "The 40th step more"
  (data (i32.const 2940) "\54\68\65\20\33\39\20\73\74\65\70\73\00") ;; "The 39 steps"
  (data (i32.const 2953) "\57\61\6e\64\61\00") ;; "Wanda"
  (data (i32.const 2959) "\45\71\75\69\76\2e\20\c3\bd\20\61\63\63\65\6e\74\73\3a\20\32\2d\32\00") ;; "Equiv. ý accents: 2-2"
  (data (i32.const 2982) "\45\71\75\69\76\2e\20\c3\9d\20\61\63\63\65\6e\74\73\3a\20\32\2d\31\00") ;; "Equiv. Ý accents: 2-1"
  (data (i32.const 3005) "\45\71\75\69\76\2e\20\79\20\61\63\63\65\6e\74\73\3a\20\32\2b\30\00") ;; "Equiv. y accents: 2+0"
  (data (i32.const 3027) "\45\71\75\69\76\2e\20\59\20\61\63\63\65\6e\74\73\3a\20\32\2b\31\00") ;; "Equiv. Y accents: 2+1"
  (data (i32.const 3049) "\c4\b2\20\6c\69\67\61\74\75\72\65\64\20\69\6a\00") ;; "Ĳ ligatured ij"
  (data (i32.const 3065) "\6e\6f\20\6c\69\67\61\74\75\72\65\00") ;; "no ligature"
  (data (i32.const 3077) "\53\74\61\72\74\20\77\69\74\68\20\61\6e\20\ca\92\3a\20\32\2d\32\00") ;; "Start with an ʒ: 2-2"
  (data (i32.const 3099) "\53\74\61\72\74\20\77\69\74\68\20\61\6e\20\c5\bf\3a\20\32\2d\31\00") ;; "Start with an ſ: 2-1"
  (data (i32.const 3121) "\53\74\61\72\74\20\77\69\74\68\20\61\6e\20\c3\9f\3a\20\32\2b\30\00") ;; "Start with an ß: 2+0"
  (data (i32.const 3143) "\53\74\61\72\74\20\77\69\74\68\20\61\6e\20\73\3a\20\32\2b\31\00") ;; "Start with an s: 2+1"
  (data (i32.const 3164) "\04\00\00\00\5c\09\00\00\77\09\00\00\93\09\00\00\b0\09\00\00\00\00\00\00\00\00\00\00\00\00\00\00\04\00\00\00\ce\09\00\00\e7\09\00\00\01\0a\00\00\1c\0a\00\00\00\00\00\00\00\00\00\00\00\00\00\00\06\00\00\00\38\0a\00\00\4b\0a\00\00\5e\0a\00\00\71\0a\00\00\84\0a\00\00\97\0a\00\00\00\00\00\00\04\00\00\00\aa\0a\00\00\bf\0a\00\00\d4\0a\00\00\e9\0a\00\00\00\00\00\00\00\00\00\00\00\00\00\00\04\00\00\00\fe\0a\00\00\12\0b\00\00\26\0b\00\00\3c\0b\00\00\00\00\00\00\00\00\00\00\00\00\00\00\04\00\00\00\51\0b\00\00\69\0b\00\00\7c\0b\00\00\89\0b\00\00\00\00\00\00\00\00\00\00\00\00\00\00\04\00\00\00\8f\0b\00\00\a6\0b\00\00\bd\0b\00\00\d3\0b\00\00\00\00\00\00\00\00\00\00\00\00\00\00\02\00\00\00\e9\0b\00\00\f9\0b\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\04\00\00\00\05\0c\00\00\1b\0c\00\00\31\0c\00\00\47\0c\00\00\00\00\00\00\00\00\00\00\00\00\00\00") ;; 9 list records of 32 bytes: count, string ptrs
  (data (i32.const 3452) "\54\68\65\20\39\20\73\74\72\69\6e\67\20\6c\69\73\74\73\2c\20\73\6f\72\74\65\64\20\27\6e\61\74\75\72\61\6c\6c\79\27\3a\0a\0a") ;; "The 9 string lists, sorted 'naturally':\n\n"
  (data (i32.const 3493) "\27") ;; "'"
  (data (i32.const 3494) "\27\0a") ;; "'\n"
  (data (i32.const 3496) "\0a") ;; "\n"
  (data (i32.const 3501) "\74\68\65\20\00") ;; "the \u0000"
  (data (i32.const 3506) "\61\6e\20\00") ;; "an \u0000"
  (data (i32.const 3510) "\61\20\00") ;; "a \u0000"
  (data (i32.const 3513) "\5c\74\5c\6e\5c\75\30\30\30\62\5c\75\30\30\30\63\5c\72") ;; escape texts: backslash-t, -n, -u000b, -u000c, -r

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  (func $put_str (param $ptr i32) (param $len i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (call $putc (i32.load8_u (local.get $ptr)))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  (func $strlen (param $p i32) (result i32) (local $n i32)
    (loop $l
      (if (i32.load8_u (i32.add (local.get $p) (local.get $n)))
        (then (local.set $n (i32.add (local.get $n) (i32.const 1))) (br $l))))
    (local.get $n))

  ;; copy NUL-terminated src to dst (including the NUL)
  (func $copy (param $d i32) (param $s i32) (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $s)))
      (i32.store8 (local.get $d) (local.get $c))
      (local.set $d (i32.add (local.get $d) (i32.const 1)))
      (local.set $s (i32.add (local.get $s) (i32.const 1)))
      (br_if $l (local.get $c))))

  (func $lower (param $p i32) (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $p)))
      (if (local.get $c)
        (then
          (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
            (then (i32.store8 (local.get $p) (i32.add (local.get $c) (i32.const 32)))))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $l)))))

  (func $is_digit (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57))))

  ;; does the text at $a start with the NUL-terminated prefix $p?
  (func $starts (param $a i32) (param $p i32) (result i32) (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $p)))
      (if (i32.eqz (local.get $c)) (then (return (i32.const 1))))
      (if (i32.ne (local.get $c) (i32.load8_u (local.get $a))) (then (return (i32.const 0))))
      (local.set $a (i32.add (local.get $a) (i32.const 1)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br $l))
    (i32.const 0))

  (func $cmp (param $a i32) (param $b i32) (result i32) (local $x i32) (local $y i32)
    (loop $l
      (local.set $x (i32.load8_u (local.get $a)))
      (local.set $y (i32.load8_u (local.get $b)))
      (if (i32.ne (local.get $x) (local.get $y))
        (then (return (select (i32.const -1) (i32.const 1) (i32.lt_u (local.get $x) (local.get $y))))))
      (if (i32.eqz (local.get $x)) (then (return (i32.const 0))))
      (local.set $a (i32.add (local.get $a) (i32.const 1)))
      (local.set $b (i32.add (local.get $b) (i32.const 1)))
      (br $l))
    (i32.const 0))

  ;; selector 1: drop leading spaces
  (func $sel1 (param $s i32) (param $d i32)
    (block $done
      (loop $l
        (br_if $done (i32.ne (i32.load8_u (local.get $s)) (i32.const 32)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $l)))
    (call $copy (local.get $d) (local.get $s)))

  ;; selector 2: collapse runs of spaces
  (func $sel2 (param $s i32) (param $d i32) (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $s)))
      (if (i32.eqz (i32.and (i32.eq (local.get $c) (i32.const 32))
                            (i32.eq (i32.load8_u (i32.add (local.get $s) (i32.const 1))) (i32.const 32))))
        (then (i32.store8 (local.get $d) (local.get $c))
              (local.set $d (i32.add (local.get $d) (i32.const 1)))))
      (local.set $s (i32.add (local.get $s) (i32.const 1)))
      (br_if $l (local.get $c))))

  ;; selector 3: whitespace (9..13) -> space
  (func $sel3 (param $s i32) (param $d i32) (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $s)))
      (if (i32.and (i32.ge_u (local.get $c) (i32.const 9)) (i32.le_u (local.get $c) (i32.const 13)))
        (then (local.set $c (i32.const 32))))
      (i32.store8 (local.get $d) (local.get $c))
      (local.set $s (i32.add (local.get $s) (i32.const 1)))
      (local.set $d (i32.add (local.get $d) (i32.const 1)))
      (br_if $l (i32.load8_u (i32.sub (local.get $s) (i32.const 1))))))

  ;; selector 5: zero-pad digit runs to 20 digits
  (func $sel5 (param $s i32) (param $d i32) (local $c i32) (local $n i32) (local $k i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $s)))
      (if (call $is_digit (local.get $c))
        (then
          (local.set $n (i32.const 0))
          (loop $count
            (if (call $is_digit (i32.load8_u (i32.add (local.get $s) (local.get $n))))
              (then (local.set $n (i32.add (local.get $n) (i32.const 1))) (br $count))))
          (local.set $k (local.get $n))
          (loop $zeros
            (if (i32.lt_u (local.get $k) (i32.const 20))
              (then
                (i32.store8 (local.get $d) (i32.const 48))
                (local.set $d (i32.add (local.get $d) (i32.const 1)))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $zeros))))
          (memory.copy (local.get $d) (local.get $s) (local.get $n))
          (local.set $d (i32.add (local.get $d) (local.get $n)))
          (local.set $s (i32.add (local.get $s) (local.get $n)))
          (br $l))
        (else
          (i32.store8 (local.get $d) (local.get $c))
          (local.set $d (i32.add (local.get $d) (i32.const 1)))
          (local.set $s (i32.add (local.get $s) (i32.const 1)))
          (br_if $l (local.get $c))))))

  ;; selector 6: drop a leading "the ", "an " or "a " (case-insensitive); lower-cased copy lives at 20000
  (func $sel6 (param $s i32) (param $d i32) (local $skip i32)
    (call $copy (i32.const 20000) (local.get $s))
    (call $lower (i32.const 20000))
    (if (call $starts (i32.const 20000) (i32.const 3501)) (then (local.set $skip (i32.const 4)))
      (else (if (call $starts (i32.const 20000) (i32.const 3506)) (then (local.set $skip (i32.const 3)))
        (else (if (call $starts (i32.const 20000) (i32.const 3510)) (then (local.set $skip (i32.const 2))))))))
    (call $copy (local.get $d) (i32.add (local.get $s) (local.get $skip))))

  ;; selectors 7-9: replace every occurrence of each table entry
  (func $replace_table (param $s i32) (param $d i32) (param $tbl i32) (param $cnt i32)
    (local $k i32) (local $r i32) (local $matched i32) (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $s)))
      (if (i32.eqz (local.get $c)) (then (i32.store8 (local.get $d) (i32.const 0)) (return)))
      (local.set $matched (i32.const 0))
      (local.set $k (i32.const 0))
      (block $found
        (loop $try
          (br_if $found (i32.ge_u (local.get $k) (local.get $cnt)))
          (local.set $r (i32.add (local.get $tbl) (i32.shl (local.get $k) (i32.const 4))))
          (if (call $starts (local.get $s) (i32.load (local.get $r)))
            (then
              (memory.copy (local.get $d) (i32.load (i32.add (local.get $r) (i32.const 8))) (i32.load (i32.add (local.get $r) (i32.const 12))))
              (local.set $d (i32.add (local.get $d) (i32.load (i32.add (local.get $r) (i32.const 12)))))
              (local.set $s (i32.add (local.get $s) (i32.load (i32.add (local.get $r) (i32.const 4)))))
              (local.set $matched (i32.const 1))
              (br $found)))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $try)))
      (if (i32.eqz (local.get $matched))
        (then
          (i32.store8 (local.get $d) (local.get $c))
          (local.set $d (i32.add (local.get $d) (i32.const 1)))
          (local.set $s (i32.add (local.get $s) (i32.const 1)))))
      (br $l)))

  (func $key (param $n i32) (param $s i32) (param $d i32)
    (if (i32.eq (local.get $n) (i32.const 1)) (then (call $sel1 (local.get $s) (local.get $d)) (return)))
    (if (i32.eq (local.get $n) (i32.const 2)) (then (call $sel2 (local.get $s) (local.get $d)) (return)))
    (if (i32.eq (local.get $n) (i32.const 3)) (then (call $sel3 (local.get $s) (local.get $d)) (return)))
    (if (i32.eq (local.get $n) (i32.const 4)) (then (call $copy (local.get $d) (local.get $s)) (call $lower (local.get $d)) (return)))
    (if (i32.eq (local.get $n) (i32.const 5)) (then (call $sel5 (local.get $s) (local.get $d)) (return)))
    (if (i32.eq (local.get $n) (i32.const 6)) (then (call $sel6 (local.get $s) (local.get $d)) (return)))
    (if (i32.eq (local.get $n) (i32.const 7))
      (then (call $replace_table (local.get $s) (local.get $d) (i32.const 1304) (i32.const 56))
            (call $lower (local.get $d)) (return)))
    (if (i32.eq (local.get $n) (i32.const 8))
      (then (call $replace_table (local.get $s) (local.get $d) (i32.const 2236) (i32.const 6)) (return)))
    (call $replace_table (local.get $s) (local.get $d) (i32.const 2348) (i32.const 3)))

  ;; print a string, showing whitespace controls as escapes when $esc is set
  (func $put_item (param $p i32) (param $esc i32) (local $c i32)
    (loop $l
      (local.set $c (i32.load8_u (local.get $p)))
      (if (local.get $c)
        (then
          (if (i32.and (local.get $esc) (i32.and (i32.ge_u (local.get $c) (i32.const 9)) (i32.le_u (local.get $c) (i32.const 13))))
            (then
              (if (i32.eq (local.get $c) (i32.const 9))  (then (call $put_str (i32.const 3513) (i32.const 2))))
              (if (i32.eq (local.get $c) (i32.const 10)) (then (call $put_str (i32.const 3515) (i32.const 2))))
              (if (i32.eq (local.get $c) (i32.const 11)) (then (call $put_str (i32.const 3517) (i32.const 6))))
              (if (i32.eq (local.get $c) (i32.const 12)) (then (call $put_str (i32.const 3523) (i32.const 6))))
              (if (i32.eq (local.get $c) (i32.const 13)) (then (call $put_str (i32.const 3529) (i32.const 2)))))
            (else (call $putc (local.get $c))))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br $l)))))

  (func (export "_start")
    (local $li i32) (local $rec i32) (local $n i32) (local $i i32) (local $j i32) (local $cur i32)
    (call $put_str (i32.const 3452) (i32.const 41))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $li) (i32.const 9)))
        (if (i32.gt_u (local.get $li) (i32.const 0)) (then (call $put_str (i32.const 3496) (i32.const 1))))
        (local.set $rec (i32.add (i32.const 3164) (i32.shl (local.get $li) (i32.const 5))))
        (local.set $n (i32.load (local.get $rec)))
        ;; keys for every item, identity index order
        (local.set $i (i32.const 0))
        (loop $mk
          (call $key (i32.add (local.get $li) (i32.const 1))
                     (i32.load (i32.add (local.get $rec) (i32.shl (i32.add (local.get $i) (i32.const 1)) (i32.const 2))))
                     (i32.add (i32.const 16384) (i32.shl (local.get $i) (i32.const 8))))
          (i32.store (i32.add (i32.const 21000) (i32.shl (local.get $i) (i32.const 2))) (local.get $i))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $mk (i32.lt_u (local.get $i) (local.get $n))))
        ;; stable insertion sort of the index array by key
        (local.set $i (i32.const 1))
        (block $sdone
          (loop $sl
            (br_if $sdone (i32.ge_u (local.get $i) (local.get $n)))
            (local.set $cur (i32.load (i32.add (i32.const 21000) (i32.shl (local.get $i) (i32.const 2)))))
            (local.set $j (local.get $i))
            (block $wdone
              (loop $wl
                (br_if $wdone (i32.eqz (local.get $j)))
                (br_if $wdone (i32.le_s
                  (call $cmp
                    (i32.add (i32.const 16384) (i32.shl (i32.load (i32.add (i32.const 21000) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))) (i32.const 8)))
                    (i32.add (i32.const 16384) (i32.shl (local.get $cur) (i32.const 8))))
                  (i32.const 0)))
                (i32.store (i32.add (i32.const 21000) (i32.shl (local.get $j) (i32.const 2)))
                           (i32.load (i32.add (i32.const 21000) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))))
                (local.set $j (i32.sub (local.get $j) (i32.const 1)))
                (br $wl)))
            (i32.store (i32.add (i32.const 21000) (i32.shl (local.get $j) (i32.const 2))) (local.get $cur))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $sl)))
        ;; print
        (local.set $i (i32.const 0))
        (loop $pl
          (call $put_str (i32.const 3493) (i32.const 1))
          (call $put_item
            (i32.load (i32.add (local.get $rec) (i32.shl (i32.add (i32.load (i32.add (i32.const 21000) (i32.shl (local.get $i) (i32.const 2)))) (i32.const 1)) (i32.const 2))))
            (i32.eq (local.get $li) (i32.const 2)))
          (call $put_str (i32.const 3494) (i32.const 2))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $pl (i32.lt_u (local.get $i) (local.get $n))))
        (local.set $li (i32.add (local.get $li) (i32.const 1)))
        (br $next)))
    (call $flush)))
