# FluentIA Mock Backend

Prototype FastAPI backend for local testing (mock STT / chat / TTS).

Setup

1. Create virtualenv and install dependencies (Windows / PowerShell):

```powershell
cd C:\Users\mauri\AndroidStudioProjects\FluentIA\backend
python -m venv .venv
# allow script execution just for this session
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process
& .\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

If you prefer not to activate the venv, install and run with the current Python:

```powershell
cd C:\Users\mauri\AndroidStudioProjects\FluentIA\backend
pip install -r requirements.txt
python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

2. Run the server (with venv active):

```powershell
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

Docker (optional)

 - Build and run with Docker Compose:

```bash
cd backend
docker-compose up --build
```

This exposes the backend on `http://localhost:8000`.

Notes for Android emulator

- If you run the backend on your host machine, point the Android emulator to `http://10.0.2.2:8000`.
	- For Genymotion use `http://10.0.3.2:8000`.
	- For a physical device on the same Wi‑Fi, use your PC LAN IP (ex: `http://192.168.1.42:8000`) and make sure the firewall allows the port.
	- To expose the backend publicly (for remote device testing), use `ngrok http 8000` and use the generated URL in `ApiService.baseUrl`.
- Example `curl` calls:

Mock STT (upload file):

```bash
curl -F "audio=@path/to/file.wav" http://localhost:8000/stt
```

Mock chat:

```bash
curl -X POST -H "Content-Type: application/json" -d '{"text":"hello"}' http://localhost:8000/chat
```

Mock tts (returns WAV):

```bash
curl -X POST -H "Content-Type: application/json" -d '{"text":"hello"}' http://localhost:8000/tts --output reply.wav
```

Integrating a real STT (Whisper/Vosk)
------------------------------------

- To replace the mock `/stt` with a real transcription service, you can:
	1. Use `whisper` Python package (requires large models) or `whisper.cpp` for smaller self-hosted workloads.
	2. Use Vosk for a lightweight, CPU-friendly on-server STT.

- Basic steps (Python Whisper example):
	- `pip install -U openai-whisper` (or follow whisper.cpp docs for a native binary)
	- In `main.py`, replace the `/stt` handler to save the uploaded file and call the model to transcribe it, then return JSON `{"text": "..."}`.

- If you want help wiring Whisper or Vosk into this prototype, I can add the code to `main.py` (note: large models may require disk space and CPU/GPU time).
