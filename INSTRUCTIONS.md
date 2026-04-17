# Guide: Implementing and Testing NeuroFade on your Android Phone

Since you have an Android phone, you can now run and verify the app. Follow these steps to get everything working.

## 1. Prerequisites
- **Flutter SDK**: Ensure Flutter is installed (`flutter doctor`).
- **USB Debugging**: Enable "Developer Options" and "USB Debugging" on your Android phone.
- **Connect**: Plug your phone into your computer.

## 2. Setting Up
Run the following commands in your terminal at the root of the project:

```powershell
# Get dependencies
flutter pub get

# (Optional) Check for issues
flutter analyze
```

## 3. Running the App
To start the app on your connected phone:

```powershell
flutter run
```

> [!IMPORTANT]
> **Usage Access Permission**:
> When you first open the app, it will try to fetch screen time data. Android requires you to manually grant "Usage Access".
> 1. Go to your Phone's **Settings**.
> 2. Search for **Usage Access** or **Special App Access**.
> 3. Find **NeuroFade** in the list and toggle it **ON**.

## 4. How to Test
We have added a test suite to verify the code logic without needing the phone.

### Run Unit Tests
This checks if the internal calculations (like screen time hours) are correct.
```powershell
flutter test test/app_state_test.dart
```

### Manual Testing on Phone
1. **Onboarding**: Go through the setup and select your distracting apps.
2. **Persistence**: Close the app and reopen it. Verify your settings are still there.
3. **Insights**: Check the Insights tab. It should show your real app usage (after granting Usage Access).

## 5. Implementation Notes
- **`main.dart`**: Now contains all the routes and provider initialization.
- **`AppStateProvider`**: Manages the global state of the app.
- **`UsageService`**: Handles the fetching of data from the Android OS.
