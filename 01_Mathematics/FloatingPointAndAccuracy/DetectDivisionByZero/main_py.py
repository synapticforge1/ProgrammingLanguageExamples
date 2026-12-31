# Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def div_check(x, y):
  try:
    x / y
  except ZeroDivisionError:
    return "Attempt to divide by zero"
  else:
    return x/y

if __name__=="__main__":
  print(div_check(0,40))
  print(div_check(40,0))