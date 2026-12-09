#! deno run
import { Buffer } from 'npm:buffer';

const data: string = 'VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=';
const buffer: Buffer = Buffer.from(data, 'base64');
console.log(buffer.toString('utf-8'));


