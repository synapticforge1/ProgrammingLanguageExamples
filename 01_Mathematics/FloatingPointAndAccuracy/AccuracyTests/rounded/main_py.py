# Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
# Existing Python version from this collection (written before the 18-language conversion). ../RESULTS.md compares the languages.
# Python's round() sends a half to the even neighbour.
import math

def sciround(value: float, sigfigs: int) -> str:
    if value == 0:
        return 0 # type: ignore
    sign = -1 if value < 0 else 1
    exponent = math.floor(math.log10(abs(value))+1)
    sigfigp1 = math.trunc(abs(value)*math.pow(10,sigfigs-exponent+1))-math.trunc(abs(value)*math.pow(10,sigfigs-exponent))*10
    sigfig = math.trunc(abs(value)*math.pow(10,sigfigs-exponent))-math.trunc(abs(value)*math.pow(10,sigfigs-exponent-1))*10
    if sigfigp1 == 5 and sigfig % 2 == 0:
        wholenumber = math.floor(abs(value) * math.pow(10, sigfigs-exponent))
    else:
        wholenumber = round(abs(value) * math.pow(10, sigfigs-exponent))
    return str(sign * wholenumber/math.pow(10,sigfigs-exponent))

if __name__ == "__main__":
    digt = 10
    numerators = [
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18,
        56998, 56999, 57000, 57001, 57002, 57003, 57004, 57005, 57006
    ]
    for num in numerators:
        print(sciround(num / 9.0, digt))
        if num <= 18:
            print(sciround(num / 7.0, digt))