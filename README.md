# VoiceScribe

A lightweight macOS menubar app for voice-to-text input. Hold the **Right Option** key to record, release to transcribe — text is injected directly into any focused input field.

Optionally refine transcriptions with an LLM (OpenAI-compatible API) before injection.

## Features

- **Hold Right Option** → record voice
- **Release** → Apple Speech Recognition transcribes and injects text into the active field
- **Multi-language support**: 简体中文, English, 繁體中文, 日本語, 한국어
- **LLM Refinement** (optional): connect any OpenAI-compatible API to polish transcriptions before injection
- **Live waveform overlay** with spring animations while recording
- **Menubar app** — runs silently in the background, no Dock icon
- **Ad-hoc signed** — no Apple Developer account required

## Requirements

- macOS 14 (Sonoma) or later
- Apple Silicon (arm64)
- Xcode Command Line Tools (`xcode-select --install`)

## Build & Install

```bash
# Build
make build

# Install to /Applications
make install

# Launch
open /Applications/VoiceScribe.app
```

## Permissions Required

On first launch, grant the following in **System Settings → Privacy & Security**:

| Permission | Purpose |
|---|---|
| Microphone | Record voice input |
| Speech Recognition | Transcribe audio via Apple's on-device/cloud API |
| Accessibility | Monitor the global Right Option key press |

## LLM Refinement (Optional)

Enable via the menubar icon → **LLM Refinement → Settings...**

- Supports any OpenAI-compatible API (OpenAI, Azure, local models via Ollama, etc.)
- Configure: API Base URL, API Key, Model name
- Falls back to raw transcription if the API call fails

## Project Structure

```
Sources/VoiceScribe/
├── main.swift                  # App entry point
├── AppDelegate.swift           # Menubar setup, language selection
├── AudioRecorder.swift         # AVAudioEngine recording + RMS metering
├── SpeechRecognizer.swift      # Apple Speech Recognition + text injection
├── RoKeyMonitor.swift          # Global Right Option key event tap
├── OverlayWindowController.swift  # Floating capsule overlay UI
├── WaveformView.swift          # Animated waveform bars (CVDisplayLink)
├── TextInjector.swift          # CGEvent-based text injection
├── LLMRefiner.swift            # OpenAI-compatible API client
├── SettingsWindowController.swift # LLM settings window
└── Resources/
    ├── Info.plist
    └── AppIcon.icns
```

## Copyright

© Bilei Huang (CMU MISM | Ex-Google, Meta SWE)
All rights reserved.
