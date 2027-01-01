#! rsxtk csrun
---
[dependencies]
wry = "0.58"
tao = "0.38"
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0.157"
---
// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the title is "Hello", the page is read from rsc/index.html (the old "/rsc/index.html" is not a path under the folder), the window closes itself after about one second and the program prints the check lines.
// Changed (D99): tao 0.38 and wry 0.58 (older versions of tao have a known security problem).

use std::fs;
use std::io::Write;
use std::time::{Duration, Instant};
use tao::{
    event::{Event, StartCause, WindowEvent},
    event_loop::{ControlFlow, EventLoop},
    window::WindowBuilder,
};
use wry::WebViewBuilder;

fn main() -> wry::Result<()> {
    let event_loop = EventLoop::new();
    let window = WindowBuilder::new()
        .with_title("Hello")
        .with_inner_size(tao::dpi::LogicalSize::new(800.0, 600.0))
        .build(&event_loop)
        .unwrap();

    let html_content = fs::read_to_string("rsc/index.html").expect("Failed to read index.html");

    let _webview = WebViewBuilder::new()
        .with_html(html_content)
        .build(&window)?;

    println!("Window created: {}", window.title());
    std::io::stdout().flush().unwrap();
    let mut deadline = Instant::now() + Duration::from_secs(1);

    event_loop.run(move |event, _, control_flow| {
        // The second starts when the loop does: building the webview can take longer than that.
        if let Event::NewEvents(StartCause::Init) = event {
            deadline = Instant::now() + Duration::from_secs(1);
        }
        *control_flow = ControlFlow::WaitUntil(deadline);
        match event {
            Event::WindowEvent { event: WindowEvent::CloseRequested, .. } => {
                *control_flow = ControlFlow::Exit;
            }
            Event::LoopDestroyed => {
                println!("Window closed");
                std::io::stdout().flush().unwrap();
            }
            _ => {
                if Instant::now() >= deadline {
                    *control_flow = ControlFlow::Exit;
                }
            }
        }
    });
}
