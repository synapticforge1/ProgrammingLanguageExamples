// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code (D66): 16-bit samples, eight 500 ms notes at the equal-temperament pitches with a 50 ms
// fade-out, written to scale.wav in EXAMPLE_BUILD_DIR, and a printed summary.
package main

import (
    "encoding/binary"
    "fmt"
    "log"
    "math"
    "os"
    "strings"
)

func main() {
    const (
        sampleRate = 44100
        duration   = 8
        noteLen    = sampleRate / 2
        fadeLen    = sampleRate / 20
        dataLength = noteLen * duration * 2
        hdrSize    = 44
        fileLen    = dataLength + hdrSize - 8
    )

    // buffers
    buf2 := make([]byte, 2)
    buf4 := make([]byte, 4)

    // WAV header
    var sb strings.Builder
    sb.WriteString("RIFF")
    binary.LittleEndian.PutUint32(buf4, fileLen)
    sb.Write(buf4) // file size - 8
    sb.WriteString("WAVE")
    sb.WriteString("fmt ")
    binary.LittleEndian.PutUint32(buf4, 16)
    sb.Write(buf4) // length of format data (= 16)
    binary.LittleEndian.PutUint16(buf2, 1)
    sb.Write(buf2) // type of format (= 1 (PCM))
    sb.Write(buf2) // number of channels (= 1)
    binary.LittleEndian.PutUint32(buf4, sampleRate)
    sb.Write(buf4) // sample rate
    binary.LittleEndian.PutUint32(buf4, sampleRate*2)
    sb.Write(buf4) // sample rate * bps(16) * channels(1) / 8
    binary.LittleEndian.PutUint16(buf2, 2)
    sb.Write(buf2) // bps(16) * channels(1) / 8  (= 2)
    binary.LittleEndian.PutUint16(buf2, 16)
    sb.Write(buf2) // bits per sample (bps) (= 16)
    sb.WriteString("data")
    binary.LittleEndian.PutUint32(buf4, dataLength)
    sb.Write(buf4) // size of data section
    wavhdr := []byte(sb.String())

    // compute the actual data
    names := [8]string{"C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"}
    semitones := [8]int{0, 2, 4, 5, 7, 9, 11, 12}
    data := make([]byte, 0, dataLength)
    for j := 0; j < duration; j++ {
        freq := 440 * math.Pow(2, float64(semitones[j]-9)/12)
        fmt.Printf("%s %.2f\n", names[j], freq)
        omega := 2 * math.Pi * freq
        for i := 0; i < noteLen; i++ {
            y := math.Sin(omega * float64(i) / float64(sampleRate))
            if i >= noteLen-fadeLen {
                y *= 1 - float64(i-(noteLen-fadeLen))/float64(fadeLen-1)
            }
            binary.LittleEndian.PutUint16(buf2, uint16(int16(y*32767)))
            data = append(data, buf2...)
        }
    }

    // write WAV header and data
    if dir := os.Getenv("EXAMPLE_BUILD_DIR"); dir != "" {
        f, err := os.Create(dir + "/scale.wav")
        if err != nil {
            log.Fatal(err)
        }
        defer f.Close()
        f.Write(wavhdr)
        f.Write(data)
    }
    fmt.Printf("Samples: %d\n", len(data)/2)
    fmt.Printf("WAV bytes: %d\n", len(wavhdr)+len(data))
}
