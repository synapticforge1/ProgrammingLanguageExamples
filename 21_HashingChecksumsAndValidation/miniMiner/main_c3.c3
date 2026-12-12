// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_c.c. The SHA-256 is std::hash::sha256.
import std::io, std::hash::sha256;

// Returns the first nonce >= start_nonce (stepping by step_by, below limit) whose double SHA-256 hex digest
// starts with difficulty, or -1.
fn long mine(String text, String difficulty, long start_nonce, long step_by, long limit)
{
    char[64] input;
    char[20] num;
    for (long nonce = start_nonce; nonce < limit; nonce += step_by)
    {
        // Create the input string: "Rosetta code" + nonce
        int n = (int)text.len;
        input[0:text.len] = text[..];
        int nd = 0;
        long v = nonce;
        if (v == 0)
        {
            num[nd++] = '0';
        }
        while (v > 0)
        {
            num[nd++] = (char)('0' + v % 10);
            v /= 10;
        }
        while (nd > 0)
        {
            input[n++] = num[--nd];
        }

        // Double SHA-256: the second hash is of the raw bytes of the first
        char[32] first_pass = sha256::hash(input[:n]);
        char[32] final_hash = sha256::hash(first_pass[..]);

        // Compare the start of the hex digest with the difficulty string
        bool ok = true;
        for (usz i = 0; i < difficulty.len; i++)
        {
            int nib = (i % 2 == 0) ? final_hash[i / 2] >> 4 : final_hash[i / 2] & 15;
            char hc = (char)(nib < 10 ? '0' + nib : 'a' + nib - 10);
            if (hc != difficulty[i])
            {
                ok = false;
                break;
            }
        }
        if (ok) return nonce;
    }
    return -1;
}

fn void main()
{
    String text = "Rosetta code";
    String difficulty = "000000";
    long range_limit = 13000000;

    // PASS 1: EVEN
    io::printn("Starting PASS 1: Even numbers only...");
    long result = mine(text, difficulty, 0, 2, range_limit);
    if (result >= 0)
    {
        io::printfn("Success! Found in Even Pass. Nonce: %d", result);
        return;
    }

    // PASS 2: ODD
    io::printn("Even Pass failed. Starting PASS 2: Odd numbers only...");
    result = mine(text, difficulty, 1, 2, range_limit);
    if (result >= 0)
    {
        io::printfn("Success! Found in Odd Pass. Nonce: %d", result);
        return;
    }

    io::printfn("No hash found within the range 0-%d", range_limit);
}
