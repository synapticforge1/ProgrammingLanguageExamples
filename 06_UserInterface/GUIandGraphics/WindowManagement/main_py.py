# /// script
# requires-python = ">=3.12,<3.14"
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
        self.main_window = toga.MainWindow(title="Universal Window Manager", size=(800, 600))
        self.browser = toga.WebView(style=Pack(flex=1))
        
        script_dir = os.path.dirname(os.path.abspath(__file__))
        file_path = os.path.join(script_dir, "rsc", "index.html")
        
        if os.path.exists(file_path):
            with open(file_path, "r", encoding="utf-8") as f:
                # Using a local base_url to ensure proper asset loading
                self.browser.set_content(f"file:///{os.path.dirname(file_path)}/", f.read())

        self.main_window.content = self.browser
        self.main_window.show()

    def on_running(self):
        """Sets up the native bridge silently on startup."""
        asyncio.create_task(self.establish_bridge())

    async def establish_bridge(self):
        await asyncio.sleep(0.5)
        try:
            # Connect the native Windows WebView2 event directly
            native_webview = self.browser._impl.native
            native_webview.WebMessageReceived += self._raw_message_handler
            
            # Inject the mapping script silently (no console logs)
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
            pass # Silent failure in production

    def _raw_message_handler(self, sender, args):
        """Internal handler for the native .NET event."""
        try:
            message = args.TryGetWebMessageAsString()
            self.handle_js_message(message)
        except Exception:
            pass

    def handle_js_message(self, message):
        """Executes the window commands based on the JS signal."""
        try:
            data = json.loads(message)
            action = data.get("action")
            
            if action == "maximize":
                if self.main_window.state == WindowState.MAXIMIZED:
                    self.main_window.state = WindowState.NORMAL
                else:
                    self.main_window.state = WindowState.MAXIMIZED
            elif action == "minimize":
                self.main_window.state = WindowState.MINIMIZED
            elif action == "terminate":
                self.exit()
        except (json.JSONDecodeError, AttributeError):
            pass

def main():
    return UniversalWindowManager("Universal Window Manager", "org.example.windowmanager")

if __name__ == "__main__":
    main().main_loop()