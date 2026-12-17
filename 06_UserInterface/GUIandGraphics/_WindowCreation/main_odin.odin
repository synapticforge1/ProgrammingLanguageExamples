// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (the Rosetta Code Odin solution uses vendor:sdl2, whose SDL2.dll is not found next to the built exe; D67: a real window through the Win32 API with core:sys/windows). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:time"
import win "core:sys/windows"

main :: proc() {
  // STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
  w := win.CreateWindowExW(0, win.L("STATIC"), win.L("Hello"), win.WS_OVERLAPPEDWINDOW | win.WS_VISIBLE,
                           100, 100, 400, 300, nil, nil, nil, nil)
  if w == nil {
    fmt.println("Window not created")
    return
  }
  buf: [64]u16
  n := win.GetWindowTextW(w, &buf[0], 64)
  title, _ := win.utf16_to_utf8(buf[:n])
  fmt.printfln("Window created: %s", title)
  os.flush(os.stdout)

  // keep the window open for about a second, handling its messages
  start := time.now()
  msg: win.MSG
  for time.since(start) < time.Second {
    for win.PeekMessageW(&msg, nil, 0, 0, win.PM_REMOVE) {
      win.TranslateMessage(&msg)
      win.DispatchMessageW(&msg)
    }
    win.Sleep(10)
  }

  win.SendMessageW(w, win.WM_CLOSE, 0, 0)   // the request to close
  fmt.println(win.IsWindow(w) ? "Window still open" : "Window closed")
}
