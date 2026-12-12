// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

const READINGS = 24;
const MAX_FIELDS = 64;

fn bool is_space(char c)
{
	return c == ' ' || c == '\t' || c == '\r' || c == '\n';
}

// Splits a line into whitespace separated fields; returns the field count.
fn usz split_fields(String line, String[] fields)
{
	usz nf = 0;
	usz i = 0;
	while (i < line.len)
	{
		while (i < line.len && is_space(line[i])) i++;
		if (i >= line.len) break;
		usz start = i;
		while (i < line.len && !is_space(line[i])) i++;
		if (nf < fields.len)
		{
			fields[nf] = line[start:i - start];
			nf++;
		}
	}
	return nf;
}

fn int main()
{
	char[]? data = file::load_temp("rsc/readings.txt");
	if (catch data)
	{
		io::printn("Can't open rsc/readings.txt");
		return 1;
	}

	String[MAX_FIELDS] fields;
	int bad_hrs = 0;
	int max_bad_hrs = 0;
	double hrs_tot = 0.0;
	int rdgs_tot = 0;
	String bh_end_date = "";
	String last_date = "";

	foreach (line : ((String)data).tsplit("\n"))
	{
		usz nf = split_fields(line, &fields);
		if (nf == 0) continue;
		String date = fields[0];
		last_date = date;
		if (nf != 49)
		{
			io::printfn("Line:  %s does not have 49 fields and has been ignored", date);
			continue;
		}
		double hrs_sum = 0.0;
		int hrs_cnt = 0;
		for (usz i = 1; i < nf; i += 2)
		{
			int flag = fields[i + 1].to_int()!!;
			if (flag > 0)
			{
				hrs_sum += fields[i].to_double()!!;
				hrs_cnt++;
				if (max_bad_hrs < bad_hrs)
				{
					max_bad_hrs = bad_hrs;
					bh_end_date = date;
				}
				bad_hrs = 0;
			}
			else
			{
				bad_hrs++;
			}
		}
		double avg = hrs_cnt > 0 ? hrs_sum / hrs_cnt : 0.0;
		io::printfn("Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7.3f  Line_avg: %7.3f",
			date, READINGS - hrs_cnt, hrs_cnt, hrs_sum, avg);
		hrs_tot += hrs_sum;
		rdgs_tot += hrs_cnt;
	}

	if (bad_hrs > max_bad_hrs)
	{
		max_bad_hrs = bad_hrs;
		bh_end_date = last_date;
	}
	io::printn("\nFile     = readings.txt");
	io::printfn("Total    = %7.3f", hrs_tot);
	io::printfn("Readings = %d", rdgs_tot);
	io::printfn("Average  = %-7.3f", rdgs_tot > 0 ? hrs_tot / rdgs_tot : 0.0);
	io::printfn("\nMaximum run of %d consecutive false readings", max_bad_hrs);
	io::printfn("ends at line starting with date: %s", bh_end_date);
	return 0;
}
