// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (console output instead of an HTML page). See ATTRIBUTION.md.
const L_ALPHABET = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
const R_ALPHABET = "PTLNBQDEOYSFAVZKGJRIHWXUMC";

const ENCRYPT = 0;
const DECRYPT = 1;

function setCharAt(str, index, chr) {
    if (index > str.length - 1) return str;
    return str.substr(0, index) + chr + str.substr(index + 1);
}

function chao(text, mode, show_steps) {
    var left = L_ALPHABET;
    var right = R_ALPHABET;
    var out = text;
    var temp = "01234567890123456789012345";
    var i = 0;
    var index, j, store;

    if (show_steps) {
        console.log("======================================================");
        console.log("          left:                     right: ");
        console.log("======================================================");
        console.log(left + " " + right + "\n");
    }
    while (i < text.length) {
        if (mode == ENCRYPT) {
            index = right.indexOf(text[i]);
            out = setCharAt(out, i, left[index]);
        } else {
            index = left.indexOf(text[i]);
            out = setCharAt(out, i, right[index]);
        }

        //permute left
        j = index;
        while (j < 26) {
            temp = setCharAt(temp, j - index, left[j])
            j += 1;
        }
        j = 0;
        while (j < index) {
            temp = setCharAt(temp, 26 - index + j, left[j]);
            j += 1;
        }
        store = temp[1];
        j = 2;
        while (j < 14) {
            temp = setCharAt(temp, j - 1, temp[j]);
            j += 1;
        }
        temp = setCharAt(temp, 13, store);
        left = temp;

        //permute right
        j = index;
        while (j < 26) {
            temp = setCharAt(temp, j - index, right[j]);
            j += 1;
        }
        j = 0;
        while (j < index) {
            temp = setCharAt(temp, 26 - index + j, right[j]);
            j += 1;
        }
        store = temp[0];
        j = 1;
        while (j < 26) {
            temp = setCharAt(temp, j - 1, temp[j]);
            j += 1;
        }
        temp = setCharAt(temp, 25, store);
        store = temp[2];
        j = 3;
        while (j < 14) {
            temp = setCharAt(temp, j - 1, temp[j]);
            j += 1;
        }
        temp = setCharAt(temp, 13, store);
        right = temp;

        if (show_steps) {
            console.log(left + " " + right);
        }
        i += 1;
    }

    return out;
}

function main() {
    const plain_text = "WELLDONEISBETTERTHANWELLSAID";

    console.log("L: " + L_ALPHABET);
    console.log("R: " + R_ALPHABET);
    console.log("I: " + plain_text);
    var cipher_text = chao(plain_text, ENCRYPT, false);
    console.log("O: " + cipher_text + "\n");
    chao(plain_text, ENCRYPT, true);
    var decipher_text = chao(cipher_text, DECRYPT, false);
    console.log("\nD: " + decipher_text);
}

main();
