// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import dl
import os

type OpenImageFn = fn (&char) int

fn my_open_image(path string, mut handle []int) int {
	eprintln('internal openimage opens ${path}')
	handle[0]++
	return handle[0]
}

fn main() {
	mut dir := os.getenv('EXAMPLE_BUILD_DIR')
	if dir == '' {
		dir = '.'
	}
	name := $if windows { 'fakeimglib.dll' } $else { 'libfakeimglib.so' }
	mut handle := [-1]
	mut imghandle := 0
	lib := dl.open_opt('${dir}/${name}', dl.rtld_lazy) or { unsafe { nil } }
	if lib != unsafe { nil } {
		sym := dl.sym_opt(lib, 'openimage') or { unsafe { nil } }
		if sym != unsafe { nil } {
			f := unsafe { OpenImageFn(sym) }
			imghandle = f(c'path/to/image')
		} else {
			imghandle = my_open_image('path/to/image', mut handle)
		}
		dl.close(lib)
	} else {
		imghandle = my_open_image('path/to/image', mut handle)
	}
	println('opened with handle ${imghandle}')
}
