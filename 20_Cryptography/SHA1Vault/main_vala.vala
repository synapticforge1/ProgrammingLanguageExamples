// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py. The SHA-1 is GLib.Checksum.
// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
uint8[] sha1_xor (uint8[] data, string key) {
	uint8[] mask = new uint8[20];
	size_t len = 20;
	var cs = new Checksum (ChecksumType.SHA1);
	cs.update (key.data, key.length);
	cs.get_digest (mask, ref len);
	uint8[] result = new uint8[data.length];
	for (int i = 0; i < data.length; i++) {
		result[i] = data[i] ^ mask[i % 20];
	}
	return result;
}

void main () {
	string text = "Default Secret Message";
	string key = "standard-key";
	uint8[] enc = sha1_xor (text.data, key);
	uint8[] dec = sha1_xor (enc, key);
	var hex = new StringBuilder ();
	foreach (uint8 b in enc) {
		hex.append ("%02x".printf (b));
	}
	var plain = new StringBuilder ();
	foreach (uint8 b in dec) {
		plain.append_c ((char) b);
	}
	print ("Message:   %s\n", text);
	print ("Encrypted: %s\n", hex.str);
	print ("Decrypted: %s\n", plain.str);
}
