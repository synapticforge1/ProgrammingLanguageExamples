import sys

def main(args):
    for i in range(len(args)):
        print(f"argument #{i} is {args[i]}")

if __name__ == "__main__":
    main(sys.argv[1:])  # Skip the first argument which is the script name