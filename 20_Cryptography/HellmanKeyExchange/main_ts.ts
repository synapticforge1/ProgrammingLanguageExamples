// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Existing TypeScript version from this collection (written before the 18-language conversion).
const diffieHellman = () => {
  const p = BigInt(23);
  const g = BigInt(5);

  // Alice
  const aPrivate = BigInt(6);
  const aPublic = (g ** aPrivate) % p;

  // Bob
  const bPrivate = BigInt(15);
  const bPublic = (g ** bPrivate) % p;

  // Shared Secret Calculation
  const aliceSecret = (bPublic ** aPrivate) % p;
  const bobSecret = (aPublic ** bPrivate) % p;

  console.log(`Alice's Secret: ${aliceSecret}`);
  console.log(`Bob's Secret: ${bobSecret}`);
};

(function main() {
    diffieHellman();
})()