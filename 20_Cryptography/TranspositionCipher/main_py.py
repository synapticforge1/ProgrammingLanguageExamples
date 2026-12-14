# Original example from this collection (not a Rosetta Code task): TranspositionCipher
# Existing Python version from this collection (written before the 18-language conversion).
import math

def encrypt_transposition(key, message):
    # Remove spaces and prepare the grid
    message = message.replace(" ", "")
    columns = key
    rows = math.ceil(len(message) / columns)
    
    # Pad with 'X' to fill the grid perfectly
    padded_message = message.ljust(rows * columns, 'X')
    
    ciphertext = ""
    # Read column by column
    for col in range(columns):
        for row in range(rows):
            index = col + (row * columns)
            ciphertext += padded_message[index]
            
    return ciphertext

def decrypt_transposition(key, ciphertext):
    columns = key
    rows = math.ceil(len(ciphertext) / columns)
    
    # Create a list to represent the grid
    plaintext_grid = [''] * len(ciphertext)
    
    # Fill the grid column by column
    char_idx = 0
    for col in range(columns):
        for row in range(rows):
            # Calculate where this character belongs in the original row-based grid
            index = col + (row * columns)
            if char_idx < len(ciphertext):
                plaintext_grid[index] = ciphertext[char_idx]
                char_idx += 1
                
    return "".join(plaintext_grid)

# --- Interactive Test ---
if __name__ == "__main__":
    key = 4
    original = "MEETMEATTHEPARK"
    
    encrypted = encrypt_transposition(key, original)
    decrypted = decrypt_transposition(key, encrypted)
    
    print(f"Key:       {key}")
    print(f"Original:  {original}")
    print(f"Encrypted: {encrypted}")
    print(f"Decrypted: {decrypted}")
