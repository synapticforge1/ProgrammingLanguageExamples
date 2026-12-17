// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct PartialFs {
    f Func @[required]
    fs FuncS @[required]
}

type Func = fn (int) int
type FuncS = fn (Func, []int) []int

fn (p PartialFs) call(seq []int) []int { return p.fs(p.f, seq) } // method of PartialFs

fn fs(f Func, seq []int) []int { return seq.map(f) }

fn f1(n int) int { return 2 * n }

fn f2(n int) int { return n * n }

fn main() {
    fsf1 := PartialFs{f: f1, fs: fs}
    fsf2 := PartialFs{f: f2, fs: fs}
    seq := [1, 2, 3, 4]

    println(fsf1.call(seq))
    println(fsf2.call(seq))
}
