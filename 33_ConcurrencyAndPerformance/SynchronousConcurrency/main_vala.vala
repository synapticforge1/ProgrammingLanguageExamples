// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Written for this collection from the task description (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Note (Mac): clang rejects "\u0004" in the C code valac generates, so the character is written "\x04".
const string EOT = "\x04";  // end of transmission

void main() {
    var lines = new AsyncQueue<string>();
    var counts = new AsyncQueue<string>();

    // The printer thread prints each line it receives and sends back the count at EOT.
    var printer = new Thread<int>("printer", () => {
        int count = 0;
        while (true) {
            string line = lines.pop();
            if (line == EOT) {
                counts.push(count.to_string());
                break;
            }
            print("%s\n", line);
            count++;
        }
        return 0;
    });

    string contents;
    try {
        FileUtils.get_contents("rsc/input.txt", out contents);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    foreach (unowned string line in contents.split("\n")) {
        if (line != "") lines.push(line);
    }
    lines.push(EOT);

    string n = counts.pop();
    printer.join();
    print("Printed %s lines.\n", n);
}
