macro_rules! comp {
    ($e:expr, for $x:pat in $xs:expr $(, if $c:expr)?) => {{
        $xs.filter_map(move |$x| if $($c &&)? true { Some($e) } else { None })
    }};
    ($e:expr, for $x:pat in $xs:expr $(, for $y:pat in $ys:expr)+ $(, if $c:expr)?) => {{
        $xs.flat_map(move |$x| comp!($e, $(for $y in $ys),+ $(, if $c)?))
    }};
}

fn pyth(n: u32) -> impl Iterator<Item = [u32; 3]> {
    comp!(
        [x, y, z],
        for x in 1..=n,
        for y in x..=n,
        for z in y..=n,
        if x.pow(2) + y.pow(2) == z.pow(2)
    )
}

fn main(){
    pyth(20);
}