// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Adapted from the Rosetta Code C solution (GFDL 1.3), changed for the shared test data: new driver and UTF-8 output, transform order, a few table entries (added Ĳ/Œ ligatures, ʒ -> s as in the task text). See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, wcsncasecmp is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <wchar.h>
#include <wctype.h>
#include <string.h>
#include <locale.h>
#ifdef _WIN32
#define wcsncasecmp _wcsnicmp /* no wcsncasecmp in the Windows C runtime */
#endif

typedef struct wstr {
	wchar_t *s;
	int n, alloc;
} wstr;

#define w_del(w) { free(w->s); free(w); }
#define forchars(i, c, w) for(i = 0, c = w->s[0]; i < w->n && c; c = w->s[++i])
wstr *w_new()
{
	wstr *w = malloc(sizeof(wstr));
	w->alloc = 1;
	w->n = 0;
	w->s = malloc(sizeof(wchar_t));
	w->s[0] = 0;
	return w;
}

void w_append(wstr *w, wchar_t c)
{
	int n = w->n + 1;
	if (n >= w->alloc) {
		w->alloc *= 2;
		w->s = realloc(w->s, w->alloc * sizeof(wchar_t));
	}
	w->s[w->n++] = c;
	w->s[w->n] = 0;
}

wstr *w_make(wchar_t *s)
{
	int i, len = wcslen(s);
	wstr *w = w_new();
	for (i = 0; i < len; i++) w_append(w, s[i]);
	return w;
}

typedef void (*wtrans_func)(wstr *, wstr *);
void w_transform(wstr *in, wtrans_func f)
{
	wstr t, *out = w_new();
	f(in, out);
	t = *in; *in = *out; *out = t;
	w_del(out);
}
#define transfunc(x) void w_##x(wstr *in, wstr *out)

transfunc(nocase) {
	int i;
	wchar_t c;
	forchars(i, c, in) w_append(out, towlower(c));
}

transfunc(despace) {
	int i, gotspace = 0;
	wchar_t c;
	forchars(i, c, in) {
		if (!iswspace(c)) {
			if (gotspace && out->n)
				w_append(out, L' ');
			w_append(out, c);
			gotspace = 0;
		} else	gotspace = 1;
	}
}

static const wchar_t *const tbl_accent[] = { /* copied from Raku code */
	L"Þ", L"TH", L"þ", L"th", L"Ð", L"TH", L"ð", L"th", L"À", L"A",
	L"Á", L"A", L"Â", L"A", L"Ã", L"A", L"Ä", L"A", L"Å", L"A", L"à",
	L"a", L"á", L"a", L"â", L"a", L"ã", L"a", L"ä", L"a", L"å", L"a",
	L"Ç", L"C", L"ç", L"c", L"È", L"E", L"É", L"E", L"Ê", L"E", L"Ë",
	L"E", L"è", L"e", L"é", L"e", L"ê", L"e", L"ë", L"e", L"Ì",
	L"I", L"Í", L"I", L"Î", L"I", L"Ï", L"I", L"ì", L"i", L"í",
	L"i", L"î", L"i", L"ï", L"i", L"Ò", L"O", L"Ó", L"O", L"Ô",
	L"O", L"Õ", L"O", L"Ö", L"O", L"Ø", L"O", L"ò", L"o", L"ó", L"o",
	L"ô", L"o", L"õ", L"o", L"ö", L"o", L"ø", L"o", L"Ñ", L"N", L"ñ", L"n",
	L"Ù", L"U", L"Ú", L"U", L"Û", L"U", L"Ü", L"U", L"ù", L"u", L"ú", L"u",
	L"û", L"u", L"ü", L"u", L"Ý", L"Y", L"ÿ", L"y", L"ý", L"y" };

static const wchar_t *const tbl_ligature[] = {
	L"Æ", L"AE", L"æ", L"ae", L"ß", L"ss",
	L"ﬄ", L"ffl", L"ﬃ", L"ffi", L"ﬁ", L"fi", L"ﬀ", L"ff", L"ﬂ", L"fl",
	L"ſ", L"s", L"ʒ", L"s", L"ﬆ", L"st", /* ... come on ... */
	L"Ĳ", L"IJ", L"ĳ", L"ij", L"Œ", L"OE", L"œ", L"oe",
};

void w_char_repl(wstr *in, wstr *out, const wchar_t *const *tbl, int len)
{
	int i, j, k;
	wchar_t c;
	forchars(i, c, in) {
		for (j = k = 0; j < len; j += 2) {
			if (c != tbl[j][0]) continue;
			for (k = 0; tbl[j + 1][k]; k++)
				w_append(out, tbl[j + 1][k]);
			break;
		}
		if (!k) w_append(out, c);
	}
}

transfunc(noaccent) {
	w_char_repl(in, out, tbl_accent, sizeof(tbl_accent)/sizeof(wchar_t*));
}

transfunc(noligature) {
	w_char_repl(in, out, tbl_ligature, sizeof(tbl_ligature)/sizeof(wchar_t*));
}

static const wchar_t *const tbl_article[] = {
	L"the", L"a", L"of", L"to", L"is", L"it" };
#define N_ARTICLES sizeof(tbl_article)/sizeof(tbl_article[0])
transfunc(noarticle) {
	int i, j, n;
	wchar_t c, c0 = 0;
	forchars(i, c, in) {
		if (!c0 || (iswalnum(c) && !iswalnum(c0))) { /* word boundary */
			for (j = N_ARTICLES - 1; j >= 0; j--) {
				n = wcslen(tbl_article[j]);
				if (wcsncasecmp(in->s + i, tbl_article[j], n))
					continue;
				if (iswalnum(in->s[i + n])) continue;
				i += n;
				break;
			}
			if (j < 0) w_append(out, c);
		} else
			w_append(out, c);
		c0 = c;
	}
}

/* article removal runs before space collapsing so no stray leading space is left (order changed for the shared test data) */
enum { wi_article = 0, wi_case, wi_accent, wi_lig, wi_space, wi_numeric };
#define WS_NOSPACE	(1 << wi_space)
#define WS_NOCASE	(1 << wi_case)
#define WS_ACCENT	(1 << wi_accent)
#define WS_LIGATURE	(1 << wi_lig)
#define WS_NOARTICLE	(1 << wi_article)
#define WS_NUMERIC	(1 << wi_numeric)
const wtrans_func trans_funcs[] = {
	w_noarticle, w_nocase, w_noaccent, w_noligature, w_despace, 0
};
const char *const flagnames[] = {
	"discard common words",
	"case insensitive",
	"disregard accent",
	"decompose ligatures",
	"collapse spaces",
	"numeric",
};

typedef struct { wchar_t* s; wstr *w; } kw_t;
int w_numcmp(const void *a, const void *b)
{
	wchar_t *pa = ((const kw_t*)a)->w->s, *pb = ((const kw_t*)b)->w->s;
	int sa, sb, ea, eb;
	while (*pa && *pb) {
		if (iswdigit(*pa) && iswdigit(*pb)) {
			/* skip leading zeros */
			sa = sb = 0;
			while (pa[sa] == L'0') sa++;
			while (pb[sb] == L'0') sb++;
			/* find end of numbers */
			ea = sa; eb = sb;
			while (iswdigit(pa[ea])) ea++;
			while (iswdigit(pb[eb])) eb++;
			if (eb - sb > ea - sa) return -1;
			if (eb - sb < ea - sa) return 1;
			while (sb < eb) {
				if (pa[sa] > pb[sb]) return 1;
				if (pa[sa] < pb[sb]) return -1;
				sa++; sb++;
			}

			pa += ea; pb += eb;
		}
		else if (iswdigit(*pa)) return 1;
		else if (iswdigit(*pb)) return -1;
		else {
			if (*pa > *pb) return 1;
			if (*pa < *pb) return -1;
			pa++; pb++;
		}
	}
	return (!*pa && !*pb) ? 0 : *pa ?  1 : -1;
}

int w_cmp(const void *a, const void *b)
{
	return wcscmp(((const kw_t*)a)->w->s, ((const kw_t*)b)->w->s);
}

void natural_sort(wchar_t **strings, int len, int flags)
{
	int i, j;
	kw_t *kws = malloc(sizeof(kw_t) * len);

	for (i = 0; i < len; i++) {
		kws[i].s = strings[i];
		kws[i].w = w_make(strings[i]);
		for (j = 0; j < wi_numeric; j++)
			if (flags & (1 << j) && trans_funcs[j])
				w_transform(kws[i].w, trans_funcs[j]);
	}

	qsort(kws, len, sizeof(kw_t), (flags & WS_NUMERIC) ? w_numcmp : w_cmp);
	for (i = 0; i < len; i++) {
		w_del(kws[i].w);
		strings[i] = kws[i].s;
	}
	free(kws);
}


/* the shared test data: the nine lists and the feature flags that select the RC transformations */
static const wchar_t *const list1[] = { L"ignore leading spaces: 2-2", L" ignore leading spaces: 2-1", L"  ignore leading spaces: 2+0", L"   ignore leading spaces: 2+1" };
static const wchar_t *const list2[] = { L"ignore m.a.s spaces: 2-2", L"ignore m.a.s  spaces: 2-1", L"ignore m.a.s   spaces: 2+0", L"ignore m.a.s    spaces: 2+1" };
static const wchar_t *const list3[] = { L"Equiv. spaces: 3-3", L"Equiv.\rspaces: 3-2", L"Equiv.\fspaces: 3-1", L"Equiv.\vspaces: 3+0", L"Equiv.\nspaces: 3+1", L"Equiv.\tspaces: 3+2" };
static const wchar_t *const list4[] = { L"cASE INDEPENENT: 3-2", L"caSE INDEPENENT: 3-1", L"casE INDEPENENT: 3+0", L"case INDEPENENT: 3+1" };
static const wchar_t *const list5[] = { L"foo100bar99baz0.txt", L"foo100bar10baz0.txt", L"foo1000bar99baz10.txt", L"foo1000bar99baz9.txt" };
static const wchar_t *const list6[] = { L"The Wind in the Willows", L"The 40th step more", L"The 39 steps", L"Wanda" };
static const wchar_t *const list7[] = { L"Equiv. ý accents: 2-2", L"Equiv. Ý accents: 2-1", L"Equiv. y accents: 2+0", L"Equiv. Y accents: 2+1" };
static const wchar_t *const list8[] = { L"Ĳ ligatured ij", L"no ligature" };
static const wchar_t *const list9[] = { L"Start with an ʒ: 2-2", L"Start with an ſ: 2-1", L"Start with an ß: 2+0", L"Start with an s: 2+1" };

/* write one wide string, UTF-8 encoded, in quotes; display = show whitespace controls as escapes */
static void put_quoted(const wchar_t *s, int display)
{
	putchar('\'');
	for (; *s; s++) {
		unsigned c = (unsigned)*s;
		if (display && c >= 9 && c <= 13) {
			switch (c) {
			case 9:  fputs("\\t", stdout); break;
			case 10: fputs("\\n", stdout); break;
			case 11: fputs("\\u000b", stdout); break;
			case 12: fputs("\\u000c", stdout); break;
			default: fputs("\\r", stdout); break;
			}
		} else if (c < 0x80) putchar(c);
		else if (c < 0x800) { putchar(0xC0 | (c >> 6)); putchar(0x80 | (c & 0x3F)); }
		else { putchar(0xE0 | (c >> 12)); putchar(0x80 | ((c >> 6) & 0x3F)); putchar(0x80 | (c & 0x3F)); }
	}
	fputs("'\n", stdout);
}

static void test_sort(const wchar_t *const *list, int n, int flags, int display, int first)
{
	int i;
	const wchar_t *str[8];
	memcpy(str, list, n * sizeof(*list));

	if (!first) printf("\n");
	natural_sort((wchar_t **)str, n, flags);
	for (i = 0; i < n; i++) put_quoted(str[i], display);
}

int main()
{
	setlocale(LC_CTYPE, "");

	printf("The 9 string lists, sorted 'naturally':\n\n");
	test_sort(list1, 4, WS_NOSPACE, 0, 1);
	test_sort(list2, 4, WS_NOSPACE, 0, 0);
	test_sort(list3, 6, WS_NOSPACE, 1, 0);
	test_sort(list4, 4, WS_NOCASE, 0, 0);
	test_sort(list5, 4, WS_NUMERIC, 0, 0);
	test_sort(list6, 4, WS_NOARTICLE|WS_NOSPACE, 0, 0);
	test_sort(list7, 4, WS_NOCASE|WS_ACCENT, 0, 0);
	test_sort(list8, 2, WS_LIGATURE, 0, 0);
	test_sort(list9, 4, WS_LIGATURE, 0, 0);

	return 0;
}
