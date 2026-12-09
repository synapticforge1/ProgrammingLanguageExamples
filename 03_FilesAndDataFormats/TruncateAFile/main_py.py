import os

def truncate_file(file_name: str, new_size: int) -> None:
    try:
        if new_size >= os.path.getsize(file_name):
            print("Requested file size isn't less than existing size")
        else:
            with open(file_name, "r+b") as file:
                file.truncate(new_size)
    except Exception as ex:
        print(str(ex))

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    file_path = cwd + "/rsc/test.txt"
    truncate_file(file_path, 10)