// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data: it keeps the key/duration model (dit = 1 unit on, dah = 3 units on, gaps in units) but writes morse.wav (D32) instead of using the Linux console speaker. See ATTRIBUTION.md.
package main

import (
	"encoding/binary"
	"fmt"
	"os"
	"strings"
)

// A key represents an action on the morse key: on or off for the given number of units.
type key struct {
	duration int
	on       bool
}

const (
	unitMs = 50 // element time in ms
	freq   = 1280
	rate   = 44100
)

const rawMorse = `
!:---.  ":.-..-.  $:...-..-  ':.----.  (:-.--.  ):-.--.-  +:.-.-.  ,:--..--
-:-....-  .:.-.-.-  /:-..-.  0:-----  1:.----  2:..---  3:...--  4:....-
5:.....  6:-....  7:--...  8:---..  9:----.  ::---...  ;:-.-.-.  =:-...-
?:..--..  @:.--.-.  A:.-  B:-...  C:-.-.  D:-..  E:.  F:..-.  G:--.  H:....
I:..  J:.---  K:-.-  L:.-..  M:--  N:-.  O:---  P:.--.  Q:--.-  R:.-.  S:...
T:-  U:..-  V:...-  W:.--  X:-..-  Y:-.--  Z:--..  [:-.--.  ]:-.--.-  _:..--.-
`

var runeToCode = map[rune]string{}

func init() {
	for _, f := range strings.Fields(rawMorse) {
		runes := []rune(f)
		runeToCode[runes[0]] = string(runes[2:])
	}
}

var audio []int16

// segment appends integer-only samples (a triangle wave) so every language writes the same bytes.
func segment(on bool, durationMs int) {
	count := rate * durationMs / 1000
	for i := 0; i < count; i++ {
		s := 0
		if on {
			p := i * freq % rate
			q := p - rate
			if p < 11025 {
				q = p
			} else if p < 33075 {
				q = 22050 - p
			}
			s = 2 * q
		}
		audio = append(audio, int16(s))
	}
}

func main() {
	message := "The red fox chased the black sheep."
	fmt.Printf("Message: %s\n", message)
	var sb strings.Builder
	for _, word := range strings.Split(strings.ToUpper(strings.TrimSpace(message)), " ") {
		for _, c := range word {
			code, ok := runeToCode[c]
			if !ok {
				code = "?"
			}
			sb.WriteString(code + " ")
			for _, dd := range code {
				if dd == '-' {
					segment(true, 3*unitMs)
				} else {
					segment(true, unitMs)
				}
				segment(false, unitMs) // gap inside a letter (1E)
			}
			segment(false, 2*unitMs) // gap between letters (3E in all)
		}
		segment(false, 4*unitMs) // gap between words (7E in all)
		sb.WriteString("   ")
	}
	fmt.Println(sb.String())

	// RIFF/WAVE, PCM, 16-bit mono
	data := uint32(len(audio) * 2)
	wav := []byte("RIFF")
	wav = binary.LittleEndian.AppendUint32(wav, 36+data)
	wav = append(wav, "WAVEfmt "...)
	wav = binary.LittleEndian.AppendUint32(wav, 16)
	wav = binary.LittleEndian.AppendUint16(wav, 1)
	wav = binary.LittleEndian.AppendUint16(wav, 1)
	wav = binary.LittleEndian.AppendUint32(wav, rate)
	wav = binary.LittleEndian.AppendUint32(wav, rate*2)
	wav = binary.LittleEndian.AppendUint16(wav, 2)
	wav = binary.LittleEndian.AppendUint16(wav, 16)
	wav = append(wav, "data"...)
	wav = binary.LittleEndian.AppendUint32(wav, data)
	for _, s := range audio {
		wav = binary.LittleEndian.AppendUint16(wav, uint16(s))
	}
	var sum uint32
	for _, b := range wav {
		sum += uint32(b)
	}
	if err := os.WriteFile("morse.wav", wav, 0o644); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Printf("Wrote morse.wav: %d bytes, checksum %d\n", len(wav), sum)
}
