// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;
import std::time;

const int REPS = 10000;

long sink;

fn void nothing() {}

fn int identity(int x) { return x; }

// qsort of the list l into a new list, as in main_py.py
fn int[] qsort_list(int[] l)
{
	if (l.len <= 1) return l;
	int[] lt = mem::new_array(int, l.len);
	int[] ge = mem::new_array(int, l.len);
	int nl = 0;
	int ng = 0;
	for (int i = 1; i < l.len; i++)
	{
		if (l[i] < l[0])
		{
			lt[nl++] = l[i];
		}
		else
		{
			ge[ng++] = l[i];
		}
	}
	int[] a = qsort_list(lt[:nl]);
	int[] b = qsort_list(ge[:ng]);
	int[] out = mem::new_array(int, l.len);
	for (int i = 0; i < nl; i++) out[i] = a[i];
	out[nl] = l[0];
	for (int i = 0; i < ng; i++) out[nl + 1 + i] = b[i];
	return out;
}

fn int[] range_n(int n)
{
	int[] v = mem::new_array(int, n);
	for (int i = 0; i < n; i++) v[i] = i;
	return v;
}

alias Action = fn void(int);

// the timed actions, all taking one int so time_it can call any of them
fn void act_nothing(int arg) { nothing(); }
fn void act_identity(int arg) { sink += identity(arg); }
fn void act_pow(int arg) { sink += (long)math::pow(2.0, (double)arg); }
fn void act_qsort(int n) { sink += qsort_list(range_n(n)).len; }

// microseconds per call of action(arg)
fn double time_it(Action action, int arg)
{
	Clock t0 = clock::now();
	for (int r = 0; r < REPS; r++) action(arg);
	NanoDuration el = t0.to_now();
	return (double)el / 1000.0 / REPS;
}

fn void report(String label, Action action, int arg)
{
	io::eprintfn("%s takes %f microseconds per call", label, time_it(action, arg));
}

fn void print_list(int[] v)
{
	io::print("[");
	foreach (i, x : v)
	{
		if (i > 0) io::print(", ");
		io::printf("%d", x);
	}
	io::print("]");
}

fn void main()
{
	io::printn("nothing() -> none");
	report("nothing()", &act_nothing, 0);
	io::printfn("identity(1) -> %d", identity(1));
	report("identity(1)", &act_identity, 1);
	io::printfn("pow(2, 30) -> %d", (long)math::pow(2.0, 30.0));
	report("pow(2, 30)", &act_pow, 30);
	for (int n = 0; n < 10; n++)
	{
		io::printf("qsort(range(%d)) -> ", n);
		print_list(qsort_list(range_n(n)));
		io::printn("");
		report(string::tformat("qsort(range(%d))", n), &act_qsort, n);
	}
}
