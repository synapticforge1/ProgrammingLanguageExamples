# Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def concatenate_arrays(x, y):
    return x + y


if __name__ == "__main__":
    a_vec = [1, 2, 3, 4, 5]
    b_vec = [6] * 5
    c_vec = concatenate_arrays(a_vec, b_vec)
    print(f"{a_vec} ~ {b_vec} => {c_vec}")