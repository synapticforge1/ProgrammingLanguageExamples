---
[dependencies]
---
// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn to_bits(n: u32, group: usize, sep: &str, pad: bool) -> String {
    let mut bits = format!("{:b}", n);
    
    if pad {
        let target_len = ((bits.len() as f64 / group as f64).ceil() as usize) * group;
        if bits.len() < target_len {
            let padding = "0".repeat(target_len - bits.len());
            bits = format!("{}{}", padding, bits);
        }
    }

    let mut chunks: Vec<String> = Vec::new();
    let mut temp_bits = bits.as_str();

    while !temp_bits.is_empty() {
        let split_pos = if temp_bits.len() > group {
            temp_bits.len() - group
        } else {
            0
        };
        chunks.push(temp_bits[split_pos..].to_string());
        temp_bits = &temp_bits[..split_pos];
    }

    chunks.reverse();
    
    let rsep: String = sep.chars().rev().collect();
    let mut answer = chunks.join(&rsep);
    
    // Mimic the TS behavior: '0'.repeat(_sep.length - 1) + answer
    if pad && sep.len() > 1 {
        let prefix = "0".repeat(sep.len() - 1);
        answer = format!("{}{}", prefix, answer);
    }
    
    answer
}

fn to_vlq(n: u32) -> String {
    to_bits(n, 7, "1_", true)
}

fn to_int(vlq: &str) -> u32 {
    // We need to strip out all continuation bits ("1_") to get the raw binary
    let cleaned = vlq.replace("_1", "");
    u32::from_str_radix(&cleaned, 2).unwrap_or(0)
}

#[allow(dead_code)]
fn vlq_send(vlq: &str) {
    let bytes: Vec<&str> = vlq.split('_').rev().collect();
    for (i, byte) in bytes.iter().enumerate() {
        let val = u32::from_str_radix(byte, 2).unwrap_or(0);
        println!("Sent byte {:>3}: 0x{:02x}", i, val);
    }
}

fn main() {
    let numbers: [u32; 10] = [
        254, 255, 256, 257, 
        65534, 65535, 65536, 65537, 
        0x200000, 0x1fffff
    ];

    for &n in &numbers {
        let vlq_str = to_vlq(n);
        println!(
            "int: {:>7} bin: {:>26} vlq: {:>35} vlq->int: {:>7}",
            n,
            to_bits(n, 8, "_", true),
            vlq_str,
            to_int(&vlq_str)
        );
    }
}