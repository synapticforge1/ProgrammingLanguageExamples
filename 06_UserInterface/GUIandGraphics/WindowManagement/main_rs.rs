#! rsxtk csrun
---
[dependencies]
wry = "0.58"
tao = "0.38"
---
// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): after start-up the window is hidden, shown, minimized, restored, maximized, restored, moved and resized, each step printed from a read-back, and it closes itself after a second; title is now "Universal Window Manager" and the HTML path is rsc/index.html (was /rsc/index.html).
// Changed (D99): tao 0.38 and wry 0.58 (older versions of tao have a known security problem).
use std::{fs, sync::Arc, time::{Duration, Instant}};
use tao::{
    dpi::{PhysicalPosition, PhysicalSize},
    event::{Event, StartCause, WindowEvent},
    event_loop::{ControlFlow, EventLoop},
    platform::windows::WindowExtWindows,
    window::WindowBuilder,
};
use wry::WebViewBuilder;

#[link(name = "user32")]
unsafe extern "system" {
    fn IsWindow(hwnd: isize) -> i32;
    fn DestroyWindow(hwnd: isize) -> i32;
}

fn tf(b: bool) -> &'static str {
    if b { "true" } else { "false" }
}

fn main() -> wry::Result<()> {
    let event_loop = EventLoop::new();
    
    // Pure Rust: Window created through tao's safe abstractions
    let window = Arc::new(
        WindowBuilder::new()
            .with_title("Universal Window Manager")
            .with_inner_size(tao::dpi::LogicalSize::new(800.0, 600.0))
            .build(&event_loop)
            .unwrap(),
    );

    let html = fs::read_to_string("rsc/index.html").expect("HTML file missing");

    let script = r#"
        window.uiMaximize = () => window.ipc.postMessage("max");
        window.uiMinimize = () => window.ipc.postMessage("min");
        window.uiTerminate = () => window.ipc.postMessage("quit");
    "#;

    let w = Arc::clone(&window);
    let webview = WebViewBuilder::new()
        .with_initialization_script(script)
        .with_html(html)
        .with_ipc_handler(move |msg| match msg.body().as_str() {
            "max" => w.set_maximized(!w.is_maximized()),
            "min" => w.set_minimized(true),
            "quit" => std::process::exit(0),
            _ => {}
        })
        .build(&window)?; // Safe borrow of the window handle

    // D67: do the window actions for real, print what was read back, close after a second.
    let hwnd = window.hwnd() as isize;
    let mut state = Some((window, webview));
    let mut deadline: Option<Instant> = None;
    event_loop.run(move |event, _, control_flow| {
        *control_flow = match deadline {
            Some(d) => ControlFlow::WaitUntil(d),
            None => ControlFlow::Wait,
        };
        match event {
            Event::NewEvents(StartCause::Init) => {
                let window = &state.as_ref().unwrap().0;
                println!("Window created: {}", window.title());

                window.set_visible(false);
                println!("Window hidden: visible={}", tf(window.is_visible()));

                window.set_visible(true);
                println!("Window shown: visible={}", tf(window.is_visible()));

                window.set_minimized(true);
                println!("Window minimized: minimized={}", tf(window.is_minimized()));

                window.set_minimized(false);
                println!("Window restored: minimized={} maximized={}", tf(window.is_minimized()), tf(window.is_maximized()));

                window.set_maximized(true);
                println!("Window maximized: maximized={}", tf(window.is_maximized()));

                window.set_maximized(false);
                println!("Window restored: minimized={} maximized={}", tf(window.is_minimized()), tf(window.is_maximized()));

                window.set_outer_position(PhysicalPosition::new(100, 80));
                let p = window.outer_position().unwrap();
                println!("Window moved: x={} y={}", p.x, p.y);

                window.set_inner_size(PhysicalSize::new(640, 480));
                let s = window.inner_size();
                println!("Window resized: width={} height={}", s.width, s.height);

                deadline = Some(Instant::now() + Duration::from_secs(1));
                *control_flow = ControlFlow::WaitUntil(deadline.unwrap());
            }
            Event::NewEvents(StartCause::ResumeTimeReached { .. })
            | Event::WindowEvent { event: WindowEvent::CloseRequested, .. } => {
                // Drop the webview and the window, destroy the native window, then ask Windows whether it still exists.
                state.take();
                unsafe { DestroyWindow(hwnd) };
                println!("Window closed: exists={}", tf(unsafe { IsWindow(hwnd) } != 0));
                *control_flow = ControlFlow::Exit;
            }
            _ => {}
        }
    });
}
