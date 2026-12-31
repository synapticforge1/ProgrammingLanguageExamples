// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
let print x = printfn "%.7f" x

let M = 2147483647L
let mutable state = 1L

let coordinate () =
    state <- state * 48271L % M
    2L * state - M

let MonteCarloPiGreco niter =
    let action () =
        let x = coordinate ()
        let y = coordinate ()
        if x * x + y * y < M * M then
            1
        else
            0
    let res = [ for x in 1..niter do yield action() ]
    let tmp: float = float(List.reduce (+) res) / float(res.Length)
    4.0*tmp

MonteCarloPiGreco 1000 |> print
MonteCarloPiGreco 1000000 |> print
MonteCarloPiGreco 10000000 |> print
