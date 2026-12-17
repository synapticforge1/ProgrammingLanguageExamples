// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to close itself after about a second and print the check lines. See ATTRIBUTION.md.
// Changed (D67): the window quits itself after about one second; fn main is marked @[console] because V builds a gg program for the Windows GUI subsystem, where println prints nothing.
import gg
import time

struct App {
mut:
	gg      &gg.Context = unsafe { nil }
	started time.Time
}

@[console]
fn main() {
	mut app := &App{}
	app.gg = gg.new_context(
		bg_color: gg.white
		resizable: true
		create_window: true
		width: 600
		height: 600
		user_data: app
		frame_fn: frame
		cleanup_fn: cleanup
		window_title: 'Hello'
	)
	println('Window created: ${app.gg.config.window_title}')
	flush_stdout()
	app.started = time.now()
	app.gg.run()
}

fn frame(mut app App) {
	app.gg.begin()
	app.gg.end()
	if time.since(app.started).milliseconds() >= 1000 {
		app.gg.quit()
	}
}

fn cleanup(mut _ App) {
	println('Window closed')
	flush_stdout()
}
