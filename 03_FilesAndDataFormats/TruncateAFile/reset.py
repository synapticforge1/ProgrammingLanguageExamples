import os

def reset_test_file(file_path: str, content: str) -> None:
    try:
        # 'w' mode will overwrite the file if it exists or create it if it doesn't
        with open(file_path, "w", encoding="utf-8") as file:
            file.write(content)
        print(f"Successfully reset {file_path}")
    except Exception as ex:
        print(f"An error occurred: {ex}")

if __name__ == "__main__":
    # Get the directory where reset.py is located
    cwd = os.path.dirname(os.path.abspath(__file__))
    target_file = cwd + "/rsc/test.txt"
    
    reset_test_file(target_file, "this is my file contents")