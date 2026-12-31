// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads argv[1] or rsc/input.txt.
void main(string[] args) {
    string input;
    try {
        FileUtils.get_contents(args.length > 1 ? args[1] : "rsc/input.txt", out input);
        var re = new Regex("(\\s)include\\(\"([^\"]+)\"\\)(\\s)");
        string output = re.replace_eval(input, -1, 0, 0, (m, sb) => {
            string name = m.fetch(2);
            string content;
            try {
                FileUtils.get_contents(name, out content);
                sb.append(m.fetch(1) + content + m.fetch(3));
            } catch (FileError y) {
                stderr.printf("Warning: %s\n", y.message);
                sb.append(m.fetch(0));
            }
            return false;
        });
        stdout.printf("%s", output);
    } catch (Error e) {
        stderr.printf("%s\n", e.message);
    }
}
