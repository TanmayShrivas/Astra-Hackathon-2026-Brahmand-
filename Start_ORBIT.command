#!/bin/bash
# Double-click launcher for ORBIT·AI. Installs dependencies, remembers the key locally,
# starts the local backend, and opens the chat automatically.
set -Eeuo pipefail
cd "$(dirname "$0")"

PORT=8787
URL="http://127.0.0.1:${PORT}"
ENV_FILE=".env"

fail() {
  printf "\nORBIT·AI could not start: %s\n" "$1" >&2
  echo "This Terminal window will stay open so you can read the error."
  read -r -p "Press Return to close... " _ || true
  exit 1
}

command -v python3 >/dev/null 2>&1 || fail "Python 3 is not installed. Install Python 3 from python.org, then try again."

# If already running, reuse it rather than starting a second copy.
if curl -fsS "${URL}/health" >/dev/null 2>&1; then
  echo "ORBIT·AI is already running. Opening the chat..."
  open "$URL"
  exit 0
fi

if lsof -nP -iTCP:${PORT} -sTCP:LISTEN >/dev/null 2>&1; then
  fail "Port ${PORT} is already occupied by another program. Close that program or change PORT in this launcher."
fi

echo "Checking Python environment..."
if [ ! -x ".venv/bin/python" ]; then
  python3 -m venv .venv || fail "Could not create the Python environment. Check that Python 3 and its venv module are installed."
fi

# Install/repair dependencies automatically. Keep output visible if something fails.
echo "Installing/checking chatbot dependencies (first launch may take a minute)..."
".venv/bin/python" -m pip install --disable-pip-version-check -q --upgrade pip || fail "Could not update pip. Check your internet connection."
".venv/bin/python" -m pip install --disable-pip-version-check -q -r requirements.txt || fail "Could not install requirements. Check your internet connection and requirements.txt."

# Ask for the key once and save it only on this Mac in a private local .env file.
if [ ! -f "$ENV_FILE" ] || ! grep -q '^GEMINI_API_KEY=.' "$ENV_FILE"; then
  echo ""
  echo "Enter your NEW Gemini API key. Input is hidden."
  read -r -s -p "Gemini API key: " API_KEY
  echo
  [ -n "$API_KEY" ] || fail "No API key was entered."
  umask 077
  printf 'GEMINI_API_KEY=%q\n' "$API_KEY" > "$ENV_FILE"
  unset API_KEY
  chmod 600 "$ENV_FILE"
fi

# Older versions saved a model name that does not exist (gemini-3.8-flash); drop it so the server picks a valid one.
if grep -q '^GEMINI_MODEL=.*3\.8' "$ENV_FILE" 2>/dev/null; then
  grep -v '^GEMINI_MODEL=' "$ENV_FILE" > "$ENV_FILE.tmp" && mv "$ENV_FILE.tmp" "$ENV_FILE" && chmod 600 "$ENV_FILE"
fi

# Load the saved key and model for the backend process.
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a
export GEMINI_MODEL="${GEMINI_MODEL:-gemini-flash-latest}"

# Ensure API key is present before opening the UI.
[ -n "${GEMINI_API_KEY:-}" ] || fail "GEMINI_API_KEY is missing from .env. Remove .env and relaunch to enter it again."

echo "Starting ORBIT·AI at ${URL} ..."
echo "Your API key stays in this folder's private .env file and is not placed in the webpage."

# Open browser only after the backend reports healthy; then keep this Terminal window
# attached to the server so macOS does not terminate the process.
".venv/bin/python" -m uvicorn server:app --host 127.0.0.1 --port "$PORT" --log-level info &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2>/dev/null || true' EXIT INT TERM

for i in $(seq 1 40); do
  if curl -fsS "${URL}/health" >/dev/null 2>&1; then
    echo "ORBIT·AI is ready. Opening your browser..."
    open "$URL"
    wait "$SERVER_PID"
    exit $?
  fi
  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    wait "$SERVER_PID" || true
    fail "The chatbot server exited during startup. Read the error above."
  fi
  sleep 0.5
done
fail "The server did not become ready in 20 seconds. Check the messages above."
