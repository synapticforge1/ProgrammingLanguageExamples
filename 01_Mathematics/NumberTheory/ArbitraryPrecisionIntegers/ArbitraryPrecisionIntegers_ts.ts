#! deno run
const y: bigint = BigInt(5) ** BigInt(4) ** BigInt(3) ** BigInt(2);
const yStr: string = y.toString();
console.log(`5**4**3**2 = ${yStr.substring(0, 20)}...${yStr.substring(yStr.length - 20)} and has ${yStr.length} digits`);


