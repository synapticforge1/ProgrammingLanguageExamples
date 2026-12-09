import math

def generate_fibonacci(n):
    fib = [1, 1]
    for i in range(2, n):
        fib.append(fib[i-2] + fib[i-1])
    return fib

def main():
    numbers = generate_fibonacci(1000)

    first_digits = [0] * 10
    for number in numbers:
        first_digits[int(str(number)[0])] += 1

    print(f"{'digit':<12}{'actual':<12}{'expected':<12}")
    for i in range(1, 10):
        actual = first_digits[i] / len(numbers)
        expected = math.log10(1 + 1/i)
        print(f"{i:<12}{actual:<12.6f}{expected:<12.6f}")

if __name__ == "__main__":
    main()