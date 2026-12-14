// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
enum PlayfairOption { NO_Q, I_EQUALS_J }

class Playfair {
	PlayfairOption pfo;
	char[,] table;

	public Playfair (string keyword, PlayfairOption pfo) {
		this.pfo = pfo;
		table = new char[5, 5];
		// Build table.
		bool[] used = new bool[26];
		if (pfo == PlayfairOption.NO_Q) {
			used[16] = true; // Q used
		} else {
			used[9] = true; // J used
		}
		string alphabet = keyword.up () + "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
		int i = 0;
		int j = 0;
		for (int k = 0; k < alphabet.length; k++) {
			char c = (char) alphabet[k];
			if (c < 'A' || c > 'Z') {
				continue;
			}
			int d = c - 65;
			if (!used[d]) {
				table[i, j] = c;
				used[d] = true;
				j++;
				if (j == 5) {
					i++;
					if (i == 5) {
						break; // table has been filled
					}
					j = 0;
				}
			}
		}
	}

	string get_clean_text (string plain_text) {
		string upper = plain_text.up ();
		var clean = new StringBuilder ();
		char prev = '\0';
		for (int i = 0; i < upper.length; i++) {
			char next = (char) upper[i];
			if (next < 'A' || next > 'Z' || (next == 'Q' && pfo == PlayfairOption.NO_Q)) {
				continue;
			}
			if (next == 'J' && pfo == PlayfairOption.I_EQUALS_J) {
				next = 'I';
			}
			if (next == prev) {
				clean.append_c ('X');
			}
			clean.append_c (next);
			prev = next;
		}
		if (clean.len % 2 == 1) {
			// Dangling letter at end so add another letter to complete digram.
			clean.append_c (clean.str[clean.len - 1] != 'X' ? 'X' : 'Z');
		}
		return clean.str;
	}

	void find_char (char c, out int row, out int col) {
		for (int i = 0; i < 5; i++) {
			for (int j = 0; j < 5; j++) {
				if (table[i, j] == c) {
					row = i;
					col = j;
					return;
				}
			}
		}
		row = -1;
		col = -1;
	}

	public string encode (string plain_text) {
		string clean = get_clean_text (plain_text);
		var cipher = new StringBuilder ();
		int l = clean.length;
		for (int i = 0; i < l; i += 2) {
			int row1, col1, row2, col2;
			find_char ((char) clean[i], out row1, out col1);
			find_char ((char) clean[i + 1], out row2, out col2);
			if (row1 == row2) {
				cipher.append_c (table[row1, (col1 + 1) % 5]);
				cipher.append_c (table[row2, (col2 + 1) % 5]);
			} else if (col1 == col2) {
				cipher.append_c (table[(row1 + 1) % 5, col1]);
				cipher.append_c (table[(row2 + 1) % 5, col2]);
			} else {
				cipher.append_c (table[row1, col2]);
				cipher.append_c (table[row2, col1]);
			}
			if (i < l - 2) {
				cipher.append_c (' ');
			}
		}
		return cipher.str;
	}

	public string decode (string cipher_text) {
		var decoded = new StringBuilder ();
		int l = cipher_text.length;
		// cipher_text will include spaces so we need to skip them.
		for (int i = 0; i < l; i += 3) {
			int row1, col1, row2, col2;
			find_char ((char) cipher_text[i], out row1, out col1);
			find_char ((char) cipher_text[i + 1], out row2, out col2);
			if (row1 == row2) {
				decoded.append_c (table[row1, (col1 + 4) % 5]);
				decoded.append_c (table[row2, (col2 + 4) % 5]);
			} else if (col1 == col2) {
				decoded.append_c (table[(row1 + 4) % 5, col1]);
				decoded.append_c (table[(row2 + 4) % 5, col2]);
			} else {
				decoded.append_c (table[row1, col2]);
				decoded.append_c (table[row2, col1]);
			}
			if (i < l - 3) {
				decoded.append_c (' ');
			}
		}
		return decoded.str;
	}

	public void print_table () {
		print ("The table to be used is :\n\n");
		for (int i = 0; i < 5; i++) {
			var line = new StringBuilder ();
			for (int j = 0; j < 5; j++) {
				if (j > 0) {
					line.append_c (' ');
				}
				line.append_c (table[i, j]);
			}
			print ("%s\n", line.str);
		}
	}
}

void main () {
	// Fixed input (the task's example); J = I.
	var pf = new Playfair ("Playfair example", PlayfairOption.I_EQUALS_J);
	pf.print_table ();
	string encoded = pf.encode ("Hide the gold in...the TREESTUMP!!!");
	print ("\nEncoded text is : %s\n", encoded);
	print ("Decoded text is : %s\n", pf.decode (encoded));
}
