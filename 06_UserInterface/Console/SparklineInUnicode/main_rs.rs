// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
const BARS: &'static str = "▁▂▃▄▅▆▇█";

fn print_sparkline(s: &str){
    let v = BARS.chars().collect::<Vec<char>>();
    let nums: Vec<f64> = s.replace(",", " ").split(" ")
                            .filter(|x| !x.is_empty())
                            .map(|x| x.parse::<f64>().unwrap())
                            .collect();
    let min = nums.iter().cloned().fold(f64::INFINITY, f64::min);
    let max = nums.iter().cloned().fold(f64::NEG_INFINITY, f64::max);
    let line: String = nums.iter()
                            .map(|x| v[(((x - min) / (max - min) * 8.0) as usize).min(7)])
                            .collect();
    println!("\nNumbers: {}", s);
    println!("  min: {:.6}; max: {:.6}", min, max);
    println!("  {}", line);
}

fn main(){
    print_sparkline("0 0 1 1");
    print_sparkline(" 0 1 19 20");
    print_sparkline(" 0 999 4000 4999 7000 7999");
    print_sparkline("1 2 3 4 5 6 7 8 7 6 5 4 3 2 1");
    print_sparkline("1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ");
}
