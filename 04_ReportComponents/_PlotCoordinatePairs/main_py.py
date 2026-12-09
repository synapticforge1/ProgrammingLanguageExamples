# /// script
# requires-python = ">=3.12, <3.14"
# dependencies = [
#     "toga>=0.4.0",
# ]
# ///

import toga
from toga.style import Pack
from toga.style.pack import COLUMN
import math
import json
import os

class DenoPlotterApp(toga.App):
    def startup(self):
        # 1. Generate Data (Logic from main_ts.ts)
        x_data = []
        y_data = []
        for i in range(81):
            t = i * 0.125
            val = round(10 * math.exp(-0.15 * t) * math.cos(t) * 100) / 100
            x_data.append(val)
            y_data.append(round(i * 0.125 * 100) / 100)

        # 2. Prepare HTML (Logic from main_ts.ts)
        # Using absolute path to ensure uv finds it regardless of where it's run
        script_dir = os.path.dirname(os.path.abspath(__file__))
        rsc_path = os.path.join(script_dir, "rsc", "index.html")
        
        try:
            with open(rsc_path, "r", encoding="utf-8") as f:
                html_content = f.read()
            
            final_html = html_content.replace("DATA_X", json.dumps(x_data)).replace("DATA_Y", json.dumps(y_data))
        except FileNotFoundError:
            final_html = f"<html><body><h1>Error</h1><p>Could not find: {rsc_path}</p></body></html>"

        # 3. UI Layout
        main_box = toga.Box(style=Pack(direction=COLUMN))
        
        # In BeeWare, flex=1 makes the widget fill the available space
        self.webview = toga.WebView(style=Pack(flex=1))
        self.webview.set_content("http://localhost", final_html)
        
        main_box.add(self.webview)

        # FIX: Changed self.name to self.formal_name
        self.main_window = toga.MainWindow(title=self.formal_name)
        self.main_window.content = main_box
        self.main_window.show()

def main():
    # The first argument here becomes self.formal_name
    return DenoPlotterApp("Deno Plotter", "org.beeware.denoplotter")

if __name__ == "__main__":
    main().main_loop()