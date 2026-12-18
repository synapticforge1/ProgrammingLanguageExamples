// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no classes or serialization library: Person inherits from Entity with `using`, and the objects are written by hand (tag byte, 32-bit length, name) to work_odin/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:os"
import "core:time"

Entity :: struct {
	tag:  u8, // 0 = Entity, 1 = Person
	name: string,
}

// Person inherits from Entity
Person :: struct {
	using entity: Entity,
}

new_entity :: proc() -> Entity {
	return Entity{tag = 0, name = "Entity"}
}

new_person :: proc() -> Person {
	return Person{entity = Entity{tag = 1, name = "Cletus"}}
}

print_name :: proc(e: ^Entity) {
	fmt.println(e.name)
}

// append: tag byte, then 32-bit little-endian length and the name
write_entity :: proc(out: ^[dynamic]u8, e: Entity) {
	n := u32(len(e.name))
	append(out, e.tag, u8(n), u8(n >> 8), u8(n >> 16), u8(n >> 24))
	append(out, ..transmute([]u8)e.name)
}

// Windows can briefly hold a deleted file, so removal retries.
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove("work_odin/objects.dat")
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
}

main :: proc() {
	instance1 := new_person()
	print_name(&instance1)

	instance2 := new_entity()
	print_name(&instance2)

	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		return
	}

	// Serialize
	data: [dynamic]u8
	defer delete(data)
	write_entity(&data, instance1)
	write_entity(&data, instance2)
	if err := os.write_entire_file_from_bytes("work_odin/objects.dat", data[:]); err != nil {
		fmt.println(err)
		return
	}
	fmt.println("Serialized...")

	// Unserialize: the tag byte decides the class
	read, err := os.read_entire_file_from_path("work_odin/objects.dat", context.allocator)
	if err != nil {
		fmt.println(err)
		return
	}
	defer delete(read)
	loaded: [dynamic]Entity
	defer delete(loaded)
	pos := 0
	for pos < len(read) {
		n := int(read[pos + 1]) | int(read[pos + 2]) << 8 | int(read[pos + 3]) << 16 | int(read[pos + 4]) << 24
		append(&loaded, Entity{tag = read[pos], name = string(read[pos + 5:pos + 5 + n])})
		pos += 5 + n
	}
	fmt.println("Unserialized...")

	for &e in loaded {
		print_name(&e)
	}
	remove_work()
}
