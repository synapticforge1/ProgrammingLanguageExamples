// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// Index of ch in the square (J shares the cell of I in a 5 x 5 square), or -1 when it is not there.
fn int find(char ch, String alphabet, int n)
{
	if (n == 5 && ch == 'J') ch = 'I';
	for (int j = 0; j < n * n; j++)
	{
		if (ch == alphabet[j]) return j;
	}
	return -1;
}

// Letters that are not in the square (spaces) are ignored. Returns the length written to out.
fn usz encrypt(String msg, String alphabet, int n, char[] out)
{
	int[128] numbers;
	int count = 0;
	foreach (ch : msg)
	{
		int index = find(ch, alphabet, n);
		if (index >= 0)
		{
			numbers[count] = index / n;
			numbers[64 + count] = index % n;
			count++;
		}
	}
	// the rows were stored from 0, the columns from 64: move the columns up behind the rows
	for (int i = 0; i < count; i++) numbers[count + i] = numbers[64 + i];
	for (int i = 0; i < count; i++)
	{
		out[i] = alphabet[numbers[i * 2] * n + numbers[i * 2 + 1]];
	}
	return (usz)count;
}

fn usz decrypt(String msg, String alphabet, int n, char[] out)
{
	int[128] numbers;
	int count = 0;
	foreach (ch : msg)
	{
		int index = find(ch, alphabet, n);
		if (index >= 0)
		{
			numbers[count * 2] = index / n;
			numbers[count * 2 + 1] = index % n;
			count++;
		}
	}
	for (int i = 0; i < count; i++)
	{
		out[i] = alphabet[numbers[i] * n + numbers[count + i]];
	}
	return (usz)count;
}

// Prints the square the way Python's pprint prints a tuple of tuples.
fn void display(String alphabet, int n)
{
	for (int r = 0; r < n; r++)
	{
		io::print(r == 0 ? "((" : " (");
		for (int c = 0; c < n; c++)
		{
			if (c > 0) io::print(", ");
			io::printf("'%c'", alphabet[r * n + c]);
		}
		io::printn(r == n - 1 ? "))" : "),");
	}
}

fn void run_test(String msg, String alphabet, int n)
{
	char[64] enc;
	char[64] dec;
	display(alphabet, n);
	io::printfn("Message  : %s", msg);
	usz el = encrypt(msg, alphabet, n, &enc);
	String cipher = (String)enc[:el];
	io::printfn("Encrypted: %s", cipher);
	usz dl = decrypt(cipher, alphabet, n, &dec);
	io::printfn("Decrypted: %s", (String)dec[:dl]);
	io::printn("");
}

fn void main()
{
	String upper = "THE INVASION WILL START ON THE FIRST OF JANUARY";
	String no_j = "THE INVASION WILL START ON THE FIRST OF IANUARY";
	run_test("ATTACKATDAWN", "ABCDEFGHIKLMNOPQRSTUVWXYZ", 5);
	run_test("FLEEATONCE", "BGWKZQPNDSIOAXEFCLUMTHYVR", 5);
	run_test("FLEEATONCE", "ABCDEFGHIKLMNOPQRSTUVWXYZ", 5);
	run_test(no_j, "PLAYFIREXMBCDGHKNOQSTUVWZ", 5);
	run_test(upper, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", 6);
}
