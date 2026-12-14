// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer, fixed buffers, f64). See ATTRIBUTION.md.
const std = @import("std");

const CRYPTOGRAM: []const u8 =
    \\MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH
    \\VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD
    \\ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS
    \\FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG
    \\ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ
    \\ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS
    \\JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT
    \\LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST
    \\MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH
    \\QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV
    \\RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW
    \\TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO
    \\SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR
    \\ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX
    \\BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB
    \\BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA
    \\FWAML ZZRXJ EKAHV FASMU LVVUT TGK
;

const FREQUENCIES = [_]f64{
    0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015,
    0.06094, 0.06966, 0.00153, 0.00772, 0.04025, 0.02406, 0.06749,
    0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056, 0.02758,
    0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
};

fn bestMatch(a: []const f64) u8 {
    var sum: f64 = 0;
    for (a) |val| {
        sum += val;
    }

    var best_fit: f64 = std.math.floatMax(f64);
    var best_rotate: u8 = 0;

    var rotate: u8 = 0;
    while (rotate <= 25) : (rotate += 1) {
        var fit: f64 = 0;
        var i: usize = 0;
        while (i <= 25) : (i += 1) {
            const char_freq = FREQUENCIES[i];
            const idx = (i + rotate) % 26;
            const d = a[idx] / sum - char_freq;
            fit += d * d / char_freq;
        }
        if (fit < best_fit) {
            best_fit = fit;
            best_rotate = rotate;
        }
    }

    return best_rotate;
}

fn freqEveryNth(msg: []const u8, key: []u8) f64 {
    const len = msg.len;
    const interval = key.len;
    var accu: [26]f64 = @splat(0);

    var j: usize = 0;
    while (j < interval) : (j += 1) {
        var out: [26]f64 = @splat(0);

        var i: usize = j;
        while (i < len) : (i += interval) {
            const idx = msg[i];
            out[idx] += 1;
        }

        const rot = bestMatch(&out);
        key[j] = rot + 'A';

        var k: usize = 0;
        while (k <= 25) : (k += 1) {
            const idx = (k + rot) % 26;
            accu[k] += out[idx];
        }
    }

    var sum: f64 = 0;
    for (accu) |val| {
        sum += val;
    }

    var ret: f64 = 0;
    var i: usize = 0;
    while (i <= 25) : (i += 1) {
        const char_freq = FREQUENCIES[i];
        const d = accu[i] / sum - char_freq;
        ret += d * d / char_freq;
    }

    return ret;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // Parse cryptogram: keep only the letters, as indices 0..25
    var cryptogram: [1024]u8 = undefined;
    var n: usize = 0;
    for (CRYPTOGRAM) |c| {
        if (c >= 'A' and c <= 'Z') {
            cryptogram[n] = c - 'A';
            n += 1;
        }
    }
    const msg = cryptogram[0..n];

    var best_fit: f64 = std.math.floatMax(f64);
    var best_key: [32]u8 = undefined;
    var best_len: usize = 0;

    var j: usize = 1;
    while (j <= 26) : (j += 1) {
        var key: [32]u8 = undefined;
        const fit = freqEveryNth(msg, key[0..j]);
        if (fit < best_fit) {
            best_fit = fit;
            best_key = key;
            best_len = j;
        }
    }

    try w.print("Key: {s}\n\nText: ", .{best_key[0..best_len]});
    for (msg, 0..) |c, i| {
        const k = best_key[i % best_len] - 'A';
        const p: u8 = @intCast((@as(u32, c) + 26 - k) % 26);
        try w.writeByte(p + 'A');
    }
    try w.writeByte('\n');
    try w.flush();
}
