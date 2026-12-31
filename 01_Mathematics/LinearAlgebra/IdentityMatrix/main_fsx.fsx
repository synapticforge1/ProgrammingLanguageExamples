// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Adapted from the Rosetta Code F# solution (GFDL 1.3), updated for the shared test data and output format. See ATTRIBUTION.md.
let ident n = Array2D.init n n (fun i j -> if i = j then 1 else 0)

let m = ident 5
printf "\nIdentity_Matrix_n5: \n\n"
for i in 0 .. 4 do
    let cells = [ for j in 0 .. 4 -> string m.[i, j] ]
    printf "[%s]\n" (String.concat ", " cells)
