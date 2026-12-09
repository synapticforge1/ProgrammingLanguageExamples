import random, math

if __name__=="__main__":
    throws = 1000
    print(4.0 * sum(math.hypot(*[random.random()*2-1
        for q in [0,1]]) < 1
            for p in range(throws)) / float(throws))

    throws = 1000000
    print(4.0 * sum(math.hypot(*[random.random()*2-1
        for q in [0,1]]) < 1
            for p in range(throws)) / float(throws))

    throws = 100000000
    print(4.0 * sum(math.hypot(*[random.random()*2-1
        for q in [0,1]]) < 1
            for p in range(throws)) / float(throws))