# iOS IPA Build Guide

Step-by-step instructions to build and export an `.ipa` file from this Flutter project.

## Prerequisites

- **macOS** with **Xcode** installed (latest stable recommended)
- **Apple Developer Account** (paid — $99/year) enrolled at [developer.apple.com](https://developer.apple.com)
- **Flutter SDK** (3.x or later) — [install guide](https://docs.flutter.dev/get-started/install/macos)

Verify your setup:

```bash
flutter doctor
```

Make sure you see checkmarks for Flutter, Xcode, and CocoaPods.

## Step 1 — Clone and Install Dependencies

```bash
git clone <REPO_URL>
cd my_test_app
flutter pub get
```

## Step 2 — Configure Signing in Xcode

1. Open the iOS project in Xcode:

```bash
open ios/Runner.xcworkspace
```

2. In the left sidebar, click **Runner** (the top-level project).
3. Select the **Runner** target under **TARGETS**.
4. Go to the **Signing & Capabilities** tab.
5. Check **Automatically manage signing**.
6. Set **Team** to your Apple Developer team.
7. Set **Bundle Identifier** to something unique, e.g., `com.yourcompany.mytestapp`.
8. Make sure there are no signing errors — Xcode should auto-generate the provisioning profile.

## Step 3 — Build the IPA

Run this from the project root:

```bash
flutter build ipa
```

This will:
- Build the release version of the app
- Generate an Xcode archive
- Output the `.ipa` at: `build/ios/ipa/my_test_app.ipa`

If prompted, select your signing certificate/profile.

### If the above fails with signing errors

Try building via Xcode directly:

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Select **Product > Scheme > Runner**.
3. Set destination to **Any iOS Device (arm64)**.
4. Go to **Product > Archive**.
5. Once archived, the **Organizer** window opens.
6. Select the archive and click **Distribute App**.
7. Choose **Custom > Development** (or Ad Hoc / App Store depending on your need).
8. Follow the wizard — it will export the `.ipa` to a folder you choose.

## Step 4 — Verify the IPA

```bash
ls -lh build/ios/ipa/
```

You should see `my_test_app.ipa`. Share this file back with the requester.

## Distribution Type Reference

| Type | Use Case |
|------|----------|
| **Development** | Run on registered test devices only |
| **Ad Hoc** | Distribute to up to 100 registered devices (UDIDs) |
| **Enterprise** | Internal company distribution (requires Enterprise account) |
| **App Store** | Upload to TestFlight or App Store |

For automation testing platforms (BrowserStack, Sauce Labs, etc.), **Development** or **Ad Hoc** builds work fine.

## Troubleshooting

**"No signing certificate" error**
- Go to Xcode > Settings > Accounts > your Apple ID > Manage Certificates > click `+` to create a new certificate.

**"Provisioning profile" error**
- Ensure Automatic Signing is checked and the correct Team is selected.

**CocoaPods issues**
```bash
cd ios
pod install --repo-update
cd ..
```

**Clean build if something is stuck**
```bash
flutter clean
flutter pub get
flutter build ipa
```

## What's In This App

A simple Amazon-like shopping app built for automation testing. It includes:
- Home page with search, horizontal scrolling (categories, deals), vertical product list
- Clickable categories and products with detail pages
- Cart functionality (add, remove, checkout)
- Profile form with text fields, date picker, dropdown, checkbox
- All interactive elements have unique `Key(...)` identifiers for automation targeting
