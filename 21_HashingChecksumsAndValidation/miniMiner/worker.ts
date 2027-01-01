// Original example from this collection (not a Rosetta Code task): miniMiner
// Existing TypeScript version from this collection (written before the 18-language conversion).
// Changed (D92): Node's standard library replaces Deno's.
import { createHash } from "node:crypto";
import { parentPort, workerData } from "node:worker_threads";

// The message structure, for type safety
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

const port = parentPort!;

function mine(job: MineJob): MineResult {
  const { text, difficulty, startNonce, stepBy, limit } = job;
  let nonce = startNonce;

  while (nonce < limit) {
    const input = `${text}${nonce}`;
    
    // Double SHA-256 (Matching main_rs.rs)
    const h1 = createHash("sha256").update(input).digest();
    const hashHex = createHash("sha256").update(h1).digest("hex");

    if (hashHex.startsWith(difficulty)) {
      return { nonce, hash: hashHex };
    }
    nonce += stepBy;
  }
  return { nonce: null };
}

port.postMessage(mine(workerData));
