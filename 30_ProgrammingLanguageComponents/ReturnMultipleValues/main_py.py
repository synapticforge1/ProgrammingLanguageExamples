# Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def addsub(x, y):
  return x + y, x - y

sum, difference = addsub(33, 12)
print("33 + 12 = %s" % sum)
print("33 - 12 = %s" % difference)
