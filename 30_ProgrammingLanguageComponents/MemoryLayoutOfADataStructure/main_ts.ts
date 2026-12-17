// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// TypeScript has no struct layout, so the pins are packed into a Uint16Array element, whose size is real memory.
type Status = 'OFF' | 'ON';

interface Pin {
  pinNumber: number;
  status: Status;
  name: string;
}

class RS232Pins9 {
  Pin: Record<string, Pin>;

  constructor() {
    this.Pin = {
      carrierDetect: { pinNumber: 1, status: 'OFF', name: 'carrierDetect' },
      receivedData: { pinNumber: 2, status: 'OFF', name: 'receivedData' },
      transmittedData: { pinNumber: 3, status: 'OFF', name: 'transmittedData' },
      dataTerminalReady: { pinNumber: 4, status: 'OFF', name: 'dataTerminalReady' },
      signalGround: { pinNumber: 5, status: 'OFF', name: 'signalGround' },
      dataSetReady: { pinNumber: 6, status: 'OFF', name: 'dataSetReady' },
      requestToSend: { pinNumber: 7, status: 'OFF', name: 'requestToSend' },
      clearToSend: { pinNumber: 8, status: 'OFF', name: 'clearToSend' },
      ringIndicator: { pinNumber: 9, status: 'OFF', name: 'ringIndicator' },
    };
  }

  getPinByName(name: string): Status {
    for (const key in this.Pin) {
      if (this.Pin[key].name === name) {
        return this.Pin[key].status;
      }
    }
    throw new Error(`Unknown pin name: ${name}`);
  }

  setPin(pinNumber: number, status: Status): void {
    for (const key in this.Pin) {
      if (this.Pin[key].pinNumber === pinNumber) {
        this.Pin[key].status = status;
      }
    }
  }

  setPinByName(name: string, status: Status): void {
    for (const key in this.Pin) {
      if (this.Pin[key].name === name) {
        this.Pin[key].status = status;
      }
    }
  }

  displayPinStatus(): void {
    for (const key in this.Pin) {
      console.log(`${this.Pin[key].name.padEnd(29)} has status ${this.Pin[key].status}`);
    }
  }

  packedWord(): Uint16Array {
    const word = new Uint16Array(1);
    for (const key in this.Pin) {
      if (this.Pin[key].status === 'ON') word[0] |= 1 << (this.Pin[key].pinNumber - 1);
    }
    return word;
  }
}

const plug = new RS232Pins9();
console.log(plug.getPinByName('receivedData'));
plug.setPin(2, 'ON');
console.log(plug.getPinByName('receivedData'));
plug.setPinByName('signalGround', 'ON');
plug.displayPinStatus();
const word = plug.packedWord();
console.log(`size: ${word.byteLength} bytes (Uint16Array byteLength, the packed word)`);
console.log(`word: 0x${word[0].toString(16).padStart(4, '0')}`);
