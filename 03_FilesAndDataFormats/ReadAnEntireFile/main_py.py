import os

def main():
    cwd = os.path.dirname(os.path.abspath(__file__))
    with open(cwd + "/rsc/input.txt", "r", encoding="utf-8") as file:
        print(file.read())

if __name__ == "__main__":
    main()

