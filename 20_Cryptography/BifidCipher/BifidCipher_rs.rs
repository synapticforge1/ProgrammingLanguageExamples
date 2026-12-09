use std::collections::HashMap;
use std::iter::repeat_with;

fn group<T>(it: Vec<T>, n: usize) -> Vec<Vec<T>> {
    it.chunks(n).map(|chunk| chunk.to_vec()).collect()
}

type Square = Vec<Vec<char>>;

fn polybius_square(alphabet: &str) -> Square {
    let size = (alphabet.len() as f64).sqrt().ceil() as usize;
    group(alphabet.chars().collect(), size)
}

fn polybius_map(square: &Square) -> HashMap<char, (usize, usize)> {
    let mut map = HashMap::new();
    for (i, row) in square.iter().enumerate() {
        for (j, &item) in row.iter().enumerate() {
            map.insert(item, (i + 1, j + 1));
        }
    }
    map
}

fn encrypt(message: &str, square: &Square) -> String {
    let map = polybius_map(square);
    message.chars()
        .filter_map(|c| map.get(&c))
        .flat_map(|&(x, y)| vec![x, y])
        .collect::<Vec<_>>()
        .chunks(2)
        .map(|pair| square[pair[0] - 1][pair[1] - 1])
        .collect()
}

fn decrypt(message: &str, square: &Square) -> String {
    let map = polybius_map(square);
    let indices = message.chars()
        .filter_map(|c| map.get(&c))
        .cloned()
        .collect::<Vec<_>>();
    indices.chunks(2)
        .map(|pair| square[pair[0] - 1][pair[1] - 1])
        .collect()
}

fn normalize(message: &str) -> String {
    message.to_uppercase().replace('J', "I")
}

fn main() {
    let typical_polybius_square = polybius_square(
        &("ABCDEFGHIKLMNOPQRSTUVWXYZ".chars().collect::<String>())
    );
    let example_polybius_square = polybius_square(
        &"BGWKZQPNDSIOAXEFCLUMTHYVR"
    );
    let test_cases = vec![
        ("ATTACKATDAWN", &typical_polybius_square),
        ("FLEEATONCE", &example_polybius_square),
        ("FLEEATONCE", &typical_polybius_square),
        (
            &normalize("The invasion will start on the first of January"),
            &polybius_square(&"PLAYFIREXMBCDGHKNOQSTUVWZ")
        ),
        (
            &"THE INVASION WILL START ON THE FIRST OF JANUARY".to_string(),
            &polybius_square(&("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789".chars().collect::<String>()))
        ),
    ];
    for (message, square) in test_cases {
        println!("{:?}", square);
        println!("Message  : {}", message);
        println!("Encrypted: {}", encrypt(message, square));
        println!("Decrypted: {}", decrypt(&encrypt(message, square), square));
        println!("");
    }
}


