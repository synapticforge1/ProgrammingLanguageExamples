import math

def writedat(filename, x, y, xprecision=3, yprecision=5):
    with open(filename,'w') as f:
        for a, b in zip(x, y):
            print("%.*g\t%.*g" % (xprecision, a, yprecision, b), file=f)
            #or, using the new-style formatting:
            #print("{1:.{0}g}\t{3:.{2}g}".format(xprecision, a, yprecision, b), file=f)
            
x = [1, 2, 3, 1e11]
y = map(math.sqrt, x)
print(y)
# [1.0, 1.4142135623730951, 1.7320508075688772, 316227.76601683791]
writedat("sqrt.dat", x, y)

# check 
for line in open('sqrt.dat'):
    print(line,)