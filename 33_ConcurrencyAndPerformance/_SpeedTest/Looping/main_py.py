# Original benchmark from this collection (not a Rosetta Code task): Looping
# Existing Python version from this collection (written before the 18-language conversion).
import sys
import time

def runner():
    # .join() is the standard high-performance way to concatenate strings.
    # We use a generator expression (i for i in ...) to save memory.
    output = " ".join(str(i) for i in range(1, 1000001)) + " "
    return output

def main():
    start = time.perf_counter()
    output = runner()
    end = time.perf_counter()

    # The string itself is not printed (about 6.9 MB); a summary read back from it is.
    print(f"Built a string of {output.count(' ')} numbers: {len(output)} characters")
    print(f"Last number: {output.split()[-1]}")

    # Convert seconds to milliseconds
    print(f"{(end - start) * 1000} milli-s", file=sys.stderr)

if __name__ == "__main__":
    main()
