import time

def timenow(): return time.time()
def div(a,b): return int(a/b)
def rangen(x,y): return range(x,y+1)

def calcN(n):
    t1 = timenow()
    ans = 0
    for a1 in rangen(1,div(n, 8)):
        r1 = n - a1
        for a2 in rangen(a1,div(r1, 7)):
            r2 = r1 - a2
            for a3 in rangen(a2,div(r2, 6)):
                r3 = r2 - a3
                for a4 in rangen(a3,div(r3, 5)):
                    r4 = r3 - a4
                    for a5 in rangen(a4,div(r4, 4)):
                        r5 = r4 - a5
                        for a6 in rangen(a5,div(r5, 3)):
                            r6 = r5 - a6
                            for a7 in rangen(a6,div(r6, 2)):
                                a8 = r6 - a7
                                ans += a1^a2^a3^a4^a5^a6^a7^a8
    print("n = {}, ans = {}, cost = {}".format(n,ans,timenow() - t1))

if __name__=="__main__":
    calcN(100)
    calcN(160)
    calcN(300)
    calcN(400)
    calcN(500)
    calcN(600)