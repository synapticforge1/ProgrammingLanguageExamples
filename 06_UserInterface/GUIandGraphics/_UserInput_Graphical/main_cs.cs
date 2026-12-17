// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Windows Forms controls (D67); the program fills the fields itself, reads them back and closes the window
// after about one second.
#:property TargetFramework=net10.0-windows
#:property UseWindowsForms=true
#:property EnableWindowsTargeting=true
#:property PublishAot=false

using System;
using System.Diagnostics;
using System.Windows.Forms;

var win = new Form { Text = "Insert values", StartPosition = FormStartPosition.Manual, Left = 100, Top = 100, Width = 360, Height = 180 };
win.Controls.Add(new Label { Text = "Insert a string", Left = 10, Top = 14, Width = 110 });
var entry = new TextBox { Left = 130, Top = 10, Width = 200 };
win.Controls.Add(entry);
win.Controls.Add(new Label { Text = "Insert 75000", Left = 10, Top = 50, Width = 110 });
var spin = new NumericUpDown { Left = 130, Top = 46, Width = 200, Minimum = 0, Maximum = 80000 };
win.Controls.Add(spin);
win.Controls.Add(new Button { Text = "Ok", Left = 130, Top = 86, Width = 80 });
win.Show();
Console.WriteLine("Window created");

// The program fills the controls itself (no human at the keyboard).
entry.Text = "Hello, World";
spin.Value = 75000;

// Keep the window on screen and serviced for about one second.
var clock = Stopwatch.StartNew();
while (clock.ElapsedMilliseconds < 1000) { Application.DoEvents(); System.Threading.Thread.Sleep(10); }

// Read the controls back.
Console.WriteLine($"String entered: {entry.Text}");
Console.WriteLine($"Integer entered: {(int)spin.Value}");

win.Close();
Console.WriteLine("Window closed");
