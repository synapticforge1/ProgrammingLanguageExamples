// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not. It runs inside WSL, with stdin and stdout passed through.
bool query(uint8[] data, ref int length) {
    string message = "Here am I";
    if (length < message.length) {
        return false;
    }
    for (int i = 0; i < message.length; i++) {
        data[i] = (uint8) message[i];
    }
    length = message.length;
    return true;
}

void main() {
    string? line = stdin.read_line();
    if (line == null || line.strip() == "") {
        return;
    }
    int size = int.parse(line.strip());
    uint8[] data = new uint8[size < 16 ? 16 : size];
    if (query(data, ref size)) {
        print("%s\n", (string) data[0:size]);
    }
}
