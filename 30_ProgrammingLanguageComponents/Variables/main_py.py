# Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: the original printed nothing; it now prints the four variables before and after example1 is reassigned, so the output can be compared.
# these examples, respectively, refer to integer, float, boolean, and string objects
example1 = 3
example2 = 3.0
example3 = True
example4 = "hello"
print(example1, example2, example3, example4)

# example1 now refers to a string object.
example1 = "goodbye"
print(example1, example2, example3, example4)
