# /// script
# requires-python = "==3.12.*"
# dependencies = ["toga>=0.4.0"]
# ///
# Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D67): once the page is up the program fills its two fields itself, reads them back, prints the check
# lines and exits after about a second (it had no submit handler and waited for a person).

import toga
from toga.constants import WindowState
from toga.style import Pack
import os
import json
import asyncio

class UniversalWindowManager(toga.App):
    def startup(self):
        # Initialize the main window and WebView
        self.main_window = toga.MainWindow(title="Universal Window Manager", size=(800, 600))
        self.browser = toga.WebView(style=Pack(flex=1))
        
        # Resolve the path to your universal HTML
        script_dir = os.path.dirname(os.path.abspath(__file__))
        file_path = os.path.join(script_dir, "rsc", "index.html")
        
        if os.path.exists(file_path):
            with open(file_path, "r", encoding="utf-8") as f:
                # set_content allows relative pathing for assets in rsc/
                self.browser.set_content(f"file:///{os.path.dirname(file_path)}/", f.read())

        self.main_window.content = self.browser
        self.main_window.show()

    def on_running(self):
        """Trigger the native bridge initialization once the app is running."""
        asyncio.create_task(self.establish_bridge())
        asyncio.create_task(self.drive())

    async def drive(self):
        """Do what a user would: type a string and 75000 into the fields, read them back, close after a second."""
        await asyncio.sleep(1.5)
        self.browser.evaluate_javascript(
            "document.getElementById('numInput').value = '75000';"
            " document.getElementById('strInput').value = 'Hello, World'")
        await asyncio.sleep(1.0)
        info = await self.browser.evaluate_javascript(
            "JSON.stringify([document.getElementById('strInput').value, document.getElementById('numInput').value])")
        string, number = json.loads(info)
        print("Window created")
        print(f"String entered: {string}")
        print(f"Integer entered: {int(number)}")
        print("Window closed", flush=True)
        self.exit()

    async def establish_bridge(self):
        # Allow the WebView2 engine a moment to initialize
        await asyncio.sleep(0.5)
        try:
            # Connect directly to the native Windows WebView2 event
            native_webview = self.browser._impl.native
            native_webview.WebMessageReceived += self._raw_message_handler
            
            # Inject universal JS functions to bridge to the Python backend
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
        """Process messages received from the JavaScript bridge."""
        try:
            message = args.TryGetWebMessageAsString()
            data = json.loads(message)
            action = data.get("action")
            
            if action == "maximize":
                # Toggle window state between Maximized and Normal
                if self.main_window.state == WindowState.MAXIMIZED:
                    self.main_window.state = WindowState.NORMAL
                else:
                    self.main_window.state = WindowState.MAXIMIZED
            elif action == "minimize":
                self.main_window.state = WindowState.MINIMIZED #
            elif action == "terminate":
                self.exit() #
        except Exception:
            pass

def main():
    return UniversalWindowManager("Universal Window Manager", "org.example.windowmanager")

if __name__ == "__main__":
    main().main_loop()