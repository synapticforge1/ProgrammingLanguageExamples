---
[dependencies]
sha2 = "0.10"
hex = "0.4"
---
use sha2::{Digest, Sha256};

fn main() {
    // We store these as [u8; 32] for direct comparison with the hash output
    let h1 =
        hex::decode("1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad").unwrap();
    let h2 =
        hex::decode("3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b").unwrap();
    let h3 =
        hex::decode("74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f").unwrap();
    let targets = [&h1[..], &h2[..], &h3[..]];

    // Using a single buffer to avoid repeated allocations
    let mut letters = [0u8; 5];

    // Simple nested loops (ASCII 97-122 is 'a'-'z')
    for i0 in 97..123u8 {
        letters[0] = i0;
        for i1 in 97..123u8 {
            letters[1] = i1;
            for i2 in 97..123u8 {
                letters[2] = i2;
                for i3 in 97..123u8 {
                    letters[3] = i3;
                    for i4 in 97..123u8 {
                        letters[4] = i4;

                        // Create hasher, update, and finalize
                        let mut hasher = Sha256::new();
                        hasher.update(letters);
                        let result = hasher.finalize();

                        // Compare against our target list
                        for target in targets.iter() {
                            if result.as_slice() == *target {
                                let password = std::str::from_utf8(&letters).unwrap();
                                println!("{} => {:x}", password, result);
                            }
                        }
                    }
                }
            }
        }
    }
}
