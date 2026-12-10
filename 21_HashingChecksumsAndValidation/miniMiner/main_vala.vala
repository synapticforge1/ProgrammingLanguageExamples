// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
// SHA-256 comes from GLib's Checksum; the second hash is of the raw bytes of the first.
int64 mine(string text, string difficulty, int64 start_nonce, int64 step_by, int64 limit) {
	var nonce = start_nonce;
	uint8[] digest = new uint8[32];
	while (nonce < limit) {
		// Create the input string: "Rosetta code" + nonce
		string input_str = "%s%lld".printf(text, nonce);

		// Double SHA-256
		var first = new Checksum(ChecksumType.SHA256);
		first.update(input_str.data, input_str.length);
		size_t len = 32;
		first.get_digest(digest, ref len);

		var second = new Checksum(ChecksumType.SHA256);
		second.update(digest, 32);
		string final_hash = second.get_string();

		if (final_hash.has_prefix(difficulty)) {
			return nonce;
		}

		nonce += step_by;
	}
	return -1;
}

void main() {
	string text = "Rosetta code";
	string difficulty = "000000";
	int64 range_limit = 13000000;

	// PASS 1: EVEN
	print("Starting PASS 1: Even numbers only...\n");
	int64 result = mine(text, difficulty, 0, 2, range_limit);
	if (result >= 0) {
		print("Success! Found in Even Pass. Nonce: %lld\n", result);
		return;
	}

	// PASS 2: ODD
	print("Even Pass failed. Starting PASS 2: Odd numbers only...\n");
	result = mine(text, difficulty, 1, 2, range_limit);
	if (result >= 0) {
		print("Success! Found in Odd Pass. Nonce: %lld\n", result);
		return;
	}

	print("No hash found within the range 0-%lld\n", range_limit);
}
