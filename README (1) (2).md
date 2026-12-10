# TEAM SHIELD

**ASTRA 2026** (ANTERiX, VIT Bhopal University)

---

## Team Members

| Name | Enrollment No. |
|---|---|
| Dhavanya Joshi | 26BCE10253 |
| Tanmay Shrivas | 26BCE10603 |
| Paarsh Mittal | 26BAI10221 |
| Abeer Shrivastav | 26BAI10014 |

---

## Project Overview

Our project, **Ghost Signal**, is a module of the ORBIT·AI / Brahmand orbital mission-control dashboard that makes invisible satellite-signal disruption visible, explainable and actionable.

## Problem Statement

Solar storms, ionospheric scintillation and heavy rain weaken satellite links over India, yet nothing visibly breaks. Operators only get raw indices (Kp, S4, X-ray flux), with no region-wise view of where signals degrade, why, and what to do about it.

Systems at risk: **NavIC / GNSS**, **GEO satcom (INSAT / GSAT)**, **aviation corridors**, and **power-grid / telecom timing**.

## Our Solution

The **Ghost Signal Detector** turns raw space-weather and atmospheric data into something an operator can read at a glance.

- **Animated signal path:** Ground Station > Atmosphere > Satellite > Receiver. The beam colour shows link health: blue (healthy), yellow (weakening), orange (interference), red (critical).
- **India risk map:** click any region to see its estimated risk, likely cause and mitigation.
- **Show Invisible Disruption:** darkens the map, draws satellite links, and glows disturbed regions tagged with their likely cause.
- **Controls:** atmosphere sliders, presets, and an AUTO mode that animates changing conditions.
- **Impact advisories:** NavIC / GNSS, GEO C-band and rain-fade alerts with suggested actions.
- **ORBIT·AI assistant:** a space-science chatbot with Google Search grounding.

> Risk values are a modelled estimate, not an operational forecast.

## Innovation

1. **Invisible made visible:** raw indices become colour-coded link health.
2. **Cause plus action:** every region gets a likely cause and a mitigation, not just a number.
3. **Live or what-if:** real feeds, plus storm scenarios on sliders.
4. **AI co-pilot:** Gemini with Google Search grounding.

## Tech Stack

| Layer | Technology |
|---|---|
| 3D orbital globe | Three.js |
| Orbit propagation | satellite.js (SGP4) |
| India risk map | Leaflet |
| Space weather | NOAA SWPC (Kp, solar wind, X-ray flux) |
| Satellite orbits | CelesTrak (TLE data) |
| Rain / weather | Open-Meteo |
| Launch data | Launch Library 2 |
| Backend | Python, FastAPI, httpx, uvicorn |
| AI | Google Gemini API with Google Search grounding |

## How It Works

```
INPUTS                    GHOST ENGINE                   OUTPUTS
NOAA SWPC          -->    Scintillation, iono delay  --> 3D orbital globe
CelesTrak                 Rain fade, flare absorption    Animated signal path
Open-Meteo                Risk score per region          India risk map
Launch Library            Cause and mitigation           Operational advisories

AI layer: browser > local FastAPI server > Gemini with Google Search
```

The Gemini API key stays on the local server and is never embedded in `index.html`.

## Project Structure

```
orbit_site/
  index.html            Front-end dashboard (single file)
  server.py             FastAPI backend (serves the page, /health, /api/chat)
  requirements.txt      Python dependencies
  Start_ORBIT.bat       Windows launcher
  Start_ORBIT.command   macOS launcher
  README.txt            Quick-start notes
```

## Getting Started

**Requirements:** Python 3 and an internet connection (needed for first setup and live data), plus a Gemini API key from <https://aistudio.google.com/apikey>.

### Windows
1. Install Python 3 from python.org (tick "Add python.exe to PATH").
2. Extract the ZIP and open the `orbit_site` folder.
3. Double-click `Start_ORBIT.bat`.
4. On first launch, paste your Gemini API key when asked (input is hidden).
5. Your browser opens <http://127.0.0.1:8787>. Keep the black window open while using the app.

If SmartScreen warns, choose **More info > Run anyway**.

### macOS
1. Extract the ZIP and open the `orbit_site` folder.
2. Double-click `Start_ORBIT.command` (if blocked: right-click > **Open**).
3. On first launch, enter your Gemini API key when prompted.
4. The launcher installs dependencies, starts the backend, and opens <http://127.0.0.1:8787>. Keep Terminal open.

### Manual start (any OS)
```bash
cd orbit_site
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
echo "GEMINI_API_KEY=your_key_here" > .env
python -m uvicorn server:app --host 127.0.0.1 --port 8787
```

Then open <http://127.0.0.1:8787>. The Ghost Signal view is at <http://127.0.0.1:8787/#ghost>, or use the **GHOST SIGNAL** button in the top bar.

### Next time
Run the same launcher again. The key is saved locally in a hidden `.env` file.

To stop, press `Ctrl + C` in the terminal window.

## Using Ghost Signal

1. Open the **GHOST SIGNAL** tab.
2. Move the atmosphere sliders, pick a preset, or leave **AUTO** on.
3. Watch the beam colour change along the signal path.
4. Click a region on the India map for its risk, cause and mitigation.
5. Press **SHOW INVISIBLE DISRUPTION** to see all disturbed regions at once.

## Troubleshooting

- **Chatbot says the key is missing:** delete the `.env` file and relaunch the launcher to enter the key again.
- **Quota or rate-limit error:** wait a minute, or create a fresh key in Google AI Studio.
- **macOS blocks the launcher:** right-click > **Open**.
- **Startup fails:** keep the terminal open and read the error shown there.

## Security

- The API key is stored only in a local `.env` file and never in `index.html`.
- Do not share the `.env` file or the project folder with your key inside it.
- If a key was ever pasted into a chat, revoke it and generate a new one.

## Future Scope

- Calibrate with real NavIC receiver data
- Push alerts to operators
- Mobile-friendly field view

---
## Before Starting the project apply an API key in the cmd by running START_ORBIT. To make the project to work properly.

*Team Shield, ASTRA 2026.*
