// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to close itself after about a second and print the check lines (D67). See ATTRIBUTION.md.
#:property TargetFramework=net10.0-windows
#:property UseWindowsForms=true
#:property EnableWindowsTargeting=true
#:property PublishTrimmed=false
#:property PublishAot=false
using System;
using System.Windows.Forms;

public class Window {
    [STAThread]
    static void Main() {
        Form form = new Form();

        form.Text = "Hello";
        form.Disposed += delegate { Application.Exit(); };

        form.Show();
        Console.WriteLine("Window created: " + form.Text);

        // close the window after about a second, the way a close request would
        var timer = new System.Windows.Forms.Timer { Interval = 1000 };
        timer.Tick += delegate { timer.Stop(); form.Close(); };
        timer.Start();

        Application.Run();
        Console.WriteLine(form.IsDisposed ? "Window closed" : "Window still open");
    }
}
