// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (sortInPlace() is now sort(); print joins the numbers). See ATTRIBUTION.md.
var nums = [2, 4, 3, 1, 2]
print(nums.map(String.init).joined(separator: " "))
nums.sort()
print(nums.map(String.init).joined(separator: " "))
