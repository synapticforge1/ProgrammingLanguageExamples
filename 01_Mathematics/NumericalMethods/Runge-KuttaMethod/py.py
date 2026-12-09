import math

t,k1,k2,k3,k4,y = 0,0,0,0,0,1
for i in range(101):
    t = i / 10
    if t == math.floor(t):
        actual = math.pow((math.pow(t,2) + 4), 2) / 16
        print(f'y({t})\t= {y:.8f}\t error = {(actual - y):.2e}')
    k1 = t * math.sqrt(y)
    k2 = (t + 0.05) * math.sqrt(y + 0.05 * k1)
    k3 = (t + 0.05) * math.sqrt(y + 0.05 * k2)
    k4 = (t + 0.10) * math.sqrt(y + 0.10 * k3)
    y += 0.1 * (k1 + 2 * (k2 + k3) + k4) / 6
