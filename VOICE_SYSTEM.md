# Voice System Integration Guide for OpenClaw OS

**Target System:** Ubuntu Cinnamon Remix 24.04.4 LTS  
**Audio Server:** PipeWire (default in Ubuntu 24.04)  
**Last Updated:** March 10, 2026

---

## Table of Contents

1. [Overview](#overview)
2. [Wake Word Detection](#wake-word-detection)
3. [Speech-to-Text (STT)](#speech-to-text-stt)
4. [Text-to-Speech (TTS)](#text-to-speech-tts)
5. [Audio Routing in Linux](#audio-routing-in-linux)
6. [Voice Processing Pipeline](#voice-processing-pipeline)
7. [Troubleshooting](#troubleshooting)
8. [References](#references)

---

## Overview

The voice system is the core of OpenClaw OS, enabling natural voice interaction with HAL 9000. This guide covers:

- **Wake Word Detection:** Always-listening for activation phrase
- **Speech-to-Text:** Converting speech to text locally
- **Text-to-Speech:** HAL 9000 XTTSv2 integration
- **Audio Routing:** Managing audio streams with PipeWire

### System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Voice Input Chain                         │
│                                                              │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐              │
│  │  Micro-  │───▶│   Wake   │───▶│   STT    │              │
│  │  phone   │    │  Word    │    │ (Whisper)│              │
│  │  Input   │    │ Detector │    │          │              │
│  └──────────┘    └──────────┘    └──────────┘              │
│       │               │                  │                  │
│       ▼               ▼                  ▼                  │
│  ┌─────────────────────────────────────────────────┐       │
│  │           PipeWire Audio Server                  │       │
│  └─────────────────────────────────────────────────┘       │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                   Voice Output Chain                         │
│                                                              │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐              │
│  │   HAL    │───▶│   TTS    │───▶│  Audio   │              │
│  │  Brain   │    │ (XTTSv2) │    │  Output  │              │
│  └──────────┘    └──────────┘    └──────────┘              │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Component Comparison

| Component | Option A | Option B | Option C | Recommendation |
|-----------|----------|----------|----------|----------------|
| **Wake Word** | Porcupine | Mycroft Precise | Custom Kaldi | **Porcupine** |
| **STT** | Whisper.cpp | Vosk | Google Cloud | **Whisper.cpp** |
| **TTS** | XTTSv2 | Piper | Festival | **XTTSv2 (existing)** |
| **Audio** | PipeWire | PulseAudio | JACK | **PipeWire (default)** |

---

## Wake Word Detection

### Overview

Wake word detection (also called "hotword detection") continuously listens for a specific phrase ("HAL", "Computer", etc.) to activate the voice assistant.

### Recommended: Porcupine (Picovoice)

**Pros:**
- ✅ High accuracy (>95%)
- ✅ Low CPU usage (<5% on modern CPUs)
- ✅ Multiple wake words available
- ✅ Cross-platform (Linux, macOS, Windows, Raspberry Pi)
- ✅ Python, C, Node.js SDKs
- ✅ Works offline

**Cons:**
- ❌ Free tier limited to 1 wake word, 1 device
- ❌ Requires API key (free)
- ❌ Closed-source engine

**Website:** https://picovoice.ai/docs/porcupine/

### Installation

```bash
# Install Python SDK
pip3 install pvporcupine

# Or install system-wide
sudo pip3 install pvporcupine

# Verify installation
python3 -c "import pvporcupine; print(pvporcupine.__version__)"
```

### Basic Usage Example

```python
import pvporcupine
import pyaudio
import struct

# Initialize Porcupine
porcupine = pvporcupine.create(
    access_key="YOUR_FREE_API_KEY",  # Get from Picovoice Console
    keywords=["hal", "computer", "hey google"]
)

# Initialize audio
pa = pyaudio.PyAudio()
audio_stream = pa.open(
    rate=porcupine.sample_rate,
    channels=1,
    format=pyaudio.paInt16,
    input=True,
    frames_per_buffer=porcupine.frame_length
)

print("Listening for wake word...")

while True:
    pcm = audio_stream.read(porcupine.frame_length)
    pcm = struct.unpack_from("h" * porcupine.frame_length, pcm)
    
    keyword_index = porcupine.process(pcm)
    
    if keyword_index >= 0:
        print(f"Wake word detected: {porcupine.keywords[keyword_index]}")
        # Trigger voice recognition
        break

# Cleanup
porcupine.delete()
audio_stream.close()
pa.terminate()
```

### Create systemd Service for Wake Word Detection

Create `/etc/systemd/system/openclaw-wakeword.service`:

```ini
[Unit]
Description=OpenClaw Wake Word Detection
After=sound.target
Requires=sound.target

[Service]
Type=simple
User=openclaw
Group=audio
WorkingDirectory=/opt/openclaw
ExecStart=/opt/openclaw/bin/openclaw-wakeword --keyword hal
Restart=always
RestartSec=3

# Real-time priority for audio
IOSchedulingClass=realtime
CPUSchedulingPolicy=rr

[Install]
WantedBy=multi-user.target
```

### Alternative: Mycroft Precise

**Open-source alternative** (if Porcupine licensing is a concern):

```bash
# Install Mycroft Precise
git clone https://github.com/MycroftAI/mycroft-precise
cd mycroft-precise
pip3 install -e .

# Train custom wake word (requires audio samples)
precise-train incremental net my-hal.h5 data/
```

**Pros:**
- ✅ Open-source
- ✅ Train custom wake words
- ✅ No API key required

**Cons:**
- ❌ Higher CPU usage
- ❌ Requires training data
- ❌ Less accurate than Porcupine

### Alternative: Custom Kaldi Model

For advanced users wanting full control:

```bash
# Install Kaldi
git clone https://github.com/kaldi-asr/kaldi
cd kaldi/tools
make

# Build wake word detector
# Requires significant ML expertise
```

---

## Speech-to-Text (STT)

### Overview

Convert spoken words to text for processing by HAL 9000.

### Recommended: Whisper.cpp

**Pros:**
- ✅ Completely offline
- ✅ High accuracy (multiple model sizes)
- ✅ Low resource usage (C++ implementation)
- ✅ Multiple languages
- ✅ No API keys required
- ✅ Active development

**Cons:**
- ❌ Larger disk space (models 100MB-3GB)
- ❌ Slower than cloud services (but acceptable)

**GitHub:** https://github.com/ggerganov/whisper.cpp

### Installation

```bash
# Install dependencies
sudo apt install -y \
    build-essential \
    cmake \
    libasound2-dev \
    portaudio19-dev

# Clone and build
cd /opt
git clone https://github.com/ggerganov/whisper.cpp
cd whisper.cpp
make

# Download model (choose size based on needs)
# tiny: 75MB, base: 142MB, small: 466MB, medium: 1.5GB, large: 3GB
./models/download-ggml-model.sh base.en

# Test installation
echo "Hello, this is a test" | ./main -m models/ggml-base.en.bin -t 4
```

### Model Size Comparison

| Model | Size | RAM | Speed (RTF) | Accuracy | Use Case |
|-------|------|-----|-------------|----------|----------|
| **tiny** | 75 MB | ~260 MB | ~32x | Low | Raspberry Pi |
| **base** | 142 MB | ~440 MB | ~16x | Medium | **Recommended** |
| **small** | 466 MB | ~880 MB | ~6x | High | Desktop |
| **medium** | 1.5 GB | ~2.1 GB | ~2x | Very High | High-end |
| **large** | 3.1 GB | ~3.9 GB | ~1x | Highest | Server |

*RTF = Real-Time Factor (higher = faster than real-time)*

### Python Integration

```python
import subprocess
import tempfile
import os

class WhisperSTT:
    def __init__(self, model_path="/opt/whisper.cpp/models/ggml-base.en.bin"):
        self.model_path = model_path
        self.whisper_dir = "/opt/whisper.cpp"
    
    def transcribe(self, audio_file):
        """Transcribe audio file to text"""
        cmd = [
            f"{self.whisper_dir}/main",
            "-m", self.model_path,
            "-f", audio_file,
            "-t", "4",  # threads
            "--output-txt"
        ]
        
        result = subprocess.run(cmd, capture_output=True, text=True)
        
        # Read output
        txt_file = audio_file + ".txt"
        with open(txt_file, 'r') as f:
            text = f.read()
        
        # Cleanup
        os.remove(txt_file)
        
        return text.strip()
    
    def transcribe_live(self, audio_data):
        """Transcribe from raw audio data"""
        # Write to temp file
        with tempfile.NamedTemporaryFile(suffix='.wav', delete=False) as f:
            temp_file = f.name
            f.write(audio_data)
        
        try:
            return self.transcribe(temp_file)
        finally:
            os.remove(temp_file)
```

### Real-time Streaming

For continuous transcription:

```bash
# Install Python bindings
pip3 install whispercpp

# Or use whisper.cpp with streaming
cd /opt/whisper.cpp
make stream

# Run streaming server
./stream -m models/ggml-base.en.bin --port 8080
```

### Alternative: Vosk

**Lightweight alternative** for resource-constrained systems:

```bash
# Install Vosk
pip3 install vosk

# Download model
wget https://alphacephei.com/vosk/models/vosk-model-small-en-us-0.15.zip
unzip vosk-model-small-en-us-0.15.zip
```

**Usage:**
```python
from vosk import Model, KaldiRecognizer
import json

model = Model("vosk-model-small-en-us-0.15")
recognizer = KaldiRecognizer(model, 16000)

# Process audio frames
result = recognizer.AcceptWaveform(audio_data)
if result:
    text = json.loads(recognizer.Result())['text']
```

**Pros:**
- ✅ Very low CPU usage
- ✅ Small models (~50MB)
- ✅ Real-time capable
- ✅ Open-source

**Cons:**
- ❌ Lower accuracy than Whisper
- ❌ Limited languages
- ❌ Less active development

---

## Text-to-Speech (TTS)

### HAL 9000 XTTSv2 Integration

Since you already have HAL 9000 XTTSv2, this section covers integration.

### XTTSv2 Overview

**Coqui XTTSv2** is a high-quality multilingual TTS model:

- ✅ Natural-sounding voice
- ✅ Voice cloning capability
- ✅ Multiple languages
- ✅ Can run locally

### Installation

```bash
# Install TTS (Coqui)
pip3 install TTS

# Or install from source
git clone https://github.com/coqui-ai/TTS
cd TTS
pip3 install -e .

# Download XTTSv2 model
tts --model_name tts_models/en/vctk/vits
```

### Python Integration

```python
from TTS.api import TTS
import sounddevice as sd
import numpy as np

class HAL9000TTS:
    def __init__(self, model_path="xtts_v2.0.2"):
        # Initialize TTS
        self.tts = TTS(model_path=model_path)
        
        # Or use specific model
        # self.tts = TTS(model_name="tts_models/en/vctk/vits")
        
        # HAL 9000 voice characteristics
        self.speaker_wav = "/opt/openclaw/voices/hal9000.wav"
    
    def speak(self, text, output_file="output.wav"):
        """Generate speech from text"""
        self.tts.tts_to_file(
            text=text,
            speaker_wav=self.speaker_wav,
            language="en",
            file_path=output_file
        )
        return output_file
    
    def speak_and_play(self, text):
        """Generate and play speech immediately"""
        # Generate
        wav = self.tts.tts(
            text=text,
            speaker_wav=self.speaker_wav,
            language="en"
        )
        
        # Play
        sd.play(wav, self.tts.synthesizer.args["sample_rate"])
        sd.wait()
```

### Optimize for Low Latency

```python
# Use GPU if available
self.tts = TTS(model_path=model_path).to("cuda")

# Or optimize CPU inference
import torch
torch.set_num_threads(4)
```

### Alternative: Piper TTS

**Faster, lighter alternative:**

```bash
# Install Piper
wget https://github.com/rhasspy/piper/releases/download/v1.2.0/piper_amd64.tar.gz
tar xzf piper_amd64.tar.gz

# Download voice
wget https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/amy/medium/en_US-amy-medium.onnx
```

**Pros:**
- ✅ Very fast (real-time on Raspberry Pi)
- ✅ Good quality
- ✅ Low resource usage
- ✅ Open-source

**Cons:**
- ❌ Less natural than XTTSv2
- ❌ Limited voice cloning

---

## Audio Routing in Linux

### PipeWire vs PulseAudio

**Ubuntu 24.04 uses PipeWire by default** (replacing PulseAudio).

| Feature | PipeWire | PulseAudio | JACK |
|---------|----------|------------|------|
| **Latency** | Very Low (<10ms) | Medium (~50ms) | Very Low |
| **Professional Audio** | ✅ Yes | ❌ No | ✅ Yes |
| **Bluetooth** | ✅ Excellent | ⚠️ Limited | ❌ No |
| **Video Streaming** | ✅ Yes | ❌ No | ❌ No |
| **Resource Usage** | Low | Medium | High |
| **Default in Ubuntu** | ✅ 24.04+ | ❌ Pre-24.04 | ❌ Never |

### PipeWire Basics

```bash
# Check PipeWire status
systemctl --user status pipewire
systemctl --user status pipewire-pulse
systemctl --user status wireplumber

# View audio devices
pw-cli ls

# List audio nodes (streams)
pw-cli list-objects | grep -A 5 "Audio"

# Monitor audio activity
pw-top
```

### Configure Audio Devices

```bash
# List available devices
pactl list short sinks
pactl list short sources

# Set default output
pactl set-default-sink alsa_output.pci-0000_00_1b.0.analog-stereo

# Set default input
pactl set-default-source alsa_input.pci-0000_00_1b.0.analog-stereo

# Move application to different sink
pactl move-sink-input <application_id> <sink_name>
```

### Audio Routing for OpenClaw

Create custom PipeWire configuration:

**`/etc/pipewire/pipewire.conf.d/openclaw.conf`:**
```ini
context.objects = [
    {
        factory.name = api.libportal.object
        media.name = "OpenClaw Voice Input"
        node.name = "input.openclaw"
        node.description = "OpenClaw Microphone"
        media.class = Audio/Source
        audio.position = [ mono ]
    }
    {
        factory.name = api.libportal.object
        media.name = "OpenClaw Voice Output"
        node.name = "output.openclaw"
        node.description = "OpenClaw HAL 9000"
        media.class = Audio/Sink
        audio.position = [ FL FR ]
    }
]
```

### Virtual Audio Devices

Create loopback for testing:

```bash
# Load loopback module
pactl load-module module-loopback source=alsa_input.pci-0000_00_1b.0.analog-stereo sink=alsa_output.pci-0000_00_1b.0.analog-stereo

# Or use PipeWire
pw-link input.openclaw output.openclaw
```

### Audio Permissions

Ensure OpenClaw can access audio:

```bash
# Add user to audio groups
sudo usermod -aG audio,pulse,pulse-access openclaw

# Check PipeWire permissions
ls -la /run/user/1000/pipewire-0

# Test audio access
sudo -u openclaw pactl list short sinks
```

### Microphone Configuration

```bash
# List microphone sources
arecord -l

# Test microphone
arecord -D hw:0,0 -f cd test.wav
aplay test.wav

# Set microphone volume
amixer set 'Mic' 80%
amixer set 'Capture' cap

# Check microphone permissions
pactl list sources | grep -A 10 "State"
```

---

## Voice Processing Pipeline

### Complete Pipeline Architecture

```python
class OpenClawVoicePipeline:
    def __init__(self):
        # Wake word detector
        self.wakeword = PorcupineDetector(keyword="hal")
        
        # Speech-to-text
        self.stt = WhisperSTT(model="base.en")
        
        # Text-to-speech
        self.tts = HAL9000TTS()
        
        # Audio streaming
        self.audio = AudioStream()
        
        # State
        self.listening = False
        self.processing = False
    
    async def run(self):
        """Main voice processing loop"""
        print("OpenClaw listening for wake word...")
        
        while True:
            # Wait for wake word
            if self.wakeword.detect():
                print("Wake word detected!")
                await self.process_voice_command()
    
    async def process_voice_command(self):
        """Process a single voice command"""
        self.listening = True
        
        # Record audio
        audio_data = await self.audio.record(duration=10)
        
        # Transcribe
        text = await self.stt.transcribe(audio_data)
        print(f"You said: {text}")
        
        # Process with HAL 9000
        response = await self.hal_process(text)
        
        # Speak response
        await self.tts.speak_and_play(response)
        
        self.listening = False
```

### Latency Optimization

| Stage | Target | Optimization |
|-------|--------|--------------|
| Wake Word Detection | <100ms | Real-time priority, dedicated thread |
| Audio Recording | <50ms | PipeWire low-latency mode |
| STT Processing | 1-3s | Whisper base/small model, GPU if available |
| HAL Processing | <500ms | Optimize LLM inference |
| TTS Generation | 500ms-2s | Pre-warm model, GPU |
| **Total** | **<5s** | Pipeline parallelization |

### Resource Requirements

| Component | CPU | RAM | Disk |
|-----------|-----|-----|------|
| Wake Word | 2-5% | 50 MB | 10 MB |
| Whisper (base) | 20-40% | 440 MB | 142 MB |
| Whisper (small) | 40-60% | 880 MB | 466 MB |
| XTTSv2 | 30-50% | 2 GB | 2 GB |
| **Total** | **~100%** | **~3.5 GB** | **~3 GB** |

---

## Troubleshooting

### Issue: Wake Word Not Detecting

**Symptoms:** Porcupine not triggering

**Solutions:**
1. Check microphone access: `pactl list sources`
2. Verify sample rate matches (Porcupine requires 16kHz)
3. Test with different wake words
4. Check API key is valid
5. Reduce background noise
6. Adjust sensitivity: `porcupine.create(sensitivities=[0.5])`
7. Verify audio format: `arecord -f cd -r 16000 test.wav`

### Issue: Whisper Transcription Slow

**Symptoms:** High latency in STT

**Solutions:**
1. Use smaller model: `tiny` or `base` instead of `large`
2. Reduce audio length (process in chunks)
3. Increase threads: `./main -t 8`
4. Use GPU: `./main -mg 1` (requires CUDA)
5. Convert audio to 16kHz before processing
6. Use quantized models (q4_0, q5_0)

### Issue: TTS Audio Distorted

**Symptoms:** Robotic or clipped audio output

**Solutions:**
1. Check sample rate matches output device
2. Adjust volume levels: `pactl set-sink-volume @DEFAULT_SINK@ 80%`
3. Verify audio format (16-bit PCM recommended)
4. Check for buffer underruns in PipeWire logs
5. Increase PipeWire quantum: `pw-config --set-quantum 1024`

### Issue: Audio Routing Problems

**Symptoms:** OpenClaw using wrong microphone/speaker

**Solutions:**
1. List devices: `pactl list short sinks/sources`
2. Set defaults: `pactl set-default-sink <name>`
3. Check PipeWire config: `cat /etc/pipewire/pipewire.conf`
4. Restart PipeWire: `systemctl --user restart pipewire`
5. Use `pavucontrol` (GUI) to route applications

### Issue: High CPU Usage

**Symptoms:** System sluggish during voice processing

**Solutions:**
1. Use smaller models (Whisper tiny/base)
2. Reduce sample rate (16kHz sufficient)
3. Limit threads: `./main -t 2`
4. Check for runaway processes: `htop`
5. Adjust systemd CPUQuota
6. Use GPU acceleration if available

### Issue: PipeWire Crashes

**Symptoms:** Audio stops working

**Solutions:**
1. Restart PipeWire: `systemctl --user restart pipewire`
2. Check logs: `journalctl --user -u pipewire`
3. Update PipeWire: `sudo apt upgrade pipewire`
4. Reset config: `rm -rf ~/.config/pipewire && systemctl --user restart pipewire`
5. Check for conflicts with PulseAudio

---

## References

### Official Documentation

- **Porcupine:** https://picovoice.ai/docs/porcupine/
- **Whisper.cpp:** https://github.com/ggerganov/whisper.cpp
- **Coqui TTS:** https://github.com/coqui-ai/TTS
- **PipeWire:** https://docs.pipewire.org/
- **Vosk:** https://alphacephei.com/vosk/

### Tutorials

- **Porcupine Linux Quick Start:** https://picovoice.ai/docs/quick-start/porcupine-linux/
- **Whisper.cpp Guide:** https://www.alibaba.com/product-insights/how-to-run-whisper-cpp-locally-for-offline-private-voice-transcription-on-linux.html
- **PipeWire on Ubuntu:** https://idroot.us/install-pipewire-ubuntu-24-04/

### Tools

- **pavucontrol:** PulseAudio/PipeWire volume control GUI
- **pw-cli:** PipeWire command-line interface
- **pw-top:** PipeWire process monitor
- **pactl:** PulseAudio control tool (works with PipeWire)

---

## Next Steps

After completing voice system integration, proceed to:

1. **SYSTEM_CONTROL_SKILLS.md** - CLI commands for system operations
2. **BUILD_SCRIPT.sh** - Automated script to build the custom ISO

---

**Document Version:** 1.0  
**Author:** OpenClaw CTO  
**License:** CC BY-SA 4.0
