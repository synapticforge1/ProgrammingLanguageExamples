# Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__=="__main__":
    numbers = [1, 2, 3, 4]
    total = sum(numbers)

    product = 1
    for i in numbers:
        product *= i

    print(total)
    print(product)
