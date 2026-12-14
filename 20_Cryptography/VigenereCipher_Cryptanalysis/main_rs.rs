---
[dependencies]
---
// Rosetta Code: Vigenère cipher/Cryptanalysis - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher/Cryptanalysis
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn vigenere_decrypt(target_freqs: &[f64], input: &str) -> (String, String) {
    let nchars = 26;
    let ord_a = b'A';
    let mut sorted_targets = target_freqs.to_vec();
    sorted_targets.sort_by(|a, b| a.partial_cmp(b).unwrap());

    let frequency = |data: &[u8]| -> Vec<(char, f64)> {
        let mut result = vec![0.0; nchars];
        for &c in data {
            result[(c - ord_a) as usize] += 1.0;
        }
        result
            .into_iter()
            .enumerate()
            .map(|(i, count)| ((ord_a + i as u8) as char, count))
            .collect()
    };

    let correlation = |data: &[u8], sorted_targets: &[f64]| -> f64 {
        let mut freq = frequency(data);
        freq.sort_by(|a, b| a.1.partial_cmp(&b.1).unwrap());
        freq.iter()
            .enumerate()
            .map(|(i, f)| f.1 * sorted_targets[i])
            .sum()
    };

    let cleaned: Vec<u8> = input
        .to_uppercase()
        .chars()
        .filter(|c| c.is_ascii_alphabetic())
        .map(|c| c as u8)
        .collect();

    let mut best_len = 0;
    let mut best_corr = -100.0;

    for i in 2..(cleaned.len() / 20) {
        let mut pieces = vec![vec![]; i];
        for (idx, &c) in cleaned.iter().enumerate() {
            pieces[idx % i].push(c);
        }

        let total_corr: f64 = pieces.iter().map(|p| correlation(p, &sorted_targets)).sum();
        let corr = -0.5 * (i as f64) + total_corr;

        if corr > best_corr {
            best_len = i;
            best_corr = corr;
        }
    }

    if best_len == 0 {
        return ("Text is too short to analyze".to_string(), "".to_string());
    }

    let mut pieces = vec![vec![]; best_len];
    for (idx, &c) in cleaned.iter().enumerate() {
        pieces[idx % best_len].push(c);
    }

    let mut key = String::new();
    for p in pieces {
        let mut fr = frequency(&p);
        fr.sort_by(|a, b| b.1.partial_cmp(&a.1).unwrap());

        let mut m = 0;
        let mut max_corr = 0.0;

        for j in 0..nchars {
            let mut current_corr = 0.0;
            let char_code = ord_a + j as u8;
            for frc in &fr {
                let d = (frc.0 as u8 as i32 - char_code as i32 + nchars as i32) % nchars as i32;
                current_corr += frc.1 * target_freqs[d as usize];
            }
            if current_corr > max_corr {
                m = j;
                max_corr = current_corr;
            }
        }
        key.push((ord_a + m as u8) as char);
    }

    let decoded: String = cleaned
        .iter()
        .enumerate()
        .map(|(i, &c)| {
            let k = key.as_bytes()[i % best_len];
            let decoded_char = (c as i32 - k as i32 + nchars as i32) % nchars as i32;
            (ord_a + decoded_char as u8) as char
        })
        .collect();

    (key, decoded)
}

fn main() {
    let encoded = "
        MOMUD EKAPV TQEFM OEVHP AJMII CDCTI FGYAG JSPXY ALUYM NSMYH
        VUXJE LEPXJ FXGCM JHKDZ RYICU HYPUS PGIGM OIYHF WHTCQ KMLRD
        ITLXZ LJFVQ GHOLW CUHLO MDSOE KTALU VYLNZ RFGBX PHVGA LWQIS
        FGRPH JOOFW GUBYI LAPLA LCAFA AMKLG CETDW VOELJ IKGJB XPHVG
        ALWQC SNWBU BYHCU HKOCE XJEYK BQKVY KIIEH GRLGH XEOLW AWFOJ
        ILOVV RHPKD WIHKN ATUHN VRYAQ DIVHX FHRZV QWMWV LGSHN NLVZS
        JLAKI FHXUF XJLXM TBLQV RXXHR FZXGV LRAJI EXPRV OSMNP KEPDT
        LPRWM JAZPK LQUZA ALGZX GVLKL GJTUI ITDSU REZXJ ERXZS HMPST
        MTEOE PAPJH SMFNB YVQUZ AALGA YDNMP AQOWT UHDBV TSMUE UIMVH
        QGVRW AEFSP EMPVE PKXZY WLKJA GWALT VYYOB YIXOK IHPDS EVLEV
        RVSGB JOGYW FHKBL GLXYA MVKIS KIEHY IMAPX UOISK PVAGN MZHPW
        TTZPV XFCCD TUHJH WLAPF YULTB UXJLN SIJVV YOVDJ SOLXG TGRVO
        SFRII CTMKO JFCQF KTINQ BWVHG TENLH HOGCS PSFPV GJOKM SIFPR
        ZPAAS ATPTZ FTPPD PORRF TAXZP KALQA WMIUD BWNCT LEFKO ZQDLX
        BUXJL ASIMR PNMBF ZCYLV WAPVF QRHZV ZGZEF KBYIO OFXYE VOWGB
        BXVCB XBAWG LQKCM ICRRX MACUO IKHQU AJEGL OIJHH XPVZW JEWBA
        FWAML ZZRXJ EKAHV FASMU LVVUT TGK";

    let english_frequencies = [
        0.08167, 0.01492, 0.02782, 0.04253, 0.12702, 0.02228, 0.02015, 0.06094, 0.06966, 0.00153,
        0.00772, 0.04025, 0.02406, 0.06749, 0.07507, 0.01929, 0.00095, 0.05987, 0.06327, 0.09056,
        0.02758, 0.00978, 0.02360, 0.00150, 0.01974, 0.00074,
    ];

    let (key, decoded) = vigenere_decrypt(&english_frequencies, encoded);
    println!("Key: {}", key);
    println!("\nText: {}", decoded);
}
