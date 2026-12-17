// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const ESC = "\x1b";
const MAXX: i32 = 80; // fallback screen size (D65)
const MAXY: i32 = 24;

let out = "";
function put(code: string): void {
  out += ESC + code;
}

function moveLeft(): void { put("[1D"); }
function moveRight(): void { put("[1C"); }
function moveUp(): void { put("[1A"); }
function moveDown(): void { put("[1B"); }
function moveLineHome(): void { put("[1G"); }
function moveLineEnd(): void { put("[" + MAXX.toString() + "G"); }
function movePageHome(): void { put("[H"); }
function movePageEnd(): void { put("[" + MAXY.toString() + ";" + MAXX.toString() + "H"); }

put("[2J"); // clear the screen first
put("[10;10H"); // an initial position
moveLeft();
moveRight();
moveUp();
moveDown();
moveLineHome();
moveLineEnd();
movePageHome();
movePageEnd();
out += "\n";
process.stdout.write(out);
