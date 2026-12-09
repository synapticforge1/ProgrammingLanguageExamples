use std::collections::HashMap;

fn create_codes() -> HashMap<char, &'static str> {
    let mut codes = HashMap::new();
    codes.insert('a', "AAAAA");
    codes.insert('b', "AAAAB");
    codes.insert('c', "AAABA");
    codes.insert('d', "AAABB");
    codes.insert('e', "AABAA");
    codes.insert('f', "AABAB");
    codes.insert('g', "AABBA");
    codes.insert('h', "AABBB");
    codes.insert('i', "ABAAA");
    codes.insert('j', "ABAAB");
    codes.insert('k', "ABABA");
    codes.insert('l', "ABABB");
    codes.insert('m', "ABBAA");
    codes.insert('n', "ABBAB");
    codes.insert('o', "ABBBA");
    codes.insert('p', "ABBBB");
    codes.insert('q', "BAAAA");
    codes.insert('r', "BAAAB");
    codes.insert('s', "BAABA");
    codes.insert('t', "BAABB");
    codes.insert('u', "BABAA");
    codes.insert('v', "BABAB");
    codes.insert('w', "BABBA");
    codes.insert('x', "BABBB");
    codes.insert('y', "BBAAA");
    codes.insert('z', "BBAAB");
    codes.insert(' ', "BBBAA"); // use ' ' to denote any non-letter
    codes
}

fn encode(plain_text: &str, message: &str) -> String {
    let codes = create_codes();
    let pt = plain_text.to_lowercase();
    let mut encoded_text = String::new();
    for c in pt.chars() {
        if c.is_ascii_alphabetic() {
            encoded_text.push_str(codes.get(&c).unwrap());
        } else {
            encoded_text.push_str(codes.get(&' ').unwrap());
        }
    }
    let mg = message.to_lowercase();
    let mut result = String::new();
    let mut count = 0;
    for c in mg.chars() {
        if c.is_ascii_alphabetic() {
            if encoded_text.chars().nth(count).unwrap() == 'A' {
                result.push(c);
            } else {
                result.push(c.to_ascii_uppercase());
            }
            count += 1;
            if count == encoded_text.len() {
                break;
            }
        } else {
            result.push(c);
        }
    }
    result
}

fn decode(message: &str) -> String {
    let codes = create_codes();
    let mut et = String::new();
    for c in message.chars() {
        if c.is_ascii_lowercase() {
            et.push('A');
        } else if c.is_ascii_uppercase() {
            et.push('B');
        }
    }
    let mut decoded_text = String::new();
    for quintet in et.as_bytes().chunks(5) {
        let quintet_str = std::str::from_utf8(quintet).unwrap();
        let key = codes.iter().find(|&(_, &v)| v == quintet_str).map(|(&k, _)| k).unwrap();
        decoded_text.push(key);
    }
    decoded_text
}

fn main() {
    let plain_text = "the quick brown fox jumps over the lazy dog";
    let message = "bacon's cipher is a method of steganography created by francis bacon. \
        this task is to implement a program for encryption and decryption of \
        plaintext using the simple alphabet of the baconian cipher or some \
        other kind of representation of this alphabet (make anything signify anything). \
        the baconian alphabet may optionally be extended to encode all lower \
        case characters individually and/or adding a few punctuation characters \
        such as the space.";
    let cipher_text = encode(plain_text, message);
    println!("Cipher text ->\n{}", cipher_text);
    let decoded_text = decode(&cipher_text);
    println!("\nHidden text ->\n{}", decoded_text);
}


