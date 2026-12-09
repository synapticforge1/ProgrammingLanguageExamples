import os

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    file_paths = [cwd+"/docs_py/output_py.txt"]
    dir_paths = [cwd+"/docs_py"]

    for path in dir_paths:
        try:
            os.mkdir(path)
            print(f"{path} successfully created")
        except FileExistsError:
            print(f"{path} already exists")

    for path in file_paths:
        try:
            with open(path, 'x') as f:
                print(f"{path} successfully created")
        except FileExistsError:
            print(f"{path} already exists")        