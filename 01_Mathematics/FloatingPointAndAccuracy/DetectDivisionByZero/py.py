def div_check(x, y):
  try:
    x / y
  except ZeroDivisionError:
    return True
  else:
    return False

print(div_check(40,0))
