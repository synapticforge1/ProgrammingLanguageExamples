#! rsxtk csrun
---
[dependencies]
wry = "0.47"
tao = "0.30"
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"
rfd = "0.14"
---

use std::fs;
use tao::{event::{Event, WindowEvent}, event_loop::{ControlFlow, EventLoop}, window::WindowBuilder};
use wry::WebViewBuilder;
use rfd::MessageDialog;

fn main() -> wry::Result<()> {
    let event_loop = EventLoop::new();
    let window = WindowBuilder::new().with_title("M E N U").build(&event_loop).unwrap();
    let html = fs::read_to_string("/rsc/index.html").expect("index.html not found");

    let _webview = WebViewBuilder::new()
        .with_html(html)
        .with_ipc_handler(|msg| {
            let choice = msg.body(); // This matches the 'val' sent via window.ipc.postMessage
            if choice == "Exit" {
                MessageDialog::new().set_description("Goodbye!").show();
                std::process::exit(0);
            } else {
                MessageDialog::new()
                    .set_title("Selection")
                    .set_description(&format!("You chose : {}", choice))
                    .show();
            }
        })
        .build(&window)?;

    event_loop.run(move |event, _, control_flow| {
        *control_flow = ControlFlow::Wait;
        if let Event::WindowEvent { event: WindowEvent::CloseRequested, .. } = event {
            *control_flow = ControlFlow::Exit;
        }
    });
}