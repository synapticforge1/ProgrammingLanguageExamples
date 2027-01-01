// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { Buffer } from 'npm:buffer@6.0.3';

const data: string = 'VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=';
const buffer: Buffer = Buffer.from(data, 'base64');
console.log(buffer.toString('utf-8'));
