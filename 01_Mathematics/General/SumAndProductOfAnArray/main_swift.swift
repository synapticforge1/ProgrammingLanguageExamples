// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and current Swift syntax. See ATTRIBUTION.md.
let a = [1, 2, 3, 4]
print(a.reduce(0, +))
print(a.reduce(1, *))
