// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_vala/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).

void remove_lines (string file_name, int start_line, int num_lines) throws Error {
	assert (file_name != "" && start_line >= 1 && num_lines >= 1);
	if (!FileUtils.test (file_name, FileTest.EXISTS)) {
		print ("%s does not exist\n", Path.get_basename (file_name));
		return;
	}
	string text;
	FileUtils.get_contents (file_name, out text);
	string[] lines = text.split ("\n");
	// a final newline leaves an empty last piece: it is not a line
	bool ends_with_newline = text.has_suffix ("\n");
	int size = lines.length;
	if (ends_with_newline) size--;
	if (start_line > size) {
		print ("The starting line is beyond the length of the file\n");
		return;
	}
	int n = num_lines;
	if (start_line + num_lines - 1 > size) {
		print ("Attempting to remove some lines which are beyond the end of the file\n");
		n = size - start_line + 1;
	}
	var kept = new StringBuilder ();
	int last_kept = -1;
	for (int i = 0; i < size; i++) {
		if (i < start_line - 1 || i >= start_line - 1 + n) last_kept = i;
	}
	for (int i = 0; i < size; i++) {
		if (i < start_line - 1 || i >= start_line - 1 + n) {
			kept.append (lines[i]);
			if (i != last_kept || ends_with_newline) kept.append ("\n");
		}
	}
	FileUtils.set_contents (file_name, kept.str);
}

void print_file (string file_name, string message) throws Error {
	if (!FileUtils.test (file_name, FileTest.EXISTS)) {
		print ("%s does not exist\n", Path.get_basename (file_name));
		return;
	}
	print ("\nContents of %s %s:\n", Path.get_basename (file_name), message);
	string text;
	FileUtils.get_contents (file_name, out text);
	string[] lines = text.split ("\n");
	int size = lines.length;
	if (text.has_suffix ("\n")) size--;
	for (int i = 0; i < size; i++) {
		print ("%s\n", lines[i].strip ());
	}
}

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
void remove_work () {
	for (int i = 0; i < 50; i++) {
		FileUtils.remove ("work_vala/input.txt");
		DirUtils.remove ("work_vala");
		if (!FileUtils.test ("work_vala", FileTest.EXISTS)) return;
		Thread.usleep (20000);
	}
	error ("cannot remove work_vala");
}

void main () {
	try {
		remove_work ();
		DirUtils.create_with_parents ("work_vala", 0755);
		string data;
		FileUtils.get_contents ("rsc/input_original.txt", out data);
		FileUtils.set_contents ("work_vala/input.txt", data);

		print_file ("work_vala/input.txt", "before removal");
		remove_lines ("work_vala/input.txt", 2, 3);
		print_file ("work_vala/input.txt", "after removal of 3 lines starting from the second");
		remove_work ();
	} catch (Error e) {
		print ("error: %s\n", e.message);
	}
}
