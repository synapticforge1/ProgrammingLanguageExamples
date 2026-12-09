// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the shared test data (no Boost: plain string replacement; header row in THEAD, indented output). See ATTRIBUTION.md.
#include <iostream>
#include <sstream>
#include <string>

// replace every occurrence of "from" in text; the order of the replacements is decisive (& first)
static void replaceAll(std::string &text, const std::string &from, const std::string &to) {
   for (std::size_t pos = 0; (pos = text.find(from, pos)) != std::string::npos; pos += to.size())
      text.replace(pos, from.size(), to);
}

static std::string csvToHTML(const std::string &csvtext) {
   std::string text = csvtext;
   replaceAll(text, "&", "&amp;");
   replaceAll(text, "<", "&lt;");
   replaceAll(text, ">", "&gt;");
   std::string out = "<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n";
   std::istringstream lines(text);
   std::string line;
   for (int rownum = 0; std::getline(lines, line); rownum++) {
      const char *tag = rownum == 0 ? "TH" : "TD";
      if (rownum == 1) out += "  </THEAD>\n  <TBODY bgcolor=\"orange\">\n";
      out += "    <TR>\n";
      std::istringstream cells(line);
      std::string cell;
      while (std::getline(cells, cell, ','))
         out += std::string("      <") + tag + ">" + cell + "</" + tag + ">\n";
      out += "    </TR>\n";
   }
   out += "  </TBODY>\n</TABLE>\n";
   return out;
}

int main() {
   std::string text = "Character,Speech\n"
                      "The multitude,The messiah! Show us the messiah!\n"
                      "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
                      "The multitude,Who are you?\n"
                      "Brians mother,I'm his mother; that's who!\n"
                      "The multitude,Behold his mother! Behold his mother!\n";
   std::cout << csvToHTML(text);
   return 0;
}
