# Original example from this collection (not a Rosetta Code task): SHA1Vault
# Existing Python version from this collection (written before the 18-language conversion).
import hashlib
import sys

def sha1_xor(data: str, key: str) -> bytes:
    data_bytes = data.encode()
    # Generate a SHA-1 hash of the key to use as the XOR mask
    mask = hashlib.sha1(key.encode()).digest()
    
    # XOR each byte of data with the SHA-1 mask (repeating mask if data is longer)
    return bytes([b ^ mask[i % len(mask)] for i, b in enumerate(data_bytes)])

def run_vault(text="Default Secret Message", key="standard-key"):
    text = text.strip()
    # Encrypt
    encrypted = sha1_xor(text, key)
    hex_out = encrypted.hex()
    
    # Decrypt (XORing again with the same mask reverses the process)
    decrypted = sha1_xor(encrypted.decode('latin1', errors='ignore'), key) # Simple placeholder
    # For true binary safety, we use the encrypted bytes directly:
    decrypted_final = bytes([b ^ hashlib.sha1(key.encode()).digest()[i % 20] for i, b in enumerate(encrypted)])

    print(f"Message:   {text}")
    print(f"Encrypted: {hex_out}")
    print(f"Decrypted: {decrypted_final.decode()}")

if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a not in ["run"] and not a.endswith(".py")]
    run_vault(" ".join(args)) if args else run_vault()