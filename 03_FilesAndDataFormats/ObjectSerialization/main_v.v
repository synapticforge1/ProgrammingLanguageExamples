// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (Entity and Person), to work in work_v/objects.dat (D82) and to print only the shared lines; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
// Object serialization, in V.
// A small hierarchy built the V way - composition by embedding
// instead of class inheritance: Entity is embedded in Person.
// Each type has a print command. Instances are marshalled to
// objects.dat in a binary form (a type tag, then a length-prefixed
// name - written with encoding.binary), read back, reconstructed and
// printed, proving the round trip preserves type and contents.
import encoding.binary
import os
import time

struct Entity {
	name string
}

struct Person {
	Entity
}

fn (e Entity) print() string {
	return e.name
}

fn (p Person) print() string {
	return p.name
}

struct Writer {
mut:
	buf []u8
}

fn (mut w Writer) tag(b u8) {
	w.buf << b
}

fn (mut w Writer) text(s string) {
	mut len_buf := []u8{len: 4}
	binary.little_endian_put_u32(mut len_buf, u32(s.len))
	w.buf << len_buf
	w.buf << s.bytes()
}

struct Reader {
	buf []u8
mut:
	pos int
}

fn (mut r Reader) tag() u8 {
	b := r.buf[r.pos]
	r.pos++
	return b
}

fn (mut r Reader) text() string {
	len := int(binary.little_endian_u32(r.buf[r.pos..r.pos + 4]))
	r.pos += 4
	s := r.buf[r.pos..r.pos + len].bytestr()
	r.pos += len
	return s
}

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work string) {
	for _ in 0 .. 50 {
		os.rmdir_all(work) or {}
		if !os.exists(work) {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	panic('cannot remove ' + work)
}

fn main() {
	person := Person{
		Entity: Entity{
			name: 'Cletus'
		}
	}
	entity := Entity{
		name: 'Entity'
	}
	println(person.print())
	println(entity.print())

	work := 'work_v'
	remove_work(work)
	os.mkdir_all(work) or { panic(err) }

	mut w := Writer{}
	w.tag(1)
	w.text(person.name)
	w.tag(0)
	w.text(entity.name)
	path := 'work_v/objects.dat'
	os.write_file_array(path, w.buf) or { panic(err) }
	println('Serialized...')
	data := (os.read_file(path) or { panic(err) }).bytes()
	mut r := Reader{
		buf: data[..w.buf.len]
	}
	mut shown := []string{}
	for r.pos < r.buf.len {
		match r.tag() {
			1 {
				p := Person{
					Entity: Entity{
						name: r.text()
					}
				}
				shown << p.print()
			}
			0 {
				e := Entity{
					name: r.text()
				}
				shown << e.print()
			}
			else {
				println('unknown tag')
				break
			}
		}
	}
	println('Unserialized...')
	for line in shown {
		println(line)
	}
	remove_work(work)
}
