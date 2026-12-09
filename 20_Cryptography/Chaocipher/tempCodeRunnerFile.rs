fn makealpha(key: &str) -> String {
//     let alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
//     let mut z = HashSet::new();
//     let key = key.chars().chain(alpha.chars().rev())
//         .filter(|&c| c.is_ascii_alphabetic())
//         .filter(|&c| z.insert(c))
//         .collect::<String>();
//     key
// }