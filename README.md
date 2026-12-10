# HID RFID Card Reader & Writer

A HID 26/35 bit Corporate 1000 card reader and writer. Reads are done at 125 kHz with a RTL-SDR and 
MATLAB. Writes are done with a Raspberry PI Pico and a resonant coil.
 
---

## Tools Used
- **MATLAB:** For decoding captures from SDR.
- **RTL-SDR:** For capturing card output.
- **Raspberry PI Pico:** For activating resonant coil to read/write.
- **GQRX:** For troubleshooting and verification of write codes.
 
## Demodulation chain
![Demodulation Chain](./pictures/demodchain.png)

---

## Capture Setup
![Capture Setup](./pictures/capture.png)
