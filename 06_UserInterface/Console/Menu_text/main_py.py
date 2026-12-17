# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def menu(lst):
    if not lst:
        return ""
    n = len(lst)
    while True:
        print("\n   M E N U\n")
        for i in range(n):
            print(f"{i + 1}: {lst[i]}")
        try:
            index = int(input(f"\nEnter your choice 1 - {n} : "))
            if 1 <= index <= n:
                return lst[index - 1]
        except ValueError:
            pass

def main():
    # Added "Exit" to the list
    lst = [
        "fee fie",
        "huff and puff",
        "mirror mirror",
        "tick tock",
        "Exit"
    ]
    
    # Created a loop to keep the menu running
    while True:
        choice = menu(lst)
        
        if choice == "Exit":
            print("\nGoodbye!")
            break  # Breaks the while loop to end the program
            
        print(f"\nYou chose : {choice}")

if __name__ == "__main__":
    main()