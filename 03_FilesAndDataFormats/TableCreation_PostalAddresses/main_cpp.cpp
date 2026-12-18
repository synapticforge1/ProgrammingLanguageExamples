// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (street field 50 wide, two records, labelled printing) and to work in work_cpp/ (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
#include <system_error>
#include <thread>
#include <vector>

namespace fs = std::filesystem;

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work() {
	for ( int i = 0; i < 50; i++ ) {
		std::error_code ec;
		fs::remove_all("work_cpp", ec);
		if ( ! fs::exists("work_cpp", ec) ) return;
		std::this_thread::sleep_for(std::chrono::milliseconds(20));
	}
	std::cerr << "cannot remove work_cpp" << std::endl;
	exit(EXIT_FAILURE);
}

class Address {
public:
	Address(const std::string& aName, const std::string& aStreet, const std::string& aCity,
			const std::string& aState, const std::string& aZipCode)
	: name(aName), street(aStreet), city(aCity), state(aState), zipCode(aZipCode) {}

	std::string address_record() {
		std::string record;
		record += fixed_length(name, 30);
		record += fixed_length(street, 50);
		record += fixed_length(city, 15);
		record += fixed_length(state, 5);
		record += fixed_length(zipCode, 10);
		return record;
	}

	static constexpr uint32_t RECORD_LENGTH = 110;

private:
	std::string fixed_length(const std::string& text, const uint64_t& size) {
		return ( text.length() > size ) ? text.substr(0, size) : text + std::string(size - text.length(), ' ');
	}

	std::string name, street, city, state, zipCode;
};

static std::string field(const std::string& record, size_t from, size_t size) {
	std::string s = record.substr(from, size);
	return s.substr(0, s.find_last_not_of(' ') + 1);
}

int main() {
	std::vector<Address> addresses = {
		Address("FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"),
		Address("The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500")
	};

	remove_work();
	fs::create_directory("work_cpp");
	std::fstream file("work_cpp/addresses.dat", std::ios::app | std::ios::in | std::ios::out | std::ios::binary);
	if ( ! file ) {
		std::cerr << "Error. Cannot open file." << std::endl;
		exit(EXIT_FAILURE);
	}

	for ( uint64_t i = 0; i < addresses.size(); ++i ) {
		file.seekp(i * Address::RECORD_LENGTH, std::ios::beg);
		file << addresses[i].address_record();
	}
	file.flush();

	for ( int64_t i = addresses.size() - 1; i >= 0; --i ) {
		file.seekg(i * Address::RECORD_LENGTH, std::ios::beg);
		char ch;
		std::string address;
		while ( address.length() < Address::RECORD_LENGTH ) {
			file.get(ch);
			address += ch;
		}
		std::cout << "Id       : " << i + 1 << "\n";
		std::cout << "Name     : " << field(address, 0, 30) << "\n";
		std::cout << "Street   : " << field(address, 30, 50) << "\n";
		std::cout << "City     : " << field(address, 80, 15) << "\n";
		std::cout << "State    : " << field(address, 95, 5) << "\n";
		std::cout << "Zip Code : " << field(address, 100, 10) << "\n\n";
	}

	file.close();
	remove_work();
}
