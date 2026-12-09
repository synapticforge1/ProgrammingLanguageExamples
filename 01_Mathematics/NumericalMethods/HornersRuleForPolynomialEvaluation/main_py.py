def horner(coeffs, x):
	acc = 0
	for c in reversed(coeffs):
		acc = acc * x + c
	return acc

if __name__=="__main__":
	print(horner((-19, 7, -4, 6), 3))