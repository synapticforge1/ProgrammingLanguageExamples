fn do_chao(msg: &str, lalpha: &str, ralpha: &str, en: bool, show: bool) -> String {
    let msg = correct_case(msg);
    let mut out = String::new();

    if show == true {
        println!("{}", "=".repeat(54));
        println!("{}left:{}right: ", " ".repeat(10), " ".repeat(21));
        println!("{}", "=".repeat(54));
        println!("{} {}\n", lalpha, ralpha);}

    for l in msg.chars() {
        if en == true {
            let (lalpha, _ralpha) = rotate_wheels(&lalpha, &ralpha, l);
            out.push(lalpha.chars().next().unwrap());
        } else {
            let (ralpha, _lalpha) = rotate_wheels(&ralpha, &lalpha, l);
            out.push(ralpha.chars().next().unwrap());}
        let (lalpha, ralpha) = scramble_wheels(&lalpha, &ralpha);
   
        if show == true {
            println!("{} {}", lalpha, ralpha);}}
    return out}

fn correct_case(string: &str) -> String {
    string.chars()
        .filter(|c| c.is_ascii_alphabetic())
        .map(|c| c.to_ascii_uppercase())
        .collect()}

fn permu(alp: &str, num: usize) -> String {
    let (left, right) = alp.split_at(num);
    return format!("{}{}", right, left)}

fn rotate_wheels(lalph: &str, ralph: &str, key: char) -> (String, String) {
    let newin = ralph.find(key).unwrap_or(0);
    return (permu(lalph, newin), permu(ralph, newin))}

fn scramble_wheels(lalph: &str, ralph: &str) -> (String, String) {
    let mut lalph = lalph.chars().collect::<Vec<_>>();
    lalph.rotate_left(1);
    lalph.swap(1, 14);

    let mut ralph = ralph.chars().collect::<Vec<_>>();
    ralph.rotate_right(1);
    ralph.swap(3, 14);

    return (lalph.into_iter().collect(), ralph.into_iter().collect())}

fn main() {
    let lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
    let ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
    let msg = "WELLDONEISBETTERTHANWELLSAID";
    println!("L: {}", lalpha);
    println!("R: {}", ralpha);
    println!("I: {}", msg);
    println!("O: {}\n", do_chao(msg, lalpha, ralpha, true, false));
    do_chao(msg, lalpha, ralpha, true, true);}