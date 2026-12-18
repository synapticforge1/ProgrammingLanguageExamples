// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_odin/ (D82); removal retries (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

RECORD_LENGTH :: 127 // 8 bytes id, 2 bytes text length, 117 bytes text
FILE_NAME :: "work_odin/addresses.dat"

Address :: struct {
	id:       u64,
	name:     string,
	street:   string,
	city:     string,
	state:    string,
	zip_code: string,
}

// Windows can briefly hold a deleted file, so removal retries.
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove(FILE_NAME)
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
	fmt.eprintln("cannot remove work_odin")
	os.exit(1)
}

// copy s into dst padded with spaces
to_fixed_length :: proc(dst: []byte, s: string) {
	for i in 0 ..< len(dst) {
		dst[i] = i < len(s) ? s[i] : ' '
	}
}

write_record :: proc(a: Address) {
	rec: [RECORD_LENGTH]byte
	for i in 0 ..< 8 {
		rec[i] = byte(a.id >> uint(56 - 8 * i))
	}
	rec[8] = 0
	rec[9] = 117
	to_fixed_length(rec[10:40], a.name)
	to_fixed_length(rec[40:90], a.street)
	to_fixed_length(rec[90:115], a.city)
	to_fixed_length(rec[115:117], a.state)
	to_fixed_length(rec[117:127], a.zip_code)
	f, err := os.open(FILE_NAME, {.Read, .Write})
	if err != nil {
		fmt.eprintln(err)
		os.exit(1)
	}
	os.write_at(f, rec[:], i64(a.id - 1) * RECORD_LENGTH)
	os.close(f)
}

trim_end :: proc(b: []byte) -> string {
	return strings.trim_right(string(b), " ")
}

read_record :: proc(id: u64) {
	rec: [RECORD_LENGTH]byte
	f, err := os.open(FILE_NAME)
	if err != nil {
		fmt.eprintln(err)
		os.exit(1)
	}
	os.read_at(f, rec[:], i64(id - 1) * RECORD_LENGTH)
	os.close(f)
	id2: u64 = 0
	for i in 0 ..< 8 {
		id2 = (id2 << 8) | u64(rec[i])
	}
	if id != id2 {
		fmt.println("Database is corrupt")
		os.exit(1)
	}
	text := rec[10:127]
	fmt.printf("Id       : %d\nName     : %s\nStreet   : %s\nCity     : %s\nState    : %s\nZip Code : %s\n\n",
		id, trim_end(text[0:30]), trim_end(text[30:80]), trim_end(text[80:105]), string(text[105:107]), trim_end(text[107:]))
}

main :: proc() {
	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		return
	}
	if err := os.write_entire_file_from_bytes(FILE_NAME, nil); err != nil {
		fmt.println(err)
		return
	}
	addresses := [2]Address {
		{1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"},
		{2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500"},
	}
	// write the address records to the file
	for a in addresses {
		write_record(a)
	}
	// now read them back in reverse order and print them out
	for i := u64(2); i >= 1; i -= 1 {
		read_record(i)
	}
	remove_work()
}
