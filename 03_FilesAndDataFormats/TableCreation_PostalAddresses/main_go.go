// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (the Rosetta Code Go solution creates a SQLite table and is not used here). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_go/ (D82); removal retries (Windows can briefly hold a deleted file).
package main

import (
	"encoding/binary"
	"fmt"
	"io"
	"os"
	"strings"
	"time"
)

const recordLength = 127 // 8 bytes id, 2 bytes text length, 117 bytes text

type Address struct {
	id                                 uint64
	name, street, city, state, zipCode string
}

func toFixedLength(s string, n int) string {
	return (s + strings.Repeat(" ", n))[:n]
}

// Windows can briefly hold a deleted file, so removal retries.
func removeWork() {
	for i := 0; i < 50; i++ {
		os.RemoveAll("work_go")
		if _, err := os.Stat("work_go"); err != nil {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
	panic("cannot remove work_go")
}

func (a Address) writeRecord(file string) {
	f, err := os.OpenFile(file, os.O_RDWR, 0)
	if err != nil {
		panic(err)
	}
	defer f.Close()
	text := toFixedLength(a.name, 30) + toFixedLength(a.street, 50) + toFixedLength(a.city, 25) +
		a.state + toFixedLength(a.zipCode, 10)
	rec := make([]byte, 10, recordLength)
	binary.BigEndian.PutUint64(rec, a.id)
	binary.BigEndian.PutUint16(rec[8:], uint16(len(text)))
	rec = append(rec, text...)
	f.Seek(int64(a.id-1)*recordLength, 0)
	if _, err := f.Write(rec); err != nil {
		panic(err)
	}
}

func readRecord(file string, id uint64) Address {
	f, err := os.Open(file)
	if err != nil {
		panic(err)
	}
	defer f.Close()
	rec := make([]byte, recordLength)
	f.Seek(int64(id-1)*recordLength, 0)
	if _, err := io.ReadFull(f, rec); err != nil {
		panic(err)
	}
	if binary.BigEndian.Uint64(rec) != id {
		fmt.Println("Database is corrupt")
		os.Exit(1)
	}
	n := int(binary.BigEndian.Uint16(rec[8:]))
	text := string(rec[10 : 10+n])
	return Address{id,
		strings.TrimRight(text[:30], " "),
		strings.TrimRight(text[30:80], " "),
		strings.TrimRight(text[80:105], " "),
		text[105:107],
		strings.TrimRight(text[107:], " ")}
}

func (a Address) String() string {
	return fmt.Sprintf("Id       : %d\nName     : %s\nStreet   : %s\nCity     : %s\nState    : %s\nZip Code : %s\n",
		a.id, a.name, a.street, a.city, a.state, a.zipCode)
}

func main() {
	removeWork()
	if err := os.Mkdir("work_go", 0777); err != nil {
		panic(err)
	}
	file := "work_go/addresses.dat"
	os.WriteFile(file, nil, 0666)
	addresses := []Address{
		{1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"},
		{2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500"},
	}
	// write the address records to the file
	for _, a := range addresses {
		a.writeRecord(file)
	}
	// now read them back in reverse order and print them out
	for i := uint64(2); i >= 1; i-- {
		fmt.Println(readRecord(file, i))
	}
	removeWork()
}
