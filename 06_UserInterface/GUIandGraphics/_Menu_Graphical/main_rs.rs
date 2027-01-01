#! rsxtk csrun
---
[dependencies]
wry = "0.58"
tao = "0.38"
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0.157"
rfd = "0.14"
---
// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the program clicks menu item 3 itself, prints the check lines instead of showing a MessageDialog,
// and closes the window by itself after about a second; the page path is rsc/index.html (relative to the folder).
// Changed (D99): tao 0.38 and wry 0.58 (older versions of tao have a known security problem).

use std::fs;
use std::time::{Duration, Instant};
use tao::{event::{Event, StartCause, WindowEvent}, event_loop::{ControlFlow, EventLoopBuilder}, window::WindowBuilder};
use wry::WebViewBuilder;

fn main() -> wry::Result<()> {
    let event_loop = EventLoopBuilder::<String>::with_user_event().build();
    let proxy = event_loop.create_proxy();
    let window = WindowBuilder::new().with_title("M E N U").build(&event_loop).unwrap();
    let html = fs::read_to_string("rsc/index.html").expect("index.html not found");

    let webview = WebViewBuilder::new()
        .with_html(html)
        .with_ipc_handler(move |msg| {
            let choice = msg.body(); // This matches the 'val' sent via window.ipc.postMessage
            let _ = proxy.send_event(choice.to_string());
        })
        .build(&window)?;
    println!("Window created: M E N U");

    let mut stage = 0;
    event_loop.run(move |event, _, control_flow| {
        *control_flow = ControlFlow::WaitUntil(Instant::now() + Duration::from_millis(500));
        match event {
            Event::NewEvents(StartCause::ResumeTimeReached { .. }) if stage == 0 => {
                stage = 1;
                // read the menu items back from the page
                let _ = webview.evaluate_script_with_callback(
                    "JSON.stringify([...document.querySelectorAll('.dropdown-item')].map(e => e.textContent))",
                    |result| {
                        let items: Vec<String> = serde_json::from_str::<String>(&result)
                            .and_then(|s| serde_json::from_str(&s)).unwrap_or_default();
                        println!("Menu items: {}", items.len());
                        for item in items { println!("{}", item); }
                    },
                );
            }
            Event::NewEvents(StartCause::ResumeTimeReached { .. }) if stage == 1 => {
                stage = 2;
                // choose item 3 as the user would: click it
                println!("Menu item invoked: 3");
                let _ = webview.evaluate_script("document.querySelectorAll('.dropdown-item')[2].click()");
            }
            Event::UserEvent(choice) => {
                println!("You chose : {}", choice);
                stage = 3;
                *control_flow = ControlFlow::WaitUntil(Instant::now() + Duration::from_millis(1000));
            }
            Event::NewEvents(StartCause::ResumeTimeReached { .. }) if stage == 3 => {
                println!("Window closed");
                *control_flow = ControlFlow::Exit;
            }
            Event::WindowEvent { event: WindowEvent::CloseRequested, .. } => *control_flow = ControlFlow::Exit,
            _ => {}
        }
    });
}
