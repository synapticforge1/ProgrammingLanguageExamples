#! python

import time; import sys; write = sys.stdout.write

def runner():
    for i in range(1,100000+1):
        write(str(i) + " ")
    write("\n")

if __name__=="__main__":
    st=time.time()
    runner()
    write(str(1000.0*(time.time()-st))+" ms")
