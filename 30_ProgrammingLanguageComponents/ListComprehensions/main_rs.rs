---
[dependencies]
---
// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let n = 20;
    println!("Triples1: {:?}", pts1(n));
    println!("Triples2: {:?}", pts2(n));
    println!("Triples3: {:?}", pts3(n));
}

type Triple = (i32, i32, i32);

// pts1: List comprehension style
fn pts1(n: i32) -> Vec<Triple> {
    let m = 1 + n;
    (1..m)
        .flat_map(move |x| {
            (x..m).flat_map(move |y| {
                (y..m).filter_map(move |z| {
                    if x.pow(2) + y.pow(2) == z.pow(2) {
                        Some((x, y, z))
                    } else {
                        None
                    }
                })
            })
        })
        .collect()
}

// pts2: bindList style
fn pts2(n: i32) -> Vec<Triple> {
    let m = 1 + n;
    bind_list((1..m).collect(), move |x| {
        bind_list((x..m).collect(), move |y| {
            bind_list((y..m).collect(), move |z| {
                if x.pow(2) + y.pow(2) == z.pow(2) {
                    vec![(x, y, z)]
                } else {
                    vec![]
                }
            })
        })
    })
}

// pts3: concatMap style
fn pts3(n: i32) -> Vec<Triple> {
    let m = 1 + n;
    concat_map(move |x: i32| {
        concat_map(move |y: i32| {
            concat_map(move |z: i32| {
                if x.pow(2) + y.pow(2) == z.pow(2) {
                    vec![(x, y, z)]
                } else {
                    vec![]
                }
            })((y..m).collect())
        })((x..m).collect())
    })((1..m).collect())
}

// --- GENERIC HELPERS ---

fn concat_map<A, B, F>(f: F) -> impl Fn(Vec<A>) -> Vec<B>
where
    F: Fn(A) -> Vec<B> + Copy + 'static,
    A: 'static,
    B: 'static,
{
    move |xs| xs.into_iter().flat_map(&f).collect()
}

fn bind_list<A, B, F>(xs: Vec<A>, f: F) -> Vec<B>
where
    F: Fn(A) -> Vec<B>,
{
    xs.into_iter().flat_map(f).collect()
}
