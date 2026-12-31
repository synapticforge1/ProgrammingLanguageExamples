// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let horner l x =
    List.rev l |> List.fold ( fun acc c -> x*acc+c) 0

printfn "%d" (horner [-19;7;-4;6] 3)
