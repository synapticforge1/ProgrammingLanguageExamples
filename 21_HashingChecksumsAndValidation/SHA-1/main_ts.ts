// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Written for this collection from the task description (Rosetta Code has no TypeScript solution; uses node:crypto). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { createHash } from "node:crypto";

console.log(createHash("sha1").update("Ars longa, vita brevis", "utf8").digest("hex"));
