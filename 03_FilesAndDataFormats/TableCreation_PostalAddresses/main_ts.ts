// @ts-ignore
import * as fs from 'node:fs';
// @ts-ignore
import * as path from 'node:path';
// @ts-ignore
import { Buffer } from 'node:buffer';
// @ts-ignore
import process from 'node:process';

function toFixedLength(str: string, length: number): string {
    return str.padEnd(length, ' ').substring(0, length);
}

class Address {
    static RECORD_LENGTH = 127;
    static nextId = 0;
    public id: number;

    constructor(
        public name: string,
        public street = "",
        public city = "",
        public state = "",
        public zipCode = "",
        autoId = true
    ) {
        if (autoId) {
            Address.nextId += 1;
            this.id = Address.nextId;
        } else {
            this.id = 0;
        }
    }

    static readRecord(filePath: string, id: number): Address {
        const fd = fs.openSync(filePath, 'r');
        const seekPoint = (id - 1) * Address.RECORD_LENGTH;
        const buffer = Buffer.alloc(Address.RECORD_LENGTH);
        
        fs.readSync(fd, buffer, 0, Address.RECORD_LENGTH, seekPoint);
        fs.closeSync(fd);

        const id2 = Number(buffer.readBigUInt64BE(0));
        if (id !== id2) {
            console.error("Database is corrupt: ID mismatch");
            process.exit(1);
        }

        const textLength = buffer.readUInt16BE(8);
        const text = buffer.toString('utf8', 10, 10 + textLength);

        const addr = new Address(
            text.substring(0, 30).trim(),
            text.substring(30, 80).trim(),
            text.substring(80, 105).trim(),
            text.substring(105, 107),
            text.substring(107).trim(),
            false
        );
        addr.id = id;
        return addr;
    }

    writeRecord(filePath: string) {
        const text = toFixedLength(this.name, 30) +
                     toFixedLength(this.street, 50) +
                     toFixedLength(this.city, 25) +
                     toFixedLength(this.state, 2) +
                     toFixedLength(this.zipCode, 10);

        const buffer = Buffer.alloc(Address.RECORD_LENGTH);
        buffer.writeBigUInt64BE(BigInt(this.id), 0);
        buffer.writeUInt16BE(text.length, 8);
        buffer.write(text, 10, 'utf8');

        // Open in r+ mode (read/write, does not truncate)
        const fd = fs.openSync(filePath, 'r+');
        const seekPoint = (this.id - 1) * Address.RECORD_LENGTH;
        fs.writeSync(fd, buffer, 0, Address.RECORD_LENGTH, seekPoint);
        fs.closeSync(fd);
    }

    toString(): string {
        return `Id       : ${this.id}\n` +
               `Name     : ${this.name}\n` +
               `Street   : ${this.street}\n` +
               `City     : ${this.city}\n` +
               `State    : ${this.state}\n` +
               `Zip Code : ${this.zipCode}\n`;
    }
}

// EXECUTION
// @ts-ignore
const dbPath = path.join(import.meta.dirname!, '/rsc/addresses.dat');

// Initialize file if not present
if (!fs.existsSync(dbPath)) fs.writeFileSync(dbPath, "");

const addresses = [
    new Address("FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"),
    new Address("The White House", "1600 Pennsylvania Ave", "Washington", "DC", "20500")
];

addresses.forEach(a => a.writeRecord(dbPath));

for (let i = 2; i > 0; i--) {
    console.log(Address.readRecord(dbPath, i).toString());
}