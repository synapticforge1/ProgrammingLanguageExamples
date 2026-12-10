# Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import hashlib

def generate_md5(text):
    """
    Generates an MD5 hex digest of the input string.
    """
    # 1. Encode the string to bytes (MD5 requires byte input)
    encoded_text = text.encode('utf-8')
    
    # 2. Create the MD5 hash object
    md5_hash = hashlib.md5(encoded_text)
    
    # 3. Return the hexadecimal representation of the digest
    return md5_hash.hexdigest()

# --- Example of Use ---
if __name__ == "__main__":
    user_input = "Hello, World!"
    hashed_output = generate_md5(user_input)

    print(f"Original Text: {user_input}")
    print(f"MD5 Hash:      {hashed_output}")
