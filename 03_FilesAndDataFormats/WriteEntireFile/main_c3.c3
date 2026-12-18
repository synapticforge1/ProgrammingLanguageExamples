// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_c3/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import std::io, std::io::file, std::io::path, std::thread;

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
fn void remove_work()
{
    for (int i = 0; i < 50; i++)
    {
        (void)file::delete("work_c3/filename.txt");
        (void)path::rmdir("work_c3");
        if (!file::exists("work_c3")) return;
        (void)thread::sleep_ms(20);
    }
    io::printn("cannot remove work_c3");
}

fn int main()
{
    remove_work();
    path::mkdir("work_c3")!!;

    String old_text = "Old content, longer than the new text.";
    file::save("work_c3/filename.txt", old_text)!!;
    io::printfn("wrote filename.txt (%d bytes)", file::get_size("work_c3/filename.txt")!!);

    String new_text = "Sample text.";
    file::save("work_c3/filename.txt", new_text)!!;
    io::printfn("overwrote filename.txt (%d bytes)", file::get_size("work_c3/filename.txt")!!);

    char[] back = file::load_temp("work_c3/filename.txt")!!;
    io::printfn("read back: %s", (String)back);

    remove_work();
    return 0;
}
