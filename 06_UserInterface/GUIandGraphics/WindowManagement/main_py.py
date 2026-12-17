# /// script
# requires-python = "==3.12.*"
# dependencies = ["toga>=0.4.0"]
# ///
# Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D67): after the bridge is up the program hides, shows, minimizes, restores, maximizes, restores, moves and
# resizes its window through toga, prints each read-back, and exits after about a second (requires-python pinned for uv, D68).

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
        asyncio.create_task(self.drive())

    async def drive(self):
        """Do what a user would with the window buttons and the window manager, printing what toga reads back."""
        w = self.main_window
        tf = lambda b: "true" if b else "false"
        async def pause(cond=lambda: True):
            # give the window system a moment, then wait (at most 3 s) until toga reads back the wanted state
            await asyncio.sleep(0.4)
            for _ in range(30):
                if cond():
                    return
                await asyncio.sleep(0.1)
        await asyncio.sleep(1.5)
        print(f"Window created: {w.title}")

        w.hide()
        await pause(lambda: not w.visible)
        print(f"Window hidden: visible={tf(w.visible)}")

        w.show()
        await pause(lambda: w.visible)
        print(f"Window shown: visible={tf(w.visible)}")

        w.state = WindowState.MINIMIZED
        await pause(lambda: w.state == WindowState.MINIMIZED)
        print(f"Window minimized: minimized={tf(w.state == WindowState.MINIMIZED)}")

        w.state = WindowState.NORMAL
        await pause(lambda: w.state == WindowState.NORMAL)
        print(f"Window restored: minimized={tf(w.state == WindowState.MINIMIZED)} maximized={tf(w.state == WindowState.MAXIMIZED)}")

        w.state = WindowState.MAXIMIZED
        await pause(lambda: w.state == WindowState.MAXIMIZED)
        print(f"Window maximized: maximized={tf(w.state == WindowState.MAXIMIZED)}")

        w.state = WindowState.NORMAL
        await pause(lambda: w.state == WindowState.NORMAL)
        print(f"Window restored: minimized={tf(w.state == WindowState.MINIMIZED)} maximized={tf(w.state == WindowState.MAXIMIZED)}")

        w.position = (100, 80)
        await pause(lambda: (w.position.x, w.position.y) == (100, 80))
        print(f"Window moved: x={w.position.x} y={w.position.y}")

        w.size = (640, 480)
        await pause(lambda: (w.size.width, w.size.height) == (640, 480))
        print(f"Window resized: width={w.size.width} height={w.size.height}", flush=True)

        await asyncio.sleep(1.0)
        self.exit()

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
    print("Window closed: exists=false")
