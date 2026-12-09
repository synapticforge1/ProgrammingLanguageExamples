---
[dependencies]
dashu = "0.4"
---

use dashu::float::{DBig, Context, round::mode::HalfAway};
use std::str::FromStr;

// 500 digits of precision to match Decimal.set({ precision: 500 })
const PRECISION: usize = 1661; 

fn muller_seq(n: usize) -> f64 {
    let ctx = Context::<HalfAway>::new(PRECISION);
    let mut seq: Vec<DBig> = vec![
        DBig::from(0),
        DBig::from(2),
        DBig::from(-4),
    ];

    let d111 = DBig::from(111);
    let d1130 = DBig::from(1130);
    let d3000 = DBig::from(3000);

    for i in 3..=n {
        let val_i_1 = &seq[i - 1];
        let val_i_2 = &seq[i - 2];

        let term2 = ctx.div(d1130.repr(), val_i_1.repr()).value();
        let denom = ctx.mul(val_i_1.repr(), val_i_2.repr()).value();
        let term3 = ctx.div(d3000.repr(), denom.repr()).value();

        let next_value = d111.clone() - term2 + term3;
        seq.push(next_value);
    }
    seq[n].to_f64().value()
}

fn bank(years: usize) -> f64 {
    let ctx = Context::<HalfAway>::new(PRECISION);
    let e_str = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351";
    let e = DBig::from_str(e_str).unwrap();
    
    let mut balance = e - DBig::from(1);

    for year in 1..=years {
        let year_dbig = DBig::from(year);
        balance = ctx.mul(balance.repr(), year_dbig.repr()).value() - DBig::from(1);
    }
    balance.to_f64().value()
}

fn rump(generic_a: f64, generic_b: f64) -> f64 {
    let ctx = Context::<HalfAway>::new(PRECISION);
    let a = DBig::from_str(&generic_a.to_string()).unwrap();
    let b = DBig::from_str(&generic_b.to_string()).unwrap();

    let b2 = ctx.mul(b.repr(), b.repr()).value();
    let b4 = ctx.mul(b2.repr(), b2.repr()).value();
    let b6 = ctx.mul(b4.repr(), b2.repr()).value();
    let b8 = ctx.mul(b4.repr(), b4.repr()).value();
    let a2 = ctx.mul(a.repr(), a.repr()).value();

    let d11 = DBig::from(11);
    let d121 = DBig::from(121);
    let d333_75 = DBig::from_str("333.75").unwrap();
    let d5_5 = DBig::from_str("5.5").unwrap();
    let d2 = DBig::from(2);

    let term_a = ctx.mul(d11.repr(), a2.repr()).value();
    let term_a = ctx.mul(term_a.repr(), b2.repr()).value();
    let inner = term_a - &b6 - ctx.mul(d121.repr(), b4.repr()).value() - DBig::from(2);

    let res1 = ctx.mul(d333_75.repr(), b6.repr()).value();
    let res2 = ctx.mul(a2.repr(), inner.repr()).value();
    let res3 = ctx.mul(d5_5.repr(), b8.repr()).value();
    let denom = ctx.mul(d2.repr(), b.repr()).value();
    let res4 = ctx.div(a.repr(), denom.repr()).value();

    let final_res = res1 + res2 + res3 + res4;
    final_res.to_f64().value()
}

fn main() {
    for n in [3, 4, 5, 6, 7, 8, 20, 30, 50, 100] {
        println!("{:>4} -> {}", n, muller_seq(n));
    }
    println!();

    println!("Bank balance after 25 years =  {}", bank(25));
    println!();

    for year in (200..=255).step_by(5) {
        println!("{} -> {}", year, bank(year));
    }
    println!();

    println!("rump(77617, 33096) =  {}", rump(77617.0, 33096.0));
}