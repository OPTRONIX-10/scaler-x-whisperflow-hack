# Bolkar (बोलकर)

**Apply for government schemes by speaking, not by reading or typing.**

## Repositories

| Project | What it does | Built with | Code |
| --- | --- | --- | --- |
| Backend | Conversation, language understanding, OCR, eligibility rules, audit log | Python, FastAPI, SQLite | [bolkar_backend](https://github.com/OPTRONIX-10/bolkar_backend) |
| Citizen app | Voice-first app with one big microphone button | Flutter, GetX | [bolkar_mobile](https://github.com/OPTRONIX-10/bolkar_mobile) |
| Officials' dashboard | Publish schemes and review applications | React, TypeScript, Vite | [bolkar_web](https://github.com/OPTRONIX-10/bolkar_web) |

Each repository has its own README with setup, structure and limits.

## The problem

Many people who most need government schemes cannot easily use the forms. Picture a sixty-five year old woman
in rural Uttar Pradesh applying for the old-age pension. She may not read well or see small text. She speaks
Hindi mixed with English, in a noisy home. If one paper is out of date, she may never learn why her
application stopped.

## The solution

Bolkar asks one short question at a time, aloud and in large text. She answers in her own words. It repeats
each answer, reads her documents, checks the rules and explains any problem in plain language. If an official
needs a correction, she hears the reason and can fix it by voice.

| She says | Bolkar understands |
| --- | --- |
| "Sattar saal" / "सत्तर साल" | Age 70 |
| "Dedh lakh" / "डेढ़ लाख" | ₹1,50,000 |
| "Do lakh se kam" | Too vague, so it asks for the exact amount |
| "Nahi, umar badlo" | Goes back to the age question |
| "Haan, submit karo" | Submits, after a mock OTP |

## What it does

**For citizens**
- Hindi, English and Hinglish, with a live transcript.
- Nothing is saved without a spoken or tapped confirmation.
- If it cannot hear clearly, it asks again, then offers large buttons.
- Documents from mock DigiLocker, a photo, or the camera with spoken guidance.
- Gently asks which is right when a document and an answer differ.
- Speaks the official's decision, the reason and the next step.

**For officials**
- Uploads a form and an eligibility PDF to get an editable draft scheme.
- Reviews and publishes it. Published fields become the citizen's questions.
- Sees applications as Eligible, Needs correction or Not eligible, with the failed rule and its document.
- Approves, rejects or requests a correction, and previews what the citizen will hear.

## Architecture

```mermaid
flowchart LR
    C[Citizen app<br/>Flutter] -- speech and taps --> B[Backend<br/>FastAPI]
    B -- one prompt per screen --> C
    O[Officials' dashboard<br/>React] -- schemes and decisions --> B
    B -- applications and failed rules --> O
    B --> R[Deterministic rules]
    B --> L[Hindi and Hinglish parser]
    B --> D[Local OCR]
    B --> S[(SQLite and audit log)]
    B -. optional key .-> A[Claude]
    B -. optional key .-> V[Sarvam speech]
```

**Design choices**
- **Rules decide, not AI.** Eligibility is plain, tested code. AI may only suggest a value, which is format-checked
  and confirmed by the citizen.
- **The backend owns the conversation.** The app has one screen that renders any prompt, so a new scheme needs no
  app update.
- **Works without keys.** Local parsing, OCR and keyword extraction run when no AI key is set.
- **Privacy.** Document photos are read in memory and never saved. Audit entries mask identity and account numbers.

## Run it with Docker

Needs only Docker with Compose, and an internet connection for the first build, which takes several minutes.

```bash
git clone https://github.com/OPTRONIX-10/scaler-x-whisperflow-hack.git
cd scaler-x-whisperflow-hack
docker compose up --build
```

| Open | What you see |
| --- | --- |
| http://localhost:3000 | Citizen app |
| http://localhost:3000/officials/ | Officials' dashboard, access code `block-office-demo` |

**No keys and no `.env` file are needed.** Without keys, the app uses the browser's speech, local OCR and keyword
extraction. To try Sarvam or Claude, copy `.env.example` to `.env` and fill in a key.

Use Chrome and allow the microphone. Browsers allow the microphone only on `localhost` or HTTPS; elsewhere, every
step can still be tapped. Spoken answers in Chrome can take about six seconds to register.

Compose builds the latest `master` of the three repositories above. `docker compose down -v` stops everything and
clears the demo data.

```text
docker-compose.yml         The app on port 3000, and the backend
docker/app.Dockerfile      Builds the citizen app and dashboard, served by nginx
docker/backend.Dockerfile  Builds the API
docker/bundle-fonts.sh     Bundles the Hindi font into the app
docker/nginx.conf          Puts the app, dashboard and API on one port
.env.example               Optional settings
```

## Run it without Docker

Needs [uv](https://docs.astral.sh/uv/), Node.js 22.12+, and Flutter with Dart 3.13.7+. Use one terminal for each.

**1. Backend**

```bash
git clone https://github.com/OPTRONIX-10/bolkar_backend.git
cd bolkar_backend
uv sync
uv run bolkar-backend
```

**2. Dashboard**

```bash
git clone https://github.com/OPTRONIX-10/bolkar_web.git
cd bolkar_web
npm install
npm run dev
```

Open http://localhost:5173, access code `block-office-demo`.

**3. Citizen app in Chrome**

```bash
git clone https://github.com/OPTRONIX-10/bolkar_mobile.git
cd bolkar_mobile
flutter pub get
flutter run -d chrome --web-port 5180
```

For an Android phone on USB, run `adb reverse tcp:8000 tcp:8000`, then `flutter run`.

## Three-minute demo

The demo application belongs to Kamla Devi, a fictional citizen whose income certificate has expired.

1. **Dashboard:** press **Reset demo application**. Kamla Devi is under *Needs correction*, with the failed rule
   and its document.
2. **Citizen app:** press **Demo: Kamla Devi**. She hears that the officer is checking.
3. **Dashboard:** open her application and press **Request correction**. Her screen changes and speaks the reason.
4. **Citizen app:** say "haan", "DigiLocker", "haan", "sahi hai". Say "haan" for each of the three review sections,
   then "haan, submit karo", then the OTP on screen. Every step can also be tapped.
5. **Dashboard:** she is now under *Eligible*.
6. **Citizen app:** press **स्थिति सुनें** (hear status).
7. **Dashboard:** approve. She hears the result.

## What is real and what is mocked

| Part | Status |
| --- | --- |
| Conversation, Hindi/Hinglish parsing, eligibility rules, cross-checks, correction loop | Working and tested |
| Speaking and listening | Uses the device's own speech engines |
| Document reading | Local OCR (RapidOCR), tested on clean English samples |
| Scheme PDF extraction | Keyword-based without an AI key; pension-style forms only |
| Sarvam speech, Claude understanding | Integrated, not yet run with real keys |
| DigiLocker, OTP, government submission | Mocked |
| Aadhaar | Length check only, no verification |

**Testing:** 107 backend tests and 6 Flutter tests. In the Docker build, a full new application and the whole correction
loop, through resubmission and approval, were run in Chrome with scripted Hindi speech.

**Known limits:** real sign-in and encryption are not built, real microphone speech has not been formally tested,
and OCR will struggle with Hindi-only papers and real Aadhaar layouts. A live camera test missed an issue date.
A value missing from a document can cause its cross-check to be skipped. Use fictional data only.

## What is next

- Fix skipped cross-checks and improve OCR for Hindi documents and real Aadhaar layouts.
- Test Sarvam and Claude with real keys, and with elderly users in noisy homes.
- A natural AI voice that sounds the same on every phone.
- Real sign-in, encrypted storage and official DigiLocker access.
- More states, schemes and Indian languages.
