ORBIT·AI — Signal-to-Satellite site with chatbot (Windows and macOS)

START ON WINDOWS
1. Install Python 3 from python.org if you do not have it (tick "Add python.exe to PATH").
2. Extract the ZIP (right-click > Extract All), open the orbit_site folder.
3. Double-click Start_ORBIT.bat.
4. On the first launch only, paste your Gemini API key when asked (it is hidden) and press Enter.
5. Your browser opens http://127.0.0.1:8787 automatically. Keep the black window open while chatting.
If Windows SmartScreen warns: More info > Run anyway.

START ON MAC
1. Extract the ZIP into Downloads.
2. Open the extracted orbit_site folder.
3. Double-click Start_ORBIT.command.
4. On the first launch only, enter your NEW Gemini API key when prompted.
5. The launcher installs/checks dependencies, starts the local backend, waits for it to become healthy, and opens http://127.0.0.1:8787 automatically.
6. Keep the Terminal window open while chatting. Closing it stops the local backend.

NEXT TIME
Double-click Start_ORBIT.bat (Windows) or Start_ORBIT.command (Mac) again. Your key is saved locally in the hidden .env file and you will not need to enter it again.

STOP
Press Control+C in the Terminal window running ORBIT·AI.

SECURITY
The API key is stored locally in .env with restricted file permissions and is never embedded in index.html. Do not share the .env file or the folder with anyone. If your previous key was pasted into a chat, revoke it and use a newly generated key.

TROUBLESHOOTING
If macOS blocks the launcher: right-click Start_ORBIT.command > Open.
If startup fails, keep Terminal open and read/copy the error shown there.
Python 3 and an internet connection are required for the first setup.


GHOST SIGNAL TAB (new)
Open the GHOST SIGNAL button in the top bar (or http://127.0.0.1:8787/#ghost).
- Animated path: Ground Station > Atmosphere > Satellite > Receiver. Beam colour: blue healthy, yellow weakening, orange interference, red critical.
- Move the atmosphere sliders, pick a preset, or leave AUTO on to watch conditions change.
- Click any region on the India map for its estimated risk, likely cause and mitigation.
- SHOW INVISIBLE DISRUPTION darkens the map, draws satellite links, glows disturbed regions and tags each one with its likely cause.
Risk values are a modelled estimate, not an operational forecast.
