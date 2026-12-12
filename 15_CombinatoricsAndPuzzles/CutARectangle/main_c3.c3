// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

char[] grid;
int w, h, len;
ulong cnt;

int[4] next;
int[2][4] dir = { { 0, -1 }, { -1, 0 }, { 0, 1 }, { 1, 0 } };

fn void walk(int y, int x)
{
	if (!y || y == h || !x || x == w)
	{
		cnt += 2;
		return;
	}

	int t = y * (w + 1) + x;
	grid[t]++;
	grid[len - t]++;

	for (int i = 0; i < 4; i++)
	{
		if (!grid[t + next[i]])
		{
			walk(y + dir[i][0], x + dir[i][1]);
		}
	}

	grid[t]--;
	grid[len - t]--;
}

fn ulong solve(int hh, int ww, bool recur)
{
	h = hh;
	w = ww;

	if (h & 1)
	{
		int t = w;
		w = h;
		h = t;
	}
	if (h & 1) return 0;
	if (w == 1) return 1;
	if (w == 2) return (ulong)h;
	if (h == 2) return (ulong)w;

	int cy = h / 2;
	int cx = w / 2;

	len = (h + 1) * (w + 1);
	if (grid.len) mem::free(grid.ptr);
	grid = mem::new_array(char, len);
	len--;

	next[0] = -1;
	next[1] = -w - 1;
	next[2] = 1;
	next[3] = w + 1;

	if (recur) cnt = 0;
	for (int x = cx + 1; x < w; x++)
	{
		int t = cy * (w + 1) + x;
		grid[t] = 1;
		grid[len - t] = 1;
		walk(cy - 1, x);
	}
	cnt++;

	if (h == w)
	{
		cnt *= 2;
	}
	else if (!(w & 1) && recur)
	{
		solve(w, h, false);
	}

	return cnt;
}

fn void main()
{
	for (int y = 1; y <= 9; y++)
	{
		for (int x = 1; x <= y; x++)
		{
			if (!(x & 1) || !(y & 1))
			{
				io::printfn("%d x %d: %d", y, x, solve(y, x, true));
			}
		}
	}
}
