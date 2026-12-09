def Invsqr(n):
    return 1 / (n*n)

if __name__=="__main__":
    start = 1
    end = 1000
    sum = 0.0
    for i in range(start, end + 1):
        sum += Invsqr(i)
    print(f"{sum:16.14f}")