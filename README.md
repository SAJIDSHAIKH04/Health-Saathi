# Health Saathi

An offline-first Flutter app providing animated first-aid/medical procedures
and medicine information, with an AI assistant, in 6 languages
(English, Hindi, Marathi, Gujarati, Tamil, Telugu).

> ⚠️ **Educational tool only.** Health Saathi does not diagnose and is not a
> substitute for professional medical care. All content in this repository
> must be reviewed by licensed medical professionals before real-world use.

## Getting started

```bash
flutter pub get
flutter run
```

Run tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

## Project layout

See `lib/` for the app. Key entry points:

- `lib/main.dart` — app bootstrap (Hive, easy_localization, Riverpod)
- `lib/router.dart` — go_router routes, gated by the disclaimer screen
- `lib/data/` — the static, bundled medicine & procedure databases
- `lib/services/ai_medical_agent.dart` — cache → local match → backend →
  fallback resolution chain
- `backend/` — optional Node.js/Express server for Anthropic-powered intent
  classification (the app works fully offline without it)

## Content included in this starter

- **18 procedures** spanning every required category (Emergency, First Aid,
  Chronic, Infant Care, Preventive) — CPR, choking, heart attack, stroke,
  severe bleeding, electric shock, poisoning, burns, fractures, wound care,
  head injury, eye injury, asthma attack, diabetic emergency, seizure,
  infant choking, infant CPR, and hand washing.
- **12 medicines** across all required categories (pain relievers,
  antibiotics, cardiovascular, respiratory, digestive, mental health,
  diabetes, allergy).
- **6 fully localized UI string files** (`assets/i18n/*.json`).
- **87 placeholder Lottie animation files** (minimal valid, empty
  animations) at every path referenced by the procedure/medicine
  databases, so the app runs end-to-end out of the box. Every animation
  widget also gracefully falls back to an icon if an asset is missing or
  fails to parse — swap in real Lottie exports at the same paths whenever
  they're ready, no code changes required.

## Extending to the full 40+ procedure library

Every procedure follows the exact same shape
(`lib/models/procedure_step.dart`: `MedicalProcedure` + `ProcedureStep`).
To add a new one:

1. Add a new `MedicalProcedure(...)` entry to
   `lib/data/medical_procedures_database.dart`.
2. Add its Lottie asset paths under `assets/animations/<category>/` (or
   point at placeholders until real animations are ready).
3. If you're running the optional backend, mirror the same id in
   `backend/src/procedures-data.js` and `KNOWN_GUIDE_IDS` in
   `backend/src/ai-medical-routes.js`.
4. Add matching keyword entries to `lib/services/chatbot_engine.dart` for
   each supported language so the AI agent's offline matcher can find it.

Nothing else in the app needs to change — search, chat, the AI agent,
caching, and the procedure viewer all work generically off this database.

## Backend (optional)

```bash
cd backend
cp .env   # add your ANTHROPIC_API_KEY
npm install
npm start
```

Without `ANTHROPIC_API_KEY` set, the backend still runs and falls back to
simple keyword classification — useful for local testing without a key.
The Flutter app's `ApiClient` defaults to `http://localhost:3000` and can be
overridden with `--dart-define=API_BASE_URL=https://your-backend`.

## Before shipping to real users

- [ ] Have all medical content (procedures, dosages, warnings,
      contraindications, interactions) reviewed and signed off by licensed
      medical/pharmacy professionals, in every supported language.
- [ ] Replace placeholder Lottie files with real, medically-reviewed
      animations.
- [ ] Load-test the optional backend and add rate limiting / auth if it
      will be exposed publicly.
- [ ] Confirm the emergency number (108) is correct for every region the
      app will be used in, and consider making it configurable.
