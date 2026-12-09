def isnarcissist(x):
    b = 0
    incr = 0
    xs = str(x)
    l = len(xs)
    for incr in range(l):
        b += int(xs[incr])**l
    if x == b:
        return True
    else:
        return False

def main():
    n = 28
    cnt = 1
    i = 0
    print("Finding the first ", n, " Narcissistic numbers:")
    while cnt <= n:
        if isnarcissist(i) == True:
            print(cnt,", ",i)
            cnt += 1
        i += 1

main()