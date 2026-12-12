// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module upc;
import std::io;

const String[10] LEFT_DIGITS = {
    "   ## #", "  ##  #", "  #  ##", " #### #", " #   ##",
    " ##   #", " # ####", " ### ##", " ## ###", "   # ##",
};

const String END_SENTINEL = "# #";
const String MID_SENTINEL = " # # ";

// Slice of s at pos with length len, or "" when it runs past the end.
fn String part(String s, usz pos, usz len)
{
    if (pos + len > s.len) return "";
    return s[pos:len];
}

// Digit for a 7-character part, or -1. Right-hand digits are the left-hand ones with spaces and hashes swapped.
fn int lookup(String p, bool right)
{
    if (p.len != 7) return -1;
    for (int i = 0; i < 10; i++)
    {
        bool ok = true;
        for (usz j = 0; j < 7; j++)
        {
            char c = LEFT_DIGITS[i][j];
            if (right) c = c == ' ' ? '#' : ' ';
            if (p[j] != c) ok = false;
        }
        if (ok) return i;
    }
    return -1;
}

// Decodes candidate into out; n is the number of digits read. Returns true when the checksum holds too.
fn bool decode(String candidate, int[12]* out, int* n)
{
    usz pos = 0;
    *n = 0;
    if (part(candidate, pos, END_SENTINEL.len) != END_SENTINEL) return false;
    pos += END_SENTINEL.len;

    for (int i = 0; i < 6; i++)
    {
        int d = lookup(part(candidate, pos, 7), false);
        if (d < 0) return false;
        (*out)[(*n)++] = d;
        pos += 7;
    }

    if (part(candidate, pos, MID_SENTINEL.len) != MID_SENTINEL) return false;
    pos += MID_SENTINEL.len;

    for (int i = 0; i < 6; i++)
    {
        int d = lookup(part(candidate, pos, 7), true);
        if (d < 0) return false;
        (*out)[(*n)++] = d;
        pos += 7;
    }

    if (part(candidate, pos, END_SENTINEL.len) != END_SENTINEL) return false;

    int sum = 0;
    for (int i = 0; i < *n; i++) sum += i % 2 == 0 ? (*out)[i] * 3 : (*out)[i];
    return sum % 10 == 0;
}

fn void print_digits(int[12]* digits)
{
    io::printf("[");
    for (int i = 0; i < 12; i++)
    {
        if (i > 0) io::printf(", ");
        io::printf("%d", (*digits)[i]);
    }
    io::printf("]");
}

fn void decode_upc(String input)
{
    String candidate = input.trim();
    int[12] result;
    int n;
    if (decode(candidate, &result, &n))
    {
        print_digits(&result);
        io::printn();
        return;
    }

    char[256] buf;
    usz len = candidate.len;
    for (usz i = 0; i < len; i++) buf[i] = candidate[len - 1 - i];
    String reversed = (String)buf[:len];
    int[12] result_rev;
    int n_rev;
    if (decode(reversed, &result_rev, &n_rev))
    {
        print_digits(&result_rev);
        io::printn(" Upside down");
        return;
    }
    // the longer partial result decides which message is shown
    int final_n = n >= n_rev ? n : n_rev;
    if (final_n == 12) { io::printn("Invalid checksum"); }
    else { io::printn("Invalid digit(s)"); }
}

fn void main()
{
    String[10] barcodes = {
    "         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       ",
    "        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         ",
    "         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         ",
    "       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        ",
    "         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          ",
    "          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         ",
    "         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        ",
    "        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         ",
    "         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       ",
    "        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         ",
    };

    foreach (barcode : barcodes) decode_upc(barcode);
}
