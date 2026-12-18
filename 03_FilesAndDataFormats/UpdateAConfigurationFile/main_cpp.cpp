// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the file paths point into work_cpp/ (D82): main copies rsc/config.txt there, the RC code rewrites it in place, main prints it and
// removes work_cpp/ (retries removal: Windows can briefly hold a deleted file).
#include <algorithm>
#include <cstdint>
#include <filesystem>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
#include <system_error>
#include <thread>

class ConfigData {
public:
    std::string favourite_fruit;
    bool needs_peeling;
    bool seeds_removed;
    uint32_t number_bananas;
    uint32_t number_strawberries;
};

std::string to_upper_case(const std::string& text) {
	std::string result = text;
	std::transform(result.begin(), result.end(), result.begin(),
		[](const char& ch) { return std::toupper(ch); });
	return result;
}

void read_config_file(const std::string& read_file, const ConfigData& data) {
	std::ifstream read_stream;
	read_stream.open(read_file);
	const std::string write_file = "work_cpp/temp_config.txt";
	std::ofstream write_stream;
	write_stream.open(write_file);
	if ( ! read_stream.is_open() || ! write_stream.is_open() ) {
		std::cout << "Unable to open files" << std::endl;
	}

	bool done_fruit = false;
	bool done_peeling = false;
	bool done_seeds = false;
	bool done_bananas = false;
	bool done_strawberries = false;
	std::string line;
	while ( std::getline(read_stream, line) ) {
		if ( line.empty() || line[0] == '#' ) {
		   write_stream << line << "\n";
		   continue;
		}

		const std::string words = ( line.substr(0, 2) == "; " ) ?
			to_upper_case(line.substr(2)) : to_upper_case(line);

		if ( words.empty() ) { continue; }
		if ( words.substr(0, 14) == "FAVOURITEFRUIT" ) {
			if ( done_fruit ) { continue; }
			done_fruit = true;
			write_stream << "FAVOURITEFRUIT " << data.favourite_fruit << "\n";
		} else if ( words.substr(0, 12) == "NEEDSPEELING" ) {
            if ( done_peeling ) { continue; }
            done_peeling = true;
            if ( data.needs_peeling ) {
                write_stream << "NEEDSPEELING" << "\n";
            } else {
                write_stream << "; NEEDSPEELING" << "\n";
            }
        } else if ( words.substr(0, 12) == "SEEDSREMOVED" ) {
            if ( done_seeds ) { continue; }
            done_seeds = true;
            if ( data.seeds_removed ) {
                write_stream << "SEEDSREMOVED" << "\n";
            } else {
                write_stream << "; SEEDSREMOVED" << "\n";
            }
        } else if( words.substr(0, 15) == "NUMBEROFBANANAS" ) {
            if ( done_bananas ) { continue; }
            done_bananas = true;
            write_stream << "NUMBEROFBANANAS " << data.number_bananas << "\n";
        } else if( words.substr(0, 20) == "NUMBEROFSTRAWBERRIES" ) {
           if ( done_strawberries ) { continue; }
            done_strawberries = true;
            write_stream << "NUMBEROFSTRAWBERRIES " << data.number_strawberries << "\n";
        }
	}

	// Insert statements if they were absent from the original file "config.txt"
	if ( ! done_fruit ) {
		write_stream << "FAVOURITEFRUIT " + data.favourite_fruit << "\n";
	}

	if ( ! done_peeling ) {
		if ( data.needs_peeling ) {
			write_stream << "NEEDSPEELING" << "\n";
		} else {
			write_stream << "; NEEDSPEELING" << "\n";
		}
	}

	if ( ! done_seeds ) {
		if ( data.seeds_removed ) {
			write_stream << "SEEDSREMOVED" << "\n";
		} else {
			write_stream << "; SEEDSREMOVED" << "\n";
		}
	}

	if ( ! done_bananas ) {
	   write_stream << "NUMBEROFBANANAS "<< data.number_bananas << "\n";
	}

	if ( ! done_strawberries ) {
	   write_stream << "NUMBEROFSTRAWBERRIES " << data.number_strawberries << "\n";
	}

	read_stream.close();
	write_stream.close();

	std::filesystem::remove(read_file);
	std::filesystem::rename(write_file, read_file);
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
void remove_work() {
	for ( int i = 0; i < 50; i++ ) {
		std::error_code ec;
		std::filesystem::remove_all("work_cpp", ec);
		bool there = std::filesystem::exists("work_cpp", ec);
		if ( ! ec && ! there ) { return; }
		std::this_thread::sleep_for(std::chrono::milliseconds(20));
	}
	std::filesystem::remove_all("work_cpp");
}

int main() {
	const std::string read_file = "work_cpp/config.txt";
	remove_work();
	std::filesystem::create_directories("work_cpp");
	std::filesystem::copy_file("rsc/config.txt", read_file);
	ConfigData configData("banana", false, true, 1024, 62000);
	read_config_file(read_file, configData);
	std::ifstream result(read_file);
	std::cout << result.rdbuf();
	result.close();
	remove_work();
}
