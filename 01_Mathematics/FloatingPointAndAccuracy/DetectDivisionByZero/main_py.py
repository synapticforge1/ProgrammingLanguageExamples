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