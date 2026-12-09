#! rsxtk csrun
---
[dependencies]
wry = "0.24"
serde_json = "1.0"
---

use wry::{
    application::{
        event::{Event, StartCause, WindowEvent},
        event_loop::{ControlFlow, EventLoop},
        window::WindowBuilder,
    },
    webview::WebViewBuilder,
};

fn main() {
    println!("Starting application (wry)...");

    // 1. Generate Data
    let mut x_data = Vec::new();
    let mut y_data = Vec::new();
    for i in 0..81 {
        let t = i as f64 * 0.125;
        let val = (10.0 * (-0.15 * t).exp() * t.cos() * 100.0).round() / 100.0;
        x_data.push(val);
        y_data.push((i as f64 * 0.125 * 100.0).round() / 100.0);
    }

    // 2. Prepare HTML
    let x_json = serde_json::to_string(&x_data).unwrap();
    let y_json = serde_json::to_string(&y_data).unwrap();
    let html_template = include_str!("rsc/index.html");
    let final_html = html_template
        .replace("DATA_X", &x_json)
        .replace("DATA_Y", &y_json);

    // 3. Setup Window and WebView
    let event_loop = EventLoop::new();
    let window = WindowBuilder::new()
        .with_title("Rust Plotter (wry)")
        .with_inner_size(wry::application::dpi::LogicalSize::new(1000.0, 800.0))
        .build(&event_loop)
        .unwrap();

    println!("Building webview...");

    let _webview = WebViewBuilder::new(window)
        .unwrap()
        .with_html(final_html) // Wry handles the HTML string directly!
        .unwrap()
        .build()
        .unwrap();

    println!("Running event loop...");

    // 4. Run the Event Loop
    event_loop.run(move |event, _, control_flow| {
        *control_flow = ControlFlow::Wait;

        match event {
            Event::NewEvents(StartCause::Init) => println!("Wry has started!"),
            Event::WindowEvent {
                event: WindowEvent::CloseRequested,
                ..
            } => *control_flow = ControlFlow::Exit,
            _ => (),
        }
    });
}