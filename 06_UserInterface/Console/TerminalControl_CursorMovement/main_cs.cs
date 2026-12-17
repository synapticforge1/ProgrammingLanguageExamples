// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code's C# solution uses the Console cursor API and sleeps; D65: ANSI codes instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string ESC = "\u001B";
const int MAXX = 80; // fallback screen size (D65)
const int MAXY = 24;

static void Put(string code) => System.Console.Out.Write(ESC + code);

static void MoveLeft() => Put("[1D");
static void MoveRight() => Put("[1C");
static void MoveUp() => Put("[1A");
static void MoveDown() => Put("[1B");
static void MoveLineHome() => Put("[1G");
static void MoveLineEnd() => Put($"[{MAXX}G");
static void MovePageHome() => Put("[H");
static void MovePageEnd() => Put($"[{MAXY};{MAXX}H");

Put("[2J");     // clear the screen first
Put("[10;10H"); // an initial position
MoveLeft();
MoveRight();
MoveUp();
MoveDown();
MoveLineHome();
MoveLineEnd();
MovePageHome();
MovePageEnd();
System.Console.Out.Write("\n");
System.Console.Out.Flush();
