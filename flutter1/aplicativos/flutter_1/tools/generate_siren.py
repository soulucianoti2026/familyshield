"""Generate an original offline notification sound: PCM WAV, no dependencies."""
from pathlib import Path
import math
import struct
import wave

RATE = 22050
SECONDS = 2.4
output = Path(__file__).resolve().parents[1] / 'android/app/src/main/res/raw/risk_siren.wav'
output.parent.mkdir(parents=True, exist_ok=True)
phase = 0.0
samples = bytearray()
for i in range(round(RATE * SECONDS)):
    t = i / RATE
    frequency = 750 + 350 * math.sin(2 * math.pi * 2.5 * t)
    phase += 2 * math.pi * frequency / RATE
    envelope = min(1, t / 0.04, (SECONDS - t) / 0.12)
    value = 0.5 * envelope * (math.sin(phase) + 0.15 * math.sin(2 * phase))
    samples.extend(struct.pack('<h', round(value * 32767)))
with wave.open(str(output), 'wb') as wav:
    wav.setnchannels(1)
    wav.setsampwidth(2)
    wav.setframerate(RATE)
    wav.writeframes(samples)
print(f'{output.name}: {SECONDS}s, PCM mono {RATE} Hz')
