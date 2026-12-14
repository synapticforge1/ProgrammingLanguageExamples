// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.string;

immutable L_ALPHABET = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
immutable R_ALPHABET = "PTLNBQDEOYSFAVZKGJRIHWXUMC";

enum Mode {
    ENCRYPT,
    DECRYPT,
}

string exec(string text, Mode mode, bool showSteps = false) {
    char[] left = L_ALPHABET.dup;
    char[] right = R_ALPHABET.dup;
    char[] eText;
    eText.length = text.length;
    char[26] temp;

    if (showSteps) {
        writeln("======================================================");
        writeln("          left:                     right: ");
        writeln("======================================================");
        writeln(left, ' ', right, "\n");
    }
    foreach (i; 0..text.length) {
        int index;
        if (mode == Mode.ENCRYPT) {
            index = cast(int) right.indexOf(text[i]);
            eText[i] = left[index];
        } else {
            index = cast(int) left.indexOf(text[i]);
            eText[i] = right[index];
        }

        // permute left

        foreach (j; index..26) temp[j - index] = left[j];
        foreach (j; 0..index) temp[26 - index + j] = left[j];
        auto store = temp[1];
        foreach (j; 2..14) temp[j - 1] = temp[j];
        temp[13] = store;
        left = temp.dup;

        // permute right

        foreach (j; index..26) temp[j - index] = right[j];
        foreach (j; 0..index) temp[26 - index + j] = right[j];
        store = temp[0];
        foreach (j; 1..26) temp[j - 1] = temp[j];
        temp[25] = store;
        store = temp[2];
        foreach (j; 3..14) temp[j - 1] = temp[j];
        temp[13] = store;
        right = temp.dup;

        if (showSteps) writeln(left, ' ', right);
    }

    return eText.idup;
}

void main() {
    auto plainText = "WELLDONEISBETTERTHANWELLSAID";
    writeln("L: ", L_ALPHABET);
    writeln("R: ", R_ALPHABET);
    writeln("I: ", plainText);
    auto cipherText = exec(plainText, Mode.ENCRYPT);
    writeln("O: ", cipherText, "\n");
    exec(plainText, Mode.ENCRYPT, true);
    auto plainText2 = exec(cipherText, Mode.DECRYPT);
    writeln("\nD: ", plainText2);
}
