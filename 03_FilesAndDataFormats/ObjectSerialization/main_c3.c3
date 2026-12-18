// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no classes or serialization library: Person inherits from Entity through an inline struct member, and the objects are written by hand (tag byte, 32-bit length, name) to work_c3/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
module rosettacode;

import std::io, std::os, std::io::file, std::io::path, std::thread;

struct Entity
{
	char tag;       // 0 = Entity, 1 = Person
	String name;
}

struct Person
{
	inline Entity base;   // Person inherits from Entity
}

fn Entity new_entity() => { .tag = 0, .name = "Entity" };

fn Person new_person() => { .base = { .tag = 1, .name = "Cletus" } };

fn void Entity.print_name(&self)
{
	io::printn(self.name);
}

// write: tag byte, then 32-bit little-endian length and the name; returns the new position
fn usz Entity.write(&self, char[] out, usz pos)
{
	uint n = (uint)self.name.len;
	out[pos] = self.tag;
	out[pos + 1] = (char)(n & 255);
	out[pos + 2] = (char)((n >> 8) & 255);
	out[pos + 3] = (char)((n >> 16) & 255);
	out[pos + 4] = (char)((n >> 24) & 255);
	foreach (i, c : self.name) out[pos + 5 + (usz)i] = c;
	return pos + 5 + self.name.len;
}

// Windows can briefly hold a deleted file, so removal retries.
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete("work_c3/objects.dat");
		(void)path::rmdir("work_c3");
		if (!file::is_dir("work_c3")) return;
		thread::sleep_ms(20);
	}
}

fn int main(String[] args)
{
	Person instance1 = new_person();
	instance1.print_name();

	Entity instance2 = new_entity();
	instance2.print_name();

	remove_work();
	if (catch err = path::mkdir("work_c3", true))
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}

	// Serialize
	char[256] buffer;
	usz pos = instance1.write(&buffer, 0);
	pos = instance2.write(&buffer, pos);
	if (catch err = file::save("work_c3/objects.dat", buffer[:pos]))
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	io::printn("Serialized...");

	// Unserialize: the tag byte decides the class
	char[]? data = file::load_temp("work_c3/objects.dat");
	if (catch err = data)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	Entity[2] loaded;
	usz count = 0;
	usz at = 0;
	while (at < data.len && count < 2)
	{
		usz n = (usz)data[at + 1] | (usz)data[at + 2] << 8 | (usz)data[at + 3] << 16 | (usz)data[at + 4] << 24;
		loaded[count] = { .tag = data[at], .name = (String)data[at + 5 : n] };
		at += 5 + n;
		count++;
	}
	io::printn("Unserialized...");

	foreach (&e : loaded[:count]) e.print_name();
	remove_work();
	return 0;
}
