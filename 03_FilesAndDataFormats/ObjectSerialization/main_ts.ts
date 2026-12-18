// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Each class writes its own bytes (tag byte, 32-bit length, name) to work_ts/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
// @ts-ignore
import * as fs from 'node:fs/promises';

class Entity {
    name = "Entity";
    get tag(): number { return 0; }
    printName(): void { console.log(this.name); }
    toBytes(): Uint8Array {
        const nameBytes = new TextEncoder().encode(this.name);
        const out = new Uint8Array(5 + nameBytes.length);
        out[0] = this.tag;
        new DataView(out.buffer).setUint32(1, nameBytes.length, true);
        out.set(nameBytes, 5);
        return out;
    }
}

class Person extends Entity { // Person inherits from Entity
    constructor() { // override constructor
        super();
        this.name = "Cletus";
    }
    get tag(): number { return 1; }
}

// the tag byte decides the class
function readObjects(data: Uint8Array): Entity[] {
    const objects: Entity[] = [];
    const view = new DataView(data.buffer, data.byteOffset, data.byteLength);
    let pos = 0;
    while (pos < data.length) {
        const e = data[pos] === 1 ? new Person() : new Entity();
        const n = view.getUint32(pos + 1, true);
        e.name = new TextDecoder().decode(data.subarray(pos + 5, pos + 5 + n));
        pos += 5 + n;
        objects.push(e);
    }
    return objects;
}

// Windows can briefly hold a deleted file, so removal retries.
async function removeWork(work: string) {
    for (let i = 0; i < 50; i++) {
        try { await fs.rm(work, { recursive: true, force: true }); } catch (_e) { }
        try { await fs.stat(work); } catch (_e) { return; }
        await new Promise((r) => setTimeout(r, 20));
    }
    throw new Error("cannot remove " + work);
}

async function main() {
    const instance1 = new Person();
    instance1.printName();

    const instance2 = new Entity();
    instance2.printName();

    await removeWork("work_ts");
    await fs.mkdir("work_ts", { recursive: true });

    // Serialize
    const a = instance1.toBytes();
    const b = instance2.toBytes();
    const all = new Uint8Array(a.length + b.length);
    all.set(a, 0);
    all.set(b, a.length);
    await fs.writeFile("work_ts/objects.dat", all);
    console.log("Serialized...");

    // Unserialize
    const [i1, i2] = readObjects(new Uint8Array(await fs.readFile("work_ts/objects.dat")));
    console.log("Unserialized...");

    i1.printName();
    i2.printName();
    await removeWork("work_ts");
}

main();
