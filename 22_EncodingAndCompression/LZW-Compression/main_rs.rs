---
[dependencies]
---
// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::collections::HashMap;

/// Compresses a string into a list of symbols using LZW.
pub fn compress(uncompressed: &str) -> Vec<u32> {
    let mut dict_size = 256;
    let mut dictionary: HashMap<String, u32> = (0..dict_size)
        .map(|i| ((i as u8 as char).to_string(), i as u32))
        .collect();

    let mut w = String::new();
    let mut result = Vec::new();

    for c in uncompressed.chars() {
        let mut wc = w.clone();
        wc.push(c);

        if dictionary.contains_key(&wc) {
            w = wc;
        } else {
            result.push(*dictionary.get(&w).unwrap());
            // Add wc to the dictionary
            dictionary.insert(wc, dict_size);
            dict_size += 1;
            w = c.to_string();
        }
    }

    // Output the code for w
    if !w.is_empty() {
        result.push(*dictionary.get(&w).unwrap());
    }
    result
}

/// Decompresses a list of LZW symbols back into a string.
pub fn decompress(compressed: &[u32]) -> Result<String, String> {
    if compressed.is_empty() {
        return Ok(String::new());
    }

    let mut dict_size = 256;
    let mut dictionary: HashMap<u32, String> = (0..dict_size)
        .map(|i| (i as u32, (i as u8 as char).to_string()))
        .collect();

    let mut result = String::new();
    let mut compressed_iter = compressed.iter();
    
    // Get the first element
    let first_k = *compressed_iter.next().unwrap();
    let mut w = dictionary.get(&first_k)
        .ok_or_else(|| format!("Bad compressed k: {}", first_k))?
        .clone();
    
    result.push_str(&w);

    for &k in compressed_iter {
        let entry = if dictionary.contains_key(&k) {
            dictionary.get(&k).unwrap().clone()
        } else if k == dict_size {
            let mut s = w.clone();
            s.push(w.chars().next().unwrap());
            s
        } else {
            return Err(format!("Bad compressed k: {}", k));
        };

        result.push_str(&entry);

        // Add w + entry[0] to the dictionary
        let mut new_entry = w.clone();
        new_entry.push(entry.chars().next().unwrap());
        dictionary.insert(dict_size, new_entry);
        dict_size += 1;

        w = entry;
    }

    Ok(result)
}

fn main() {
    let input = "TOBEORNOTTOBEORTOBEORNOT";
    
    let compressed = compress(input);
    println!("{:?}", compressed);

    match decompress(&compressed) {
        Ok(decompressed) => {
            println!("{}", decompressed);
            assert_eq!(input, decompressed);
        }
        Err(e) => println!("Error: {}", e),
    }
}