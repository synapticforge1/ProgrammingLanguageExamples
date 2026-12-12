// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); WASI has no threads, so one timer loop sleeps until each wake-up time. Task text: GFDL 1.3. See ATTRIBUTION.md.
import { clock_time_get, poll_oneoff } from "bindings/wasi_snapshot_preview1";

// Monotonic clock (id 1) in nanoseconds.
function nowNs(): u64 {
  const p = memory.data(8);
  clock_time_get(1, 1, p);
  return load<u64>(p);
}

// Sleep for ns nanoseconds with one relative CLOCK subscription to poll_oneoff.
function sleepNs(ns: u64): void {
  const sub = memory.data(48);
  const ev = memory.data(32);
  const cnt = memory.data(8);
  memory.fill(sub, 0, 48);
  store<u64>(sub, 0, 0);        // userdata
  store<u8>(sub, 0, 8);         // tag: eventtype.CLOCK
  store<u32>(sub, 1, 16);       // clock id: monotonic
  store<u64>(sub, ns, 24);      // timeout
  store<u64>(sub, 0, 32);       // precision
  store<u16>(sub, 0, 40);       // flags: relative
  poll_oneoff(sub, ev, 1, cnt);
}

// One wake-up time per value (value*50 ms); a single loop waits for the earliest time not yet reached and prints that value.
function sleepSort(a: i32[]): void {
  const start = nowNs();
  const wake: u64[] = [];
  const done: bool[] = [];
  for (let i = 0; i < a.length; i++) {
    wake.push(start + <u64>a[i] * 50 * 1000000);
    done.push(false);
  }
  const result: i32[] = [];
  for (let k = 0; k < a.length; k++) {
    let next = -1;
    for (let i = 0; i < a.length; i++) {
      if (!done[i] && (next < 0 || wake[i] < wake[next])) next = i;
    }
    const now = nowNs();
    if (wake[next] > now) sleepNs(wake[next] - now);
    done[next] = true;
    result.push(a[next]);
  }
  for (let i = 0; i < a.length; i++) a[i] = result[i];
}

function join(a: i32[]): string {
  let s = "";
  for (let i = 0; i < a.length; i++) {
    if (i > 0) s += " ";
    s += a[i].toString();
  }
  return s;
}

const a: i32[] = [3, 1, 4, 1, 5, 9, 2, 6];
console.log(join(a));
sleepSort(a);
console.log(join(a));
