// rsa_tool.ts
async function runRsaDemo(inputMessage?: string) {
  console.log("--- RSA Encryption/Decryption Demo (Deno) ---");

  // 1. Generate Key Pair
  console.log("[1] Generating 2048-bit RSA keys...");
  const keyPair = await crypto.subtle.generateKey(
    {
      name: "RSA-OAEP",
      modulusLength: 2048,
      publicExponent: new Uint8Array([1, 0, 1]), // 65537
      hash: "SHA-256",
    },
    true,
    ["encrypt", "decrypt"]
  );

  // 2. Define Message
  const message = inputMessage || "Hello, this is a secret RSA message!";
  const encoder = new TextEncoder();
  const data = encoder.encode(message);
  console.log(`[2] Original Message: ${message}`);

  // 3. Encrypt
  const encryptedData = await crypto.subtle.encrypt(
    { name: "RSA-OAEP" },
    keyPair.publicKey,
    data
  );
  
  const encryptedHex = Array.from(new Uint8Array(encryptedData))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("")
    .slice(0, 60);
  console.log(`[3] Encrypted (Hex): ${encryptedHex}...`);

  // 4. Decrypt
  const decryptedData = await crypto.subtle.decrypt(
    { name: "RSA-OAEP" },
    keyPair.privateKey,
    encryptedData
  );
  
  const decoder = new TextDecoder();
  console.log(`[4] Decrypted Message: ${decoder.decode(decryptedData)}`);
  console.log("---------------------------------------------");
}

const customMsg = Deno.args.join(" ");
runRsaDemo(customMsg || undefined);