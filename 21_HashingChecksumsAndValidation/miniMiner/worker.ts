// Original example from this collection (not a Rosetta Code task): miniMiner
// Existing TypeScript version from this collection (written before the 18-language conversion).
import { createHash } from "node:crypto";

// 1. Define the message structure for type safety
interface MineJob {
  text: string;
  difficulty: string;
  startNonce: number;
  stepBy: number;
  limit: number;
}

interface MineResult {
  nonce: number | null;
  hash?: string;
}

// 2. Define a local interface to fix the linter errors
interface WorkerContext {
  onmessage: (e: MessageEvent<MineJob>) => void;
  postMessage: (message: MineResult) => void;
}

// 3. Cast 'self' to our interface to resolve deno-ts(2339)
const worker = self as unknown as WorkerContext;

worker.onmessage = (e: MessageEvent<MineJob>) => {
  const { text, difficulty, startNonce, stepBy, limit } = e.data;
  let nonce = startNonce;

  while (nonce < limit) {
    const input = `${text}${nonce}`;
    
    // Double SHA-256 (Matching main_rs.rs)
    const h1 = createHash("sha256").update(input).digest();
    const hashHex = createHash("sha256").update(h1).digest("hex");

    if (hashHex.startsWith(difficulty)) {
      worker.postMessage({ nonce, hash: hashHex });
      return; 
    }
    nonce += stepBy;
  }
  worker.postMessage({ nonce: null });
};