#! rsxtk csrun
---
[dependencies]
wry = "0.58"
tao = "0.38"
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0.157"
---
// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Existing Rust version from this collection (written before the 18-language conversion; it was main1_rs.rs). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D67): the page fills its two fields itself, waits one second and presses Submit; the ipc handler prints the values and closes the window (it opened an rfd message dialog, so rfd is gone); index.html is read from rsc/ relative to the folder (it was "/rsc/index.html").
// Changed (D99): tao 0.38 and wry 0.58 (older versions of tao have a known security problem).

use serde::Deserialize;
use std::fs;
use tao::{
    event::{Event, WindowEvent},
    event_loop::{ControlFlow, EventLoopBuilder},
    window::WindowBuilder,
};
use wry::WebViewBuilder;

#[derive(Deserialize)]
struct UserInput {
    number: String,
    string: String,
}

fn main() -> wry::Result<()> {
    let event_loop = EventLoopBuilder::<()>::with_user_event().build();
    let proxy = event_loop.create_proxy();
    let window = WindowBuilder::new()
        .with_title("Rust Input Example")
        .with_inner_size(tao::dpi::LogicalSize::new(400.0, 300.0))
        .build(&event_loop)
        .unwrap();

    let html_content = fs::read_to_string("rsc/index.html").expect("Failed to read index.html");

    let initialization_script = r#"
        window.uiSubmit = (n, s) => {
            window.ipc.postMessage(JSON.stringify({
                number: n.toString(),
                string: s
            }));
        };
        // Fill the fields and press Submit after one second (no human at the keyboard).
        window.addEventListener("load", () => {
            document.getElementById("numInput").value = "75000";
            document.getElementById("strInput").value = "Hello, World";
            setTimeout(() => document.getElementById("submitBtn").click(), 1000);
        });
    "#;

    // We wrap the webview in an Option so we can manually drop it later
    let webview = WebViewBuilder::new()
        .with_initialization_script(initialization_script)
        .with_html(html_content)
        .with_ipc_handler(move |msg| {
            let body = msg.body();
            if let Ok(input) = serde_json::from_str::<UserInput>(body) {
                println!("String entered: {}", input.string);
                println!("Integer entered: {}", input.number.parse::<i64>().unwrap_or(0));
                let _ = proxy.send_event(());
            }
        })
        .build(&window)?;

    // Store webview in a mutable Option for the event loop
    let mut webview_container = Some(webview);
    println!("Window created");

    event_loop.run(move |event, _, control_flow| {
        *control_flow = ControlFlow::Wait;

        match event {
            Event::UserEvent(()) | Event::WindowEvent {
                event: WindowEvent::CloseRequested,
                ..
            } => {
                // 1. Explicitly drop the webview first to stop Chromium processes
                webview_container.take();

                // 2. Now it is safe to exit the event loop
                println!("Window closed");
                *control_flow = ControlFlow::Exit;
            }
            _ => (),
        }
    });
}
