# /// script
# requires-python = ">=3.14"
# dependencies = [
#     "cryptography>=46.0.4",
# ]
# ///
import sys
from cryptography.hazmat.primitives.asymmetric import rsa, padding
from cryptography.hazmat.primitives import hashes

def generate_keys():
    """Generates a private/public key pair."""
    private_key = rsa.generate_private_key(
        public_exponent=65537,
        key_size=2048,
    )
    public_key = private_key.public_key()
    return private_key, public_key

def encrypt(message, public_key):
    """Encrypts a string message using the public key."""
    ciphertext = public_key.encrypt(
        message.encode(),
        padding.OAEP(
            mgf=padding.MGF1(algorithm=hashes.SHA256()),
            algorithm=hashes.SHA256(),
            label=None
        )
    )
    return ciphertext

def decrypt(ciphertext, private_key):
    """Decrypts ciphertext using the private key."""
    plaintext = private_key.decrypt(
        ciphertext,
        padding.OAEP(
            mgf=padding.MGF1(algorithm=hashes.SHA256()),
            algorithm=hashes.SHA256(),
            label=None
        )
    )
    return plaintext.decode()

def run_demo(user_input=None):
    """The default example logic."""
    print("--- RSA Encryption/Decryption Demo ---")
    
    # 1. Setup keys
    print("[1] Generating 2048-bit RSA keys...")
    priv, pub = generate_keys()
    
    # 2. Define message
    secret_message = user_input if user_input else "Hello, this is a secret RSA message!"
    print(f"[2] Original Message: {secret_message}")
    
    # 3. Encrypt
    encrypted_msg = encrypt(secret_message, pub)
    print(f"[3] Encrypted (Hex): {encrypted_msg.hex()[:60]}...")
    
    # 4. Decrypt
    decrypted_msg = decrypt(encrypted_msg, priv)
    print(f"[4] Decrypted Message: {decrypted_msg}")
    print("---------------------------------------")

if __name__ == "__main__":
    # Check if a CLI argument was provided
    if len(sys.argv) > 1:
        # Use the first argument as the message to encrypt
        custom_message = " ".join(sys.argv[1:])
        run_demo(custom_message)
    else:
        # Run the built-in default example
        run_demo()