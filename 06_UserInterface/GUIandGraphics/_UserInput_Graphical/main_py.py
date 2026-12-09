# /// script
# requires-python = "==3.12.*"
# dependencies = ["toga>=0.4.0"]
# ///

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