// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main(string[] args) {
    if (args.length == 1) {
        string text;
        try {
            FileUtils.get_contents("notes.txt", out text);
            print("%s", text);
        } catch (FileError e) {
            // no notes yet
        }
    } else {
        var sb = new StringBuilder();
        sb.append(new DateTime.now_local().format("%Y-%m-%dT%H:%M:%S"));
        sb.append("\n\t");
        string[] words = {};
        for (int i = 1; i < args.length; i++) words += args[i];
        sb.append(string.joinv(" ", words));
        sb.append("\n");
        try {
            var f = FileStream.open("notes.txt", "a");
            if (f != null) f.puts(sb.str);
        } catch (Error e) {
        }
    }
}
