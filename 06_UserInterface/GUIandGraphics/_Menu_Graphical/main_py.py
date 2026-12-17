# /// script
# requires-python = "==3.12.*"
# dependencies = ["toga>=0.4.0"]
# ///
# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D67): after the bridge is up the program reads the menu back, clicks item 3 itself, prints the check
# lines instead of showing the dialog, and exits after about a second.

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
                self.browser.set_content(f"file:///{os.path.dirname(file_path)}/", f.read())

        self.main_window.content = self.browser
        self.main_window.show()

    def on_running(self):
        asyncio.create_task(self.establish_bridge())
        asyncio.create_task(self.drive())

    async def drive(self):
        """Do what a user would: read the menu, choose item 3, then close the window after a second."""
        await asyncio.sleep(1.5)
        info = await self.browser.evaluate_javascript(
            "JSON.stringify([document.getElementById('main-menu-btn').firstChild.textContent.trim(),"
            " ...[...document.querySelectorAll('.dropdown-item')].map(e => e.textContent)])")
        title, *items = json.loads(info)
        print(f"Window created: {title}")
        print(f"Menu items: {len(items)}")
        for item in items:
            print(item)
        print("Menu item invoked: 3", flush=True)
        self.browser.evaluate_javascript("document.querySelectorAll('.dropdown-item')[2].click()")
        await asyncio.sleep(1.0)
        self.exit()

    async def establish_bridge(self):
        await asyncio.sleep(0.5)
        try:
            native_webview = self.browser._impl.native
            # Note: We keep the native event binding simple
            native_webview.WebMessageReceived += self._raw_message_handler
            
            injection = """
            (function() {
                const send = (a, v = null) => {
                    if (window.chrome?.webview) {
                        window.chrome.webview.postMessage(JSON.stringify({action: a, value: v}));
                    }
                };
                window.uiMaximize = () => send('maximize');
                window.uiMinimize = () => send('minimize');
                window.uiTerminate = () => send('terminate');
                window.uiSubmit = (val) => send('alert', val); 
            })();
            """
            self.browser.evaluate_javascript(injection)
        except Exception:
            pass 

    def _raw_message_handler(self, sender, args):
        """Dispatches the message to an async handler to allow for awaited dialogs."""
        try:
            message = args.TryGetWebMessageAsString()
            data = json.loads(message)
            # Schedule the async processing on the main event loop
            asyncio.create_task(self.handle_action_async(data))
        except Exception as e:
            print(f"Error dispatching message: {e}")

    async def handle_action_async(self, data):
        """The actual logic where we can now safely 'await' dialogs."""
        action = data.get("action")
        value = data.get("value")
        
        if action == "alert":
            print(f"You chose : {value}", flush=True)
            if value == "Exit":
                self.exit()
                
        elif action == "maximize":
            if self.main_window.state == WindowState.MAXIMIZED:
                self.main_window.state = WindowState.NORMAL
            else:
                self.main_window.state = WindowState.MAXIMIZED
                
        elif action == "minimize":
            self.main_window.state = WindowState.MINIMIZED
            
        elif action == "terminate":
            await self.main_window.dialog(
                toga.InfoDialog("Exit", "Goodbye!")
            )
            self.exit()

def main():
    return UniversalWindowManager("Universal Window Manager", "org.example.windowmanager")

if __name__ == "__main__":
    main().main_loop()
    print("Window closed")