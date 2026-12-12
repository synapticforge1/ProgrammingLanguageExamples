// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_c.c. The SHA-256 is std.digest.sha from Phobos.
import std.digest.sha : sha256Of;
import std.stdio : writefln, writeln;
import std.format : sformat;

// Returns the first nonce >= startNonce (stepping by stepBy, below limit) whose double SHA-256 hex digest
// starts with difficulty, or -1.
long mine(string text, string difficulty, long startNonce, long stepBy, long limit) {
    char[64] input;
    for (long nonce = startNonce; nonce < limit; nonce += stepBy) {
        // Create the input string: "Rosetta code" + nonce
        auto msg = sformat(input[], "%s%d", text, nonce);

        // Double SHA-256: the second hash is of the raw bytes of the first
        ubyte[32] firstPass = sha256Of(msg);
        ubyte[32] finalHash = sha256Of(firstPass[]);

        // Compare the start of the hex digest with the difficulty string
        bool ok = true;
        foreach (i; 0 .. difficulty.length) {
            int nib = (i % 2 == 0) ? finalHash[i / 2] >> 4 : finalHash[i / 2] & 15;
            char hc = cast(char)(nib < 10 ? '0' + nib : 'a' + nib - 10);
            if (hc != difficulty[i]) { ok = false; break; }
        }
        if (ok) return nonce;
    }
    return -1;
}

void main() {
    string text = "Rosetta code";
    string difficulty = "000000";
    long rangeLimit = 13000000;

    // PASS 1: EVEN
    writeln("Starting PASS 1: Even numbers only...");
    long result = mine(text, difficulty, 0, 2, rangeLimit);
    if (result >= 0) {
        writefln("Success! Found in Even Pass. Nonce: %d", result);
        return;
    }

    // PASS 2: ODD
    writeln("Even Pass failed. Starting PASS 2: Odd numbers only...");
    result = mine(text, difficulty, 1, 2, rangeLimit);
    if (result >= 0) {
        writefln("Success! Found in Odd Pass. Nonce: %d", result);
        return;
    }

    writefln("No hash found within the range 0-%d", rangeLimit);
}
