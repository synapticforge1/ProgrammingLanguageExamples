#! rsxtk csrun
---
[dependencies]
wry = "0.47"
tao = "0.30"
---
use std::{fs, sync::Arc};
use tao::{
    event::{Event, WindowEvent},
    event_loop::{ControlFlow, EventLoop},
    window::WindowBuilder,
};
use wry::WebViewBuilder;

fn main() -> wry::Result<()> {
    let event_loop = EventLoop::new();
    
    // Pure Rust: Window created through tao's safe abstractions
    let window = Arc::new(
        WindowBuilder::new()
            .with_title("Universal Window Manager - Rust")
            .with_inner_size(tao::dpi::LogicalSize::new(800.0, 600.0))
            .build(&event_loop)
            .unwrap(),
    );

    let html = fs::read_to_string("/rsc/index.html").expect("HTML file missing");

    let script = r#"
        window.uiMaximize = () => window.ipc.postMessage("max");
        window.uiMinimize = () => window.ipc.postMessage("min");
        window.uiTerminate = () => window.ipc.postMessage("quit");
    "#;

    let w = Arc::clone(&window);
    let _webview = WebViewBuilder::new()
        .with_initialization_script(script)
        .with_html(html)
        .with_ipc_handler(move |msg| match msg.body().as_str() {
            "max" => w.set_maximized(!w.is_maximized()),
            "min" => w.set_minimized(true),
            "quit" => std::process::exit(0),
            _ => {}
        })
        .build(&window)?; // Safe borrow of the window handle

    event_loop.run(move |event, _, control_flow| {
        *control_flow = ControlFlow::Wait;
        if let Event::WindowEvent { event: WindowEvent::CloseRequested, .. } = event {
            *control_flow = ControlFlow::Exit;
        }
    });
}