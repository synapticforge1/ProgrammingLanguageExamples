import sys

def main():
    print(f"This program is named {sys.argv[0]}.")
    for i in range(1, len(sys.argv)):
        print(f"the argument #{i} is {sys.argv[i]}")

if __name__ == "__main__":
    main()