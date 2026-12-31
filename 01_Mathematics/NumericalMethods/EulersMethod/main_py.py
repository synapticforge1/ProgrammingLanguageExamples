# Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def euler(f,y0,a,b,h):
	t,y = a,y0
	while t <= b:
		print("%6.3f %6.3f" % (t,y))
		t += h
		y += h * f(t,y)

def newtoncooling(time, temp):
	return -0.07 * (temp - 20)

if __name__=="__main__":
	euler(newtoncooling,100,0,100,10)
