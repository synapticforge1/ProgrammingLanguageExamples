# Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def sumDigits(num, base=10):
    if base < 2:
        print("Error: base must be at least 2")
        return
    
    num, sum = abs(num), 0
    while num >= base:
        num, rem = divmod(num, base)
        sum += rem
    return sum + num

if __name__=="__main__":
    print(sumDigits(1))
    print(sumDigits(12345))
    print(sumDigits(-123045))
    print(sumDigits(0xfe, 16))
    print(sumDigits(0xf0e, 16))