// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript under WASI: no input files and no threads are needed for this task.

// permu: the suffix from num moves to the front, the prefix follows unchanged.
function permu(alp: string, num: i32): string {
  return alp.substring(num) + alp.substring(0, num);
}

function scrambleL(l: string): string {
  return l.charAt(0) + l.substring(2, 14) + l.charAt(1) + l.substring(14);
}

function scrambleR(r: string): string {
  return r.substring(1, 3) + r.substring(4, 15) + r.charAt(3) + r.substring(15) + r.charAt(0);
}

function doChao(msg: string, lalpha: string, ralpha: string, en: i32, show: i32): string {
  let out = "";
  let l = lalpha;
  let r = ralpha;
  if (show == 1) {
    console.log("======================================================");
    console.log("          left:" + "                     " + "right: ");
    console.log("======================================================");
    console.log(l + " " + r + "\n");
  }
  for (let i = 0; i < msg.length; i++) {
    const ch = msg.charAt(i);
    if (en == 1) {
      const n = r.indexOf(ch);
      l = permu(l, n);
      r = permu(r, n);
      out += l.charAt(0);
    } else {
      const n = l.indexOf(ch);
      r = permu(r, n);
      l = permu(l, n);
      out += r.charAt(0);
    }
    l = scrambleL(l);
    r = scrambleR(r);
    if (show == 1) {
      console.log(l + " " + r);
    }
  }
  return out;
}

const lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
const ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
const msg = "WELLDONEISBETTERTHANWELLSAID";
console.log("L: " + lalpha);
console.log("R: " + ralpha);
console.log("I: " + msg);
const cipher = doChao(msg, lalpha, ralpha, 1, 0);
console.log("O: " + cipher + "\n");
doChao(msg, lalpha, ralpha, 1, 1);
console.log("");
console.log("D: " + doChao(cipher, lalpha, ralpha, 0, 0));
