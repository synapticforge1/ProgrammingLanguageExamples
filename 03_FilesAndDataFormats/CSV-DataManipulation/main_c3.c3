// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_c3/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file).
import std::io, std::io::file, std::io::path, std::thread;

// Windows can briefly hold a deleted file, so removal retries.
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete("work_c3/data.csv");
		(void)file::delete("work_c3/data_revised.csv");
		(void)path::rmdir("work_c3");
		if (!file::is_dir("work_c3")) return;
		thread::sleep_ms(20)!!;
	}
	(void)path::rmdir("work_c3");
	if (file::is_dir("work_c3")) unreachable("cannot remove work_c3");
}

// sum of a row of integers; ok is false when a cell is not a number ("NA")
fn long sum_row(char[] line, bool* ok)
{
	long total = 0;
	long cur = 0;
	bool digits = false;
	*ok = true;
	foreach (c : line)
	{
		if (c == ',')
		{
			if (!digits) *ok = false;
			total += cur;
			cur = 0;
			digits = false;
		}
		else if (c >= '0' && c <= '9')
		{
			cur = cur * 10 + (long)(c - '0');
			digits = true;
		}
		else if (c != ' ')
		{
			*ok = false;
		}
	}
	if (!digits) *ok = false;
	return total + cur;
}

fn int main(String[] args)
{
	remove_work();
	path::mkdir("work_c3")!!;
	char[] sample = file::load_temp("rsc/data.csv")!!;
	file::save("work_c3/data.csv", sample)!!;

	char[] data = file::load_temp("work_c3/data.csv")!!;
	DString out;
	defer out.free();
	usz start = 0;
	bool first = true;
	for (usz i = 0; i <= data.len; i++)
	{
		if (i < data.len && data[i] != '\n') continue;
		usz end = i;
		if (end > start && data[end - 1] == '\r') end--;
		if (end > start)
		{
			char[] line = data[start:end - start];
			out.append((String)line);
			out.append(",");
			if (first)
			{
				out.append("SUM");
				first = false;
			}
			else
			{
				bool ok;
				long total = sum_row(line, &ok);
				if (ok) { out.appendf("%d", total); } else { out.append("NA"); }
			}
			out.append("\n");
		}
		start = i + 1;
	}
	file::save("work_c3/data_revised.csv", out.str_view())!!;

	char[] back = file::load_temp("work_c3/data_revised.csv")!!;
	io::print((String)back);
	remove_work();
	return 0;
}
