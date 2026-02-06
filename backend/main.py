import os
import whisper
from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
from io import BytesIO
import tempfile
from TTS.api import TTS

# --- Model Loading ---
# This will download the models on the first run.
print("Loading Whisper model...")
whisper_model = whisper.load_model("base") 
print("Whisper model loaded.")

print("Loading Coqui TTS model...")
# Make sure to have a good internet connection the first time you run this, it needs to download the model
tts_model = TTS(model_name="tts_models/en/ljspeech/tacotron2-DDC", progress_bar=True, gpu=False)
print("Coqui TTS model loaded.")
# --- End Model Loading ---


app = FastAPI(title="FluentIA Backend - Local AI")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class ChatRequest(BaseModel):
    text: str


@app.get("/health")
async def health():
    return {"status": "ok"}


@app.post("/stt")
async def stt(audio: UploadFile = File(...)):
    try:
        # Whisper works with file paths, so we save the upload to a temporary file
        with tempfile.NamedTemporaryFile(delete=True, suffix=".wav") as tmp:
            tmp.write(await audio.read())
            tmp.flush()
            
            # Transcribe the audio file
            result = whisper_model.transcribe(tmp.name)
            transcribed_text = result["text"]
            print(f"Transcribed text: {transcribed_text}")
            return {"text": transcribed_text}
            
    except Exception as e:
        print(f"Error during transcription: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to transcribe audio: {e}")


@app.post("/chat")
async def chat(req: ChatRequest):
    text = req.text or ''
    # Very small rule-based reply for prototyping
    reply = f"(mock) I heard: {text}. Try to say it more slowly."
    correction = None
    if 'teh' in text:
        correction = text.replace('teh', 'the')
    return {"reply": reply, "correction": correction}


@app.post("/tts")
async def tts(req: ChatRequest):
    text_to_speak = req.text or ''
    if not text_to_speak:
        raise HTTPException(status_code=400, detail="No text provided for TTS.")

    try:
        # Generate speech and return it as a streaming response
        wav_bytes = tts_model.tts_to_wav(text=text_to_speak)
        return StreamingResponse(content=BytesIO(wav_bytes), media_type="audio/wav")

    except Exception as e:
        print(f"Error during TTS generation: {e}")
        raise HTTPException(status_code=500, detail=f"Failed to generate audio: {e}")
