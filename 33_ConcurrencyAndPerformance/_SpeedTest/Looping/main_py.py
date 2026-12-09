import time

def runner():
    # .join() is the standard high-performance way to concatenate strings.
    # We use a generator expression (i for i in ...) to save memory.
    output = " ".join(str(i) for i in range(1, 1000001)) + " "
    print(output)

def main():
    start = time.perf_counter()
    runner()
    end = time.perf_counter()
    
    # Convert seconds to milliseconds
    print(f"{(end - start) * 1000} milli-s")

if __name__ == "__main__":
    main()