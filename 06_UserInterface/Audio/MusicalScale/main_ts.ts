import { AudioContext } from "jsr:@mutefish/web-audio-api@^0.1.3";

// Create a proper type alias for the AudioContext instance
type AudioContextInstance = InstanceType<typeof AudioContext>;

// 1. Removed 'async' because we return a Promise manually
// 2. Used 'AudioContextInstance' instead of 'any'
function playNote(
  audioContext: AudioContextInstance, 
  frequency: number, 
  duration: number
): Promise<void> {
  return new Promise((resolve) => {
    const oscillator = audioContext.createOscillator();
    oscillator.type = "sine";
    oscillator.frequency.setValueAtTime(frequency, audioContext.currentTime);

    const gainNode = audioContext.createGain();
    gainNode.gain.setValueAtTime(0.5, audioContext.currentTime);

    oscillator.connect(gainNode);
    gainNode.connect(audioContext.destination);

    oscillator.start();
    
    // We use the audioContext's own timing for better precision
    setTimeout(() => {
      oscillator.stop();
      resolve();
    }, duration);
  });
}

async function main() {
  const audioContext = new AudioContext();
  const notes = [261.63, 293.66, 329.63, 349.23, 392.00, 440.00, 493.88, 523.25];

  for (const note of notes) {
    await playNote(audioContext, note, 500);
  }

  await audioContext.close();
}

main();