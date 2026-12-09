#! rsxtk csrun
---
[dependencies]
wry = "0.47"
tao = "0.30"
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"
rfd = "0.14"
---

use serde::Deserialize;
use std::fs;
use tao::{
    event::{Event, WindowEvent},
    event_loop::{ControlFlow, EventLoop},
    window::WindowBuilder,
};
use wry::WebViewBuilder;
use rfd::MessageDialog;

#[derive(Deserialize)]
struct UserInput {
    number: String,
    string: String,
}

fn main() -> wry::Result<()> {
    let event_loop = EventLoop::new();
    let window = WindowBuilder::new()
        .with_title("Rust Input Example")
        .with_inner_size(tao::dpi::LogicalSize::new(400.0, 300.0))
        .build(&event_loop)
        .unwrap();

    let html_content = fs::read_to_string("/rsc/index.html").expect("Failed to read index.html");

    let initialization_script = r#"
        window.uiSubmit = (n, s) => {
            window.ipc.postMessage(JSON.stringify({
                number: n.toString(),
                string: s
            }));
        };
    "#;

    // We wrap the webview in an Option so we can manually drop it later
    let webview = WebViewBuilder::new()
        .with_initialization_script(initialization_script)
        .with_html(html_content)
        .with_ipc_handler(move |msg| {
            let body = msg.body();
            if let Ok(input) = serde_json::from_str::<UserInput>(body) {
                MessageDialog::new()
                    .set_title("Results")
                    .set_description(&format!("Your input:\n {} {}", input.number, input.string))
                    .show();
            }
        })
        .build(&window)?;

    // Store webview in a mutable Option for the event loop
    let mut webview_container = Some(webview);

    event_loop.run(move |event, _, control_flow| {
        *control_flow = ControlFlow::Wait;

        match event {
            Event::WindowEvent {
                event: WindowEvent::CloseRequested,
                ..
            } => {
                // 1. Explicitly drop the webview first to stop Chromium processes
                webview_container.take(); 
                
                // 2. Now it is safe to exit the event loop
                *control_flow = ControlFlow::Exit;
            }
            _ => (),
        }
    });
}