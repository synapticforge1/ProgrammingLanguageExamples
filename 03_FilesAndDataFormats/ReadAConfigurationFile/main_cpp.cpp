// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code (its second solution; the first needs Boost): reads rsc/rosetta.conf, skips ';' lines, keeps the yes/no flags as the text the file holds ("false"), and prints like main_py.py.
#include <iostream>
#include <iomanip>
#include <string>
#include <exception>
#include <fstream>
#include <vector>
#include <algorithm>

struct confi {
	std::string fullname;
	std::string favouritefruit;
	std::string needspeeling;
	std::string seedsremoved;
	std::vector<std::string> otherfamily;
};

void read_config(std::ifstream& in, confi& out) {
	in.open("rsc/rosetta.conf");
	std::string str;
	out.needspeeling = "true";
	out.seedsremoved = "false";
	while(!in.eof()) {
		while(getline(in,str)) {
			std::string::size_type begin = str.find_first_not_of(" \f\t\v");
			//Skips blank lines
			if(begin == std::string::npos)
				continue;
			//Skips # and ;
			if(std::string("#;").find(str[begin]) != std::string::npos)
				continue;
			std::string firstWord;
			try {
				firstWord = str.substr(0,str.find(" "));
			}
			catch(std::exception& e) {
				firstWord = str.erase(str.find_first_of(" "),str.find_first_not_of(" "));
			}
			std::transform(firstWord.begin(),firstWord.end(),firstWord.begin(), ::toupper);
			if(firstWord == "FULLNAME")
				out.fullname = str.substr(str.find(" ")+1,str.length());
			if(firstWord == "FAVOURITEFRUIT")
				out.favouritefruit = str.substr(str.find(" ")+1,str.length());
			if(firstWord == "NEEDSPEELING")
				out.needspeeling = str.substr(str.find(" ")+1,str.length());
			if(firstWord == "SEEDSREMOVED")
				out.seedsremoved = str.substr(str.find(" ")+1,str.length());
			if(firstWord == "OTHERFAMILY") {
				size_t found = str.find(",");
				if(found != std::string::npos) {
					out.otherfamily.push_back(str.substr(str.find_first_of(" ")+1,found-str.find_first_of(" ")-1));
					out.otherfamily.push_back(str.substr(found+2,str.length()));
				}
			}
					
		}
	}
	std::cout << "Needs Peeling:\n" << out.needspeeling << "\n\n";
	std::cout << "Full Name:\n" << out.fullname << "\n\n";
	std::cout << "Favorite Fruit:\n" << out.favouritefruit << "\n\n";
	std::cout << "Seeds Removed:\n" << out.seedsremoved << "\n\n";
	std::cout << "Other Family:\n['" << out.otherfamily[0] << "', '" << out.otherfamily[1] << "']\n\n";
}
int main() {
	std::ifstream inp;
	confi outp;
	read_config(inp,outp);
}
