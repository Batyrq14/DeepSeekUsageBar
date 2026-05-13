# DeepSeekUsageBar — Xcode Setup

## 1. Create Xcode Project

1. Open Xcode → **File > New > Project**
2. Choose **macOS → App**
3. Set:
   - Product Name: `DeepSeekUsageBar`
   - Bundle Identifier: `com.deepseekusagebar`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Uncheck "Include Tests"

## 2. Replace Source Files

Delete the generated files Xcode created, then drag these in from `Sources/DeepSeekUsageBar/`:

- `DeepSeekUsageBarApp.swift`
- `AppDelegate.swift`
- `MenuBarView.swift`
- `DeepSeekService.swift`
- `KeychainHelper.swift`
- `Models.swift`

## 3. Configure Info.plist

In Xcode, open `Info.plist` and add:

| Key | Type | Value |
|-----|------|-------|
| `Application is agent (UIElement)` | Boolean | `YES` |

This hides the app from the Dock and App Switcher.

Alternatively, merge the provided `Info.plist` with the one Xcode generated.

## 4. Keychain Entitlement

In **Signing & Capabilities**, click **+ Capability** and add **Keychain Sharing**.
Add the keychain group: `com.deepseekusagebar`

## 5. Minimum Deployment Target

Set to **macOS 13.0** (Ventura) or later.

## 6. Build & Run

Press **Cmd+R**. The app appears in your menu bar — no Dock icon.

Click the bar icon → **Set API Key** → paste your DeepSeek API key (`sk-...`)  
Get yours at: https://platform.deepseek.com/api_keys

## How it works

| Feature | Detail |
|---------|--------|
| Balance polling | Every 5 minutes (configurable in `DeepSeekService.swift`) |
| API key storage | macOS Keychain — never stored in plain text |
| API endpoint | `GET https://api.deepseek.com/user/balance` |
| Menu bar display | Shows total balance (e.g. `$4.21`) at a glance |
| Low balance | Icon changes to a warning triangle when API is unavailable |
