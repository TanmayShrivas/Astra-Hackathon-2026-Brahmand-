import os
from typing import List, Optional
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import httpx

app = FastAPI(title="ORBIT AI")
# Allow the page to call this local server even if index.html was opened from disk (file://) or localhost.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"^(null|https?://(127\.0\.0\.1|localhost)(:\d+)?)$",
    allow_methods=["*"],
    allow_headers=["*"],
)
BASE = os.path.dirname(os.path.abspath(__file__))

def _load_env():
    """Read KEY=value lines from .env next to this file (works on Windows, macOS and Linux)."""
    path = os.path.join(BASE, ".env")
    try:
        with open(path, encoding="utf-8-sig") as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#") or "=" not in line:
                    continue
                k, v = line.split("=", 1)
                v = v.strip().strip("\"'").replace("\\", "")
                if k.strip() and v and not os.environ.get(k.strip()):
                    os.environ[k.strip()] = v
    except OSError:
        pass

_load_env()
API_KEY = os.getenv("GEMINI_API_KEY", "").strip()
MODEL = (os.getenv("GEMINI_MODEL", "") or "gemini-flash-latest").strip()
# Tried in order if the configured model is unknown to the API (HTTP 404). "-latest" aliases keep working as models are retired.
FALLBACK_MODELS = ["gemini-flash-latest", "gemini-2.5-flash", "gemini-2.5-flash-lite", "gemini-2.0-flash", "gemini-flash-lite-latest"]
_working = {"model": None, "search": True}

class Turn(BaseModel):
    role: str
    text: str

class ChatIn(BaseModel):
    message: str
    history: Optional[List[Turn]] = None

SYSTEM = "You are ORBIT-AI, an expert space-science assistant. Answer questions across astronomy, astrophysics, spacecraft, satellites and orbits, orbital traffic, space debris, conjunctions, space weather, solar flares and CMEs, GNSS and NavIC, ISRO, NASA, ESA, missions, planetary science, Earth observation, space policy, law, history, and the space economy. Be clear, helpful, and accurate. For current/recent facts, use Google Search grounding and provide source links when available. Distinguish verified facts from estimates and explain uncertainty. Do not invent sources or data."

@app.get("/")
def home():
    return FileResponse(os.path.join(BASE, "index.html"))

@app.get("/health")
def health():
    return {"ok": True, "service": "ORBIT-AI", "model": _working["model"] or MODEL, "key_configured": bool(API_KEY)}

@app.post("/api/chat")
async def chat(data: ChatIn):
    if not API_KEY:
        raise HTTPException(500, "GEMINI_API_KEY is not set. Delete the .env file and relaunch Start_ORBIT.command to enter it again.")
    if not data.message.strip():
        raise HTTPException(400, "Please enter a message.")
    contents = []
    for t in (data.history or [])[-20:]:
        if t.text.strip():
            contents.append({"role": "user" if t.role == "user" else "model", "parts": [{"text": t.text}]})
    contents.append({"role": "user", "parts": [{"text": data.message}]})
    base_payload = {
        "system_instruction": {"parts": [{"text": SYSTEM}]},
        "contents": contents,
        "generationConfig": {"temperature": 0.35},
    }
    models = []
    for m in [_working["model"], MODEL] + FALLBACK_MODELS:
        if m and m not in models:
            models.append(m)

    async def call(client, model, use_search):
        payload = dict(base_payload)
        if use_search:
            payload["tools"] = [{"google_search": {}}]
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
        return await client.post(url, headers={"x-goog-api-key": API_KEY, "Content-Type": "application/json"}, json=payload)

    # Each model (and Google Search grounding) has its own quota/availability. Try combinations until one answers.
    combos = []
    if _working["model"]:
        combos.append((_working["model"], _working["search"]))
    for m in models:
        for use_search in (True, False):
            if (m, use_search) not in combos:
                combos.append((m, use_search))

    response, result, last_err, last_status = None, {}, None, None
    try:
        async with httpx.AsyncClient(timeout=90) as client:
            for model, use_search in combos:
                response = await call(client, model, use_search)
                try:
                    result = response.json()
                except ValueError:
                    result = {}
                if response.status_code < 400:
                    _working["model"], _working["search"] = model, use_search
                    break
                last_status = response.status_code
                last_err = result.get("error", {}).get("message", f"HTTP {response.status_code}")
                # quota/rate limit, unknown model, tool not allowed, or temporary overload -> try the next option
                if response.status_code in (400, 404, 429, 500, 503) and not (
                    response.status_code == 400 and "api key" in last_err.lower()
                ):
                    _working["model"] = None
                    continue
                break
    except httpx.RequestError as e:
        raise HTTPException(502, f"Could not reach Gemini API: {e}")
    if response.status_code >= 400:
        if last_status == 429:
            raise HTTPException(429, "Your Gemini API key has run out of free quota for every model tried. Wait a minute and try again, "
                                     "or create a fresh key at https://aistudio.google.com/apikey (use a project with quota or billing enabled). "
                                     "Google says: " + str(last_err))
        raise HTTPException(response.status_code if response.status_code != 404 else 502, str(last_err))
    candidate = (result.get("candidates") or [{}])[0]
    parts = ((candidate.get("content") or {}).get("parts") or [])
    answer = "\n".join(p.get("text", "") for p in parts if p.get("text") and not p.get("thought")).strip()
    metadata = candidate.get("groundingMetadata") or {}
    sources = []
    for chunk in metadata.get("groundingChunks", []):
        web = chunk.get("web") or {}
        if web.get("uri") and not any(s["url"] == web["uri"] for s in sources):
            sources.append({"url": web["uri"], "title": web.get("title") or web["uri"]})
    if not answer:
        answer = "I couldn't produce an answer this time. Please try again."
    return {"reply": answer, "sources": sources[:6]}
