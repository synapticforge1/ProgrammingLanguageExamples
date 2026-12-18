// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the file is rsc/rosetta.conf (not an argument), needsPeeling starts true, and main prints the values like main_py.py instead of PrintMembers.
import std.stdio, std.string, std.conv, std.regex, std.algorithm, std.array;

auto reNameValue = ctRegex!(`^(\w+)\s*=?\s*(\S.*)?`);// ctRegex creates regexp parser at compile time

void main() {

    auto cfg = new Config;
    auto f = "rsc/rosetta.conf".File;
    foreach (line; f.byLineCopy.map!(s => s.strip).filter!(s => !s.empty && s[0] != '#' && s[0] != ';')) {// free loop from unnecessary lines
        auto m = matchFirst(line, reNameValue);
        if (m.empty) { writeln(`Wrong config line: ` ~ line); continue; }

        switch(m[1].toUpper) {
        case `FULLNAME`:       cfg.FullName       = m[2]; break;
        case `FAVOURITEFRUIT`: cfg.FavouriteFruit = m[2]; break;
        case `NEEDSPEELING`:   cfg.needsPeeling   = (m[2].toUpper != `FALSE`); break;
        case `SEEDSREMOVED`:   cfg.seedsRemoved   = (m[2].toUpper != `FALSE`); break;
        case `OTHERFAMILY`:    cfg.otherFamily    = split(m[2], regex(`\s*,\s*`)); break;// regex allows to avoid 'strip' step
        default:
            writeln(`Unknown config variable: ` ~ m[1]);
        }
    }
    writeln("Needs Peeling:\n", cfg.needsPeeling, "\n");
    writeln("Full Name:\n", cfg.FullName, "\n");
    writeln("Favorite Fruit:\n", cfg.FavouriteFruit, "\n");
    writeln("Seeds Removed:\n", cfg.seedsRemoved, "\n");
    writeln("Other Family:\n[", cfg.otherFamily.map!(s => "'" ~ s ~ "'").join(", "), "]\n");
}

class Config
{
    string FullName;
    string FavouriteFruit;
    bool needsPeeling = true;
    bool seedsRemoved;
    string[] otherFamily;
}
