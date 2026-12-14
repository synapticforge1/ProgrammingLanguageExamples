// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

ENCODED :: 
	"MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH" +
	"VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD" +
	"ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS" +
	"FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG" +
	"ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ" +
	"ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS" +
	"JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT" +
	"LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST" +
	"MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH" +
	"QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV" +
	"RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW" +
	"TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO" +
	"SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR" +
	"ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX" +
	"BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB" +
	"BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA" +
	"FWAML ZZRXJ EKAHV FASMU LVVUT TGK"

FREQ := [26]f64{
	0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
	0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
	0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
	0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
}

best_match :: proc(a: []f64) -> int {
	s: f64 = 0.0
	for f in a {
		s += f
	}
	best_fit: f64 = 1e100
	best_rotate := 0
	for rotate in 0 ..< 26 {
		fit: f64 = 0.0
		for i in 0 ..< 26 {
			d := a[(i + rotate) % 26] / s - FREQ[i]
			fit += d * d / FREQ[i]
		}
		if fit < best_fit {
			best_fit = fit
			best_rotate = rotate
		}
	}
	return best_rotate
}

freq_every_nth :: proc(msg: []int, key: []u8) -> f64 {
	l := len(msg)
	interval := len(key)
	out: [26]f64
	accu: [26]f64
	for j in 0 ..< interval {
		for k in 0 ..< 26 {
			out[k] = 0.0
		}
		for i := j; i < l; i += interval {
			out[msg[i]] += 1
		}
		rot := best_match(out[:])
		key[j] = u8(rot + 65)
		for i in 0 ..< 26 {
			accu[i] += out[(i + rot) % 26]
		}
	}
	s: f64 = 0.0
	for f in accu {
		s += f
	}
	ret: f64 = 0.0
	for i in 0 ..< 26 {
		d := accu[i] / s - FREQ[i]
		ret += d * d / FREQ[i]
	}
	return ret
}

decrypt :: proc(text: []int, key: []u8) -> string {
	sb: strings.Builder
	ki := 0
	for c in text {
		ci := (c - int(key[ki]-65) + 26) % 26
		strings.write_byte(&sb, u8(ci + 65))
		ki = (ki + 1) % len(key)
	}
	return strings.to_string(sb)
}

main :: proc() {
	txt: [1024]int
	n := 0
	for c in ENCODED {
		if c >= 'A' && c <= 'Z' {
			txt[n] = int(c - 'A')
			n += 1
		}
	}
	best_fit: f64 = 1e100
	best_key: [32]u8
	best_len := 0
	for j in 1 ..= 26 {
		key: [32]u8
		fit := freq_every_nth(txt[:n], key[:j])
		if fit < best_fit {
			best_fit = fit
			best_key = key
			best_len = j
		}
	}
	fmt.printf("Key: %s\n\nText: %s\n", string(best_key[:best_len]), decrypt(txt[:n], best_key[:best_len]))
}
