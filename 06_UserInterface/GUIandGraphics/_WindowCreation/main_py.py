# /// script
# requires-python = "==3.12.*"
# dependencies = ["toga>=0.4.0"]
# ///
# Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D67): the window title is "Hello"; once the window is up the program reads the title back, prints the check lines,
# and closes the window itself after about a second.

import toga
from toga.constants import WindowState
from toga.style import Pack
import os
import json
import asyncio

class UniversalWindowManager(toga.App):
    def startup(self):
        # Create the main window and a WebView
        self.main_window = toga.MainWindow(title="Hello", size=(800, 600))
        self.browser = toga.WebView(style=Pack(flex=1))
        
        # Load the HTML from the relative path
        script_dir = os.path.dirname(os.path.abspath(__file__))
        file_path = os.path.join(script_dir, "rsc", "index.html")
        
        if os.path.exists(file_path):
            with open(file_path, "r", encoding="utf-8") as f:
                # set_content allows relative pathing for assets in rsc/
                self.browser.set_content(f"file:///{os.path.dirname(file_path)}/", f.read())

        self.main_window.content = self.browser
        self.main_window.show()

    def on_running(self):
        """Initializes the bridge once the app is active."""
        asyncio.create_task(self.establish_bridge())
        asyncio.create_task(self.drive())

    async def drive(self):
        """Read the window title back, then close the window after about a second."""
        print(f"Window created: {self.main_window.title}", flush=True)
        await asyncio.sleep(1.0)
        self.exit()
        print("Window closed", flush=True)

    async def establish_bridge(self):
        # Brief sleep ensures the WebView2 engine is fully initialized
        await asyncio.sleep(0.5)
        try:
            # Connect the native Windows WebView2 event directly for speed and safety
            # This is the "Deep Link" that worked in our previous session
            native_webview = self.browser._impl.native
            native_webview.WebMessageReceived += self._raw_message_handler
            
            # Universal Bridge Injection: Maps JS functions to raw postMessage
            injection = """
            (function() {
                const send = (a) => {
                    if (window.chrome?.webview) {
                        window.chrome.webview.postMessage(JSON.stringify({action: a}));
                    }
                };
                window.uiMaximize = () => send('maximize');
                window.uiMinimize = () => send('minimize');
                window.uiTerminate = () => send('terminate');
            })();
            """
            self.browser.evaluate_javascript(injection)
        except Exception:
            pass 

    def _raw_message_handler(self, sender, args):
        """Internal handler for the native Windows event."""
        try:
            message = args.TryGetWebMessageAsString()
            data = json.loads(message)
            action = data.get("action")
            
            if action == "maximize":
                # Matches the 'toggle' behavior of your Rust/Deno versions
                if self.main_window.state == WindowState.MAXIMIZED:
                    self.main_window.state = WindowState.NORMAL
                else:
                    self.main_window.state = WindowState.MAXIMIZED
            elif action == "minimize":
                self.main_window.state = WindowState.MINIMIZED
            elif action == "terminate":
                self.exit()
        except Exception:
            pass

def main():
    return UniversalWindowManager("Universal Window Manager", "org.example.windowmanager")

if __name__ == "__main__":
    main().main_loop()