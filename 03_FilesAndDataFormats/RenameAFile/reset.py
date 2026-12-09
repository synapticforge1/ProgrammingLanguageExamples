import os

def main():
    # Get the directory where the script is located
    cwd = os.path.dirname(os.path.abspath(__file__))
    
    # Use os.path.join for safer path construction
    # Mapping: (old_name, new_name)
    rename_map = {
        "mydocs/output.txt": "mydocs/input.txt",
        "mydocs": "docs"
    }
    
    for old_name, new_name in rename_map.items():
        old_path = os.path.join(cwd, old_name)
        new_path = os.path.join(cwd, new_name)
        
        if not os.path.exists(old_path):
            print(f"Error: The source '{old_name}' was not found in {cwd}")
            continue

        try:
            os.rename(old_path, new_path)
            print(f"Success: '{old_name}' renamed to '{new_name}'")
        except PermissionError:
            print(f"Error: Permission denied. Is '{old_name}' open in another program?")
        except OSError as e:
            print(f"Error: Could not rename '{old_name}'. {e}")

if __name__ == "__main__":
    main()