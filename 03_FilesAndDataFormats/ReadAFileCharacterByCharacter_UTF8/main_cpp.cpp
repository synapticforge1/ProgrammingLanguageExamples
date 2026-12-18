// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: it compared get() with in.eof() (a bool), so the loop never saw the end; it now tests the
// stream, and it reads the continuation bytes of a UTF-8 character together with its lead byte.
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <locale>
#include <string>

using namespace std;
 
int main(void)
{
    /* If your native locale doesn't use UTF-8 encoding 
     * you need to replace the empty string with a
     * locale like "en_US.utf8"
     */
    std::locale::global(std::locale("")); // for C++
    std::cout.imbue(std::locale());
    ifstream in("rsc/input.txt");
 
    char c;
    while (in.get(c)) {
        string ch(1, c);
        while ((in.peek() & 0xC0) == 0x80 && (c & 0x80) != 0) // continuation bytes belong to this character
            ch += (char)in.get();
        cout << ch << '\n';
    }
    in.close();
 
    return EXIT_SUCCESS;
}
