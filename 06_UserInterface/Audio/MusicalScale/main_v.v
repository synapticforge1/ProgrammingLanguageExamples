// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code (D66): 16-bit samples, eight 500 ms notes at the equal-temperament pitches with a 50 ms
// fade-out, written to scale.wav in EXAMPLE_BUILD_DIR, and a printed summary.
import strings
import os
import encoding.binary
import math

const sample_rate = 44100
const duration = 8
const note_len = sample_rate / 2
const fade_len = sample_rate / 20
const data_length = note_len * duration * 2
const hdr_size = 44
const file_len = data_length + hdr_size - 8

fn main() {
	// buffers
	mut buf2 := []u8{len: 2}
	mut buf4 := []u8{len: 4}

	// WAV header
	mut sb := strings.new_builder(128)
	sb.write_string('RIFF')
	binary.little_endian_put_u32(mut buf4, u32(file_len))
	sb.write(buf4)! // file size - 8
	sb.write_string('WAVE')
	sb.write_string('fmt ')
	binary.little_endian_put_u32(mut buf4, 16)
	sb.write(buf4)! // length of format data (= 16)
	binary.little_endian_put_u16(mut buf2, 1)
	sb.write(buf2)! // type of format (= 1 (PCM))
	sb.write(buf2)! // number of channels (= 1)
	binary.little_endian_put_u32(mut buf4, u32(sample_rate))
	sb.write(buf4)! // sample rate
	binary.little_endian_put_u32(mut buf4, u32(sample_rate * 2))
	sb.write(buf4)! // sample rate * bps(16) * channels(1) / 8
	binary.little_endian_put_u16(mut buf2, 2)
	sb.write(buf2)! // bps(16) * channels(1) / 8  (= 2)
	binary.little_endian_put_u16(mut buf2, 16)
	sb.write(buf2)! // bits per sample (bps) (= 16)
	sb.write_string('data')
	binary.little_endian_put_u32(mut buf4, u32(data_length))
	sb.write(buf4)! // size of data section
	wavhdr := sb.str().bytes()

	// compute the actual data
	names := ['C4', 'D4', 'E4', 'F4', 'G4', 'A4', 'B4', 'C5']
	semitones := [0, 2, 4, 5, 7, 9, 11, 12]
	mut data := []u8{cap: data_length}
	for j in 0 .. duration {
		freq := 440.0 * math.pow(2.0, f64(semitones[j] - 9) / 12.0)
		println('${names[j]} ${freq:.2f}')
		omega := 2 * math.pi * freq
		for i in 0 .. note_len {
			mut y := math.sin(omega * f64(i) / f64(sample_rate))
			if i >= note_len - fade_len {
				y *= 1.0 - f64(i - (note_len - fade_len)) / f64(fade_len - 1)
			}
			binary.little_endian_put_u16(mut buf2, u16(i16(y * 32767)))
			data << buf2
		}
	}

	// write WAV header and data
	dir := os.getenv('EXAMPLE_BUILD_DIR')
	if dir != '' {
		mut f := os.create(dir + '/scale.wav')!
		defer {
			f.close()
		}
		f.write(wavhdr)!
		f.write(data)!
	}
	println('Samples: ${data.len / 2}')
	println('WAV bytes: ${wavhdr.len + data.len}')
}
