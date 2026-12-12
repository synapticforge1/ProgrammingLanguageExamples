// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Wheel {
  constructor(public name: string, public values: string) {}
  pos: i32 = 0;
}

function turn(wheels: Wheel[], name: string): string {
  let w: Wheel | null = null;
  for (let i = 0; i < wheels.length; i++) {
    if (wheels[i].name == name) w = wheels[i];
  }
  if (w == null) return "?";
  const c = w.values.charAt(w.pos);
  w.pos = (w.pos + 1) % w.values.length;
  const code = c.charCodeAt(0);
  return code >= 48 && code <= 57 ? c : turn(wheels, c);
}

function show(group: string, wheels: Wheel[]): void {
  console.log("Intersecting Number Wheel group:\n  " + group);
  let line = "";
  for (let i = 0; i < 20; i++) {
    if (i > 0) line += " ";
    line += turn(wheels, wheels[0].name);
  }
  console.log("  Generates:\n    " + line + " ...\n");
}

show("A: 1 2 3", [new Wheel("A", "123")]);
show("A: 1 B 2; B: 3 4", [new Wheel("A", "1B2"), new Wheel("B", "34")]);
show("A: 1 D D; D: 6 7 8", [new Wheel("A", "1DD"), new Wheel("D", "678")]);
show("A: 1 B C; B: 3 4; C: 5 B", [new Wheel("A", "1BC"), new Wheel("B", "34"), new Wheel("C", "5B")]);
