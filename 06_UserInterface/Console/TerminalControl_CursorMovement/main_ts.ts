// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file held the Ackermann C code (a placeholder); it now does this task.
import process from "node:process";

const ESC = "\x1b";
const MAXX = 80; // fallback screen size (D65)
const MAXY = 24;

let out = "";
const put = (code: string): void => { out += ESC + code; };

const moveLeft = () => put("[1D");
const moveRight = () => put("[1C");
const moveUp = () => put("[1A");
const moveDown = () => put("[1B");
const moveLineHome = () => put("[1G");
const moveLineEnd = () => put(`[${MAXX}G`);
const movePageHome = () => put("[H");
const movePageEnd = () => put(`[${MAXY};${MAXX}H`);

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
