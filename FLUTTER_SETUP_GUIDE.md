# Flutter Setup Guide — Ubuntu 22.04 + nemoClaw

**Generated:** Sat Dec 12 2026

**Purpose:** Get Claude's expodite_swarm Flutter project running on your environment.

**Status:** Guide for SDK installation, project setup, and test-mode execution.

---

## --- STEP 1: Install Flutter SDK ---

1. **Download Flutter SDK:**
   ```bash
   cd ~
   curl -L https://storage.googleapis.com/flutter_infra_release/stable/3.22.0/linux/flutter_stable_3.22.0-linux-64-bit.tar.xz -o flutter.tar.xz
   ```

2. **Extract:**
   ```bash
   tar -xJf flutter.tar.xz
   ```

3. **Add to PATH:**
   ```bash
   export PATH="$HOME/flutter/bin:$PATH"
   ```

4. **Verify:**
   ```bash
   flutter doctor
   ```
   *Expected: warnings about Android Studio/chrome, but Flutter version should print.*

---

## --- STEP 2: Create Platform Folders & Get Dependencies ---

```bash
cd expodite_swarm          # (your unzipped project folder)
flutter create . --platforms=android,ios,windows,macos
flutter pub get
```

**Output:** Platform folders generated (`android/`, `ios/`, `windows/`, `macos/`); `pubspec.yaml` updated; `.dart_tool/` created.

**If `flutter doctor` shows issues:** Address them (accept Android licenses: `flutter doctor --android-licenses`; install Chrome for iOS simulator support).

---

## --- STEP 3: Run in Test Mode (No Real Payments) ---

```bash
flutter run -d windows     # runs on Windows device/emulator
# OR: flutter run -d linux   # runs on Linux desktop
# OR: specify an emulator ID: flutter run -d <emulator_id>
```

**What this does:** Launches the app in **test mode** — the $1.00 Venmo payment is skipped, allowing you to test the full onboarding flow without actual transactions.

**The test-mode flow you can verify:**
1. **Splash screen** → **Business type selector** (landscaping / home cleaning / consulting)
2. **"$1.00 Purchase" screen** (test mode: taps "Purchase" → skips to provisioned)
3. **"Provisioned!" screen with 7-day checklist**
4. **7-step onboarding wizard** (calendar, invoice template, service definitions, approval gates, training scheduling)
5. **4-tab Home** (Dashboard / Payments / Emails / Profile)

**Test mode confirmation:** Settings screen shows "Test mode: ON" — you can add LLM key, SendGrid key, Stripe Payment Links or leave as-is.

---

## --- STEP 4: Verify Data-Driven Architecture ---

**Once the app is running, confirm that changing prices in `configuration_bundle.json` changes the app** (the architectural intent):

1. Find a price in the JSON (e.g., "Lawn mowing: $50–$100" under landscaping)
2. Change it to "$60–$110" (or any value)
3. Save the JSON
4. **Hot-restart** the Flutter app (press `r` in the terminal, or click the hot-restart arrow)
5. **Confirm** the app now shows the new price for lawn mowing

**If this passes:** The core data-driven architecture is validated — the app reads all services/prices/approval gates/LLM prompts/email texts/checklist from `configuration_bundle.json` at startup.

---

## --- STEP 5: Build Windows Distribution (ZIP + run.bat) — No SDK Needed for User ---

```bash
flutter build windows --release
```

**Output:** `build\windows\x64\Release\runner\` folder containing:
- `expodite_swarm.exe` (the executable)
- `expodite_swarm.dll` + ~20+ other DLLs (graphics, localization, C runtime, etc.)
- `icudtl.dat` (date/number formatting)

**Create `run.bat` in the SAME folder:**
```batch
@echo off
expodite_swarm.exe
pause
```

**ZIP the entire folder** as `expodite_swarm_windows.zip`.

**User instructions:** "Unzip the file. Double-click `run.bat` (or `expodite_swarm.exe`). First launch may show a security warning — click 'More info' → 'Run anyway.'"

**Result:** User unzips + clicks — app launches. **No Flutter SDK needed by the user.**

---

## --- STEP 5: Add Real Keys (Optional) ---

**Settings screen** where you can add:
- **LLM API key** — for real LLM prompt execution (offline fallbacks built into the app if unset)
- **SendGrid key** — for actual email sending (without it, emails become "Ready" and open your mail app on Send)
- **Stripe Payment Links** — paste the URLs for $20/hr, $50 audit, and full swarm upsells (Stripe `flutter_stripe` doesn't support Windows/macOS; prototype uses browser-based Payment Links confirmed manually)

**If no keys are set:** App runs entirely in test mode with offline fallback text built from bundle fields.

---

## **TROUBLESHOOTING QUICK REFERENCE**

| Issue | Fix |
|-------|-----|
| `flutter: command not found` | Ensure Flutter `bin` folder is in PATH; restart terminal |
| `Error: Unable to locate java` | Install OpenJDK: `sudo apt install default-jdk` |
| `Error: Unable to locate dart` | Run `flutter precache`; ensure PATH is set correctly |
| `Doctor warns about Android licenses` | Run `flutter doctor --android-licenses` and accept all |
| App launches but is blank / crashes immediately | Run `flutter pub get` again; ensure `configuration_bundle.json` is in `assets/` (per pubspec.yaml) |
| Hot-restart doesn't reflect JSON changes | Run `flutter clean` then `flutter run`; ensure JSON file hasn't been moved |

---

## **EXPECTED TIMELINE**

| Activity | Time |
|----------|------|
| Flutter SDK install (if not present) | 15–30 min |
| `flutter create` + `flutter pub get` | 2–5 min |
| `flutter run -d windows` (test mode) | 1 min to launch |
| Validate data-driven flow (change JSON price) | 5 min |
| Build release + ZIP + run.bat | 5–10 min |
| **Total time to running app** | **~30–45 min** (from a clean start) |

---

**— eXOh, guide complete. Next: run the setup commands on your Ubuntu environment, or let me know if you hit any step errors.**
