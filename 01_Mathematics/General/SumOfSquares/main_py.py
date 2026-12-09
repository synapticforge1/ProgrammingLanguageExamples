if __name__=="__main__":
    print(sum(x * x for x in [1, 2, 3, 4, 5]))
    # or
    print(sum(x ** 2 for x in [1, 2, 3, 4, 5]))
    # or
    print(sum(pow(x, 2) for x in [1, 2, 3, 4, 5]))