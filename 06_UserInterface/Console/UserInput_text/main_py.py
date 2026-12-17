# Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def main():
    try:
        # Mimics askinteger
        number_input = input("Enter a Number: ")
        number = int(number_input)
        
        # Mimics askstring
        string = input("Enter a String: ")
        
        # Mimics showinfo
        print("\n--- Results ---")
        print(f"Your input:\n {number} {string}")
        
    except ValueError:
        print("Error: Please enter a valid integer for the number.")

if __name__ == "__main__":
    main()