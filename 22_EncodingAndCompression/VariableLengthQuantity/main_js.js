// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC test `octets.empty` is always undefined, so it set the continuation flag on every octet; it is now `octets.length === 0`.
const RADIX = 7;
const MASK = 2**RADIX - 1;

const octetify = (n)=> {
	if (n >= 2147483648) {
		throw new RangeError("Variable Length Quantity not supported for numbers >= 2147483648");
	}
	const octets = [];
	for (let i = n; i != 0; i >>>= RADIX) {
		octets.push((((i & MASK) + (octets.length === 0 ? 0 : (MASK + 1)))));
	}
	octets.reverse();
	return octets;
};

const deoctetify = (octets)=>
	octets.reduce((n, octet)=>
		(n << RADIX) + (octet & MASK)
	, 0);

// Printing for the shared output: octets as groups of eight bits joined by '_'.
const octetBits = (b)=> (b & 255).toString(2).padStart(8, "0");

const binString = (n)=> {
	const bits = n.toString(2);
	return bits.padStart(Math.ceil(bits.length / 8) * 8, "0").match(/.{8}/g).join("_");
};

// Most significant group first, continuation flag set on all but the first octet.
const vlqString = (octets)=>
	octets.map((o, i)=> octetBits((o & MASK) | (i > 0 ? 128 : 0))).join("_");

const testNumbers = [ 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff ];

testNumbers.forEach((number)=> {
	const octets = octetify(number);
	const got_back_number = deoctetify(octets);
	console.log(`int: ${String(number).padStart(7)} bin: ${binString(number).padStart(26)} vlq: ${vlqString(octets).padStart(35)} vlq->int: ${String(got_back_number).padStart(7)}`);
});
