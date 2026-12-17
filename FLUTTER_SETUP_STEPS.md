# Flutter Setup — Quick Command Steps

## Install Flutter SDK (Windows)

```powershell
# 1. Download Flutter SDK
cd ~
curl -L https://storage.googleapis.com/flutter_infra_release/stable/3.22.0/windows/flutter_stable_3.22.0-windows-64-bit.zip -o flutter.zip

# 2. Extract to a permanent location
# Example: C:\Users\<you>\flutter
Expand-Archive flutter.zip C:\Users\<you>\flutter

# 3. Add to PATH (PowerShell)
$env:PATH += ";C:\Users\<you>\flutter\bin"

# 4. Verify installation
flutter doctor
# Expected: Flutter version printed, some warnings about Android/Chrome are OK

# 5. Accept Android licenses (if building for Android)
flutter doctor --android-licenses
```

## Create Flutter Project & Get Dependencies

```powershell
# 1. Navigate to your project folder
cd C:\Users\mikem\OpenBot\Projects\BizBot\MybusinessBot\MybusinessBot

# 2. Create/flutter initialize (if not already done)
flutter create .

# 3. Install Dart dependencies
flutter pub get
```

## Build Windows Executable (Release)

```powershell
# 1. Build the Windows release
flutter build windows --release

# 2. Output location:
#    build\windows\x64\Release\runner\

# 3. Create run.bat in the runner folder
notepad run.bat
# Paste exact text:
@echo off
expodite_swarm.exe
pause

# 4. User launches: double-click run.bat
#    → First launch shows security warning
#    → Click "More info" → "Run anyway"
#    → BizBot app starts
```

## Test Mode (No Real Payments)

```powershell
# Run in test mode — $1.00 Venmo payment is skipped
flutter run -d windows
```

## Verify Data-Driven Architecture

1. Find a price in `configuration_bundle.json` (e.g., lawn mowing price under landscaping)
2. Change the price value
3. Save the JSON
4. Hot-restart the app (press `r` in terminal, or click hot-restart arrow)
5. Confirm the app now shows the new price

**— eXOh, these steps get BizBot running on Windows. No Flutter SDK needed by the end user after build.**