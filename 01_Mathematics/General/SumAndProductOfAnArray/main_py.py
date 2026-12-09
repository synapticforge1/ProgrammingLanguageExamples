if __name__=="__main__":
    numbers = [1, 2, 3, 4]
    total = sum(numbers)

    product = 1
    for i in numbers:
        product *= i

    print(total)
    print(product)