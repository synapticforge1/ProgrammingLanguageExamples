import io, os

def main():
    cwd = os.path.dirname(os.path.abspath(__file__))
    path = cwd + "/rsc/input.txt"
    
    try:
        with io.open(path, mode="r", encoding="utf-8") as reader:
            while True:
                char = reader.read(1)
                if not char:
                    break
                print(char)
    except IOError as ioe:
        print(f"An error occurred: {ioe}")

if __name__ == "__main__":
    main()

