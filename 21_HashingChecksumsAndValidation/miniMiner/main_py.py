# Original example from this collection (not a Rosetta Code task): miniMiner
# Existing Python version from this collection (written before the 18-language conversion).
import hashlib

# 1 zero -> average guesses req'd = 16
# 2 zero -> average guesses req'd = 295
# 3 zero -> average guesses req'd = 8,362
# 4 zero -> average guesses req'd = 23,109
# 5 zero -> average guesses req'd = 1,860,936
# 6 zero -> average guesses req'd = 6,085,416
# 7 zero -> average guesses req'd = 442,079,530
# 8 zero -> average guesses req'd = 4,294,967,296

def mine(text, difficulty, start_nonce, step_by, limit):
    nonce = start_nonce
    while nonce < limit:
        # Create the input string: "Rosetta code" + nonce
        input_str = f"{text}{nonce}"
        
        # Double SHA-256
        # First hash
        first_pass = hashlib.sha256(input_str.encode('utf-8')).digest()
        # Second hash (on the raw bytes of the first hash)
        final_hash = hashlib.sha256(first_pass).hexdigest()

        if final_hash.startswith(difficulty):
            return nonce
        
        nonce += step_by
    return None

def main():
    text = "Rosetta code"
    difficulty = "000000"
    range_limit = 13000000

    # PASS 1: EVEN
    print("Starting PASS 1: Even numbers only...")
    result = mine(text, difficulty, 0, 2, range_limit)
    if result is not None:
        print(f"Success! Found in Even Pass. Nonce: {result}")
        return

    # PASS 2: ODD
    print("Even Pass failed. Starting PASS 2: Odd numbers only...")
    result = mine(text, difficulty, 1, 2, range_limit)
    if result is not None:
        print(f"Success! Found in Odd Pass. Nonce: {result}")
        return

    print(f"No hash found within the range 0-{range_limit}")

if __name__ == "__main__":
    main()