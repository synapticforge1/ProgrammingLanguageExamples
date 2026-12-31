# Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def F(n,x,y):
  if n==0:
    return x + y
  elif y==0:
    return x
  else:
    return F(n - 1, F(n, x, y - 1), F(n, x, y - 1) + y)
    
if __name__=="__main__":   
  print("F(1,3,3) = ", F(1,3,3))