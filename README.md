# Neurofade 🧠

Neurofade is an AI-driven digital wellbeing app built in Flutter. It is designed to aggressively combat social media addiction using psychological friction. Instead of completely locking apps (which users often bypass), Neurofade makes the experience natively frustrating.

## Features

- **Progressive Wash Out (Grayscale):** The screen gets excessively washed out with a dull grey overlay when usage limits are exceeded.
- **Scroll Resistance:** Adds artificial sluggishness when detecting heavy scrolling on specific blocked apps.
- **Volume Silencing:** Aggressively drops media volume to `0.0` once the intervention triggers, cutting off addictive audio from Reels/Shorts.
- **Random Touch Spikes (Lag):** Simulates a broken/laggy phone by occasionally eating touches, making usage frustrating.

## Important Note For Running This Project Locally

Android Studio recently released "Android Gradle Plugin (AGP) 8.0+", which forcibly requires older Flutter plugins to declare a `namespace` in their `build.gradle`, or else the build completely crashes with a `Namespace not specified` error.

Because we use a few older background-listener libraries (`device_apps` and `perfect_volume_control`), **your first Android build will likely fail on your local machine.**

### How to Fix The Gradle Crash (Do this once!):
To bypass the crash, you just need to run this small script in your terminal to automatically inject the missing namespace tags into your Mac's global Flutter cache. 

Open your terminal and paste this:

```bash
export PUB_CACHE="$HOME/.pub-cache"
if [ ! -d "$PUB_CACHE" ]; then export PUB_CACHE="$HOME/development/flutter/.pub-cache"; fi
find "$PUB_CACHE/hosted" -path "*/device_apps-*/android/build.gradle" -exec sed -i '' 's/android {/android {\n    namespace "com.g123k.deviceapps"/g' {} +
find "$PUB_CACHE/hosted" -path "*/perfect_volume_control-*/android/build.gradle" -exec sed -i '' 's/android {/android {\n    namespace "com.example.perfect_volume_control"/g' {} +
```

*(If you are on Windows, you will need to manually open the `build.gradle` of those two packages in your `C:\Users\Name\AppData\Local\Pub\Cache\` folder and add the `namespace` inside the `android {` block).*

After running that fix, you can run:
```bash
flutter pub get
flutter run
```
And it will compile perfectly!

## Permissions
When installing on an emulator or physical device, you must manually go to Android Settings and enable:
1. **Accessibility Services** -> Neurofade (allows the app to monitor foreground apps).
2. **Special App Access** -> **Display Over Other Apps** (allows the intervention fade).
