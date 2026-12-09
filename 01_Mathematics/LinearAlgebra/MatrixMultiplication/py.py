a=((1, 2, 3), # matrix A #
   (4, 5, 6))

b=((1, 2), # matrix B #
   (3, 4),
   (5, 6))

c=((1, 2, 3))

d=((1),(2),(3))

def MatrixMul( mtx_a, mtx_b):
    tpos_b = zip( *mtx_b)
    rtn = [[ sum( ea*eb for ea,eb in zip(a,b)) for b in tpos_b] for a in mtx_a]

    for r in rtn:
        print('[',end='')
    for val in r:
        print('%8.2f '%val,end='')
    print(']')

print('v = ')
v = MatrixMul(a, b)

#print('u = ')
#u = MatrixMul(c, d)

