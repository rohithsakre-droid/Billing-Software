# INFOBYTE Billing Software

Desktop GST Tax Invoice & Billing application built with Flutter for **macOS** and **Windows**.

## Features
- **Create Tax Invoices** with live PDF preview, adjustable top clearance (envelope spacing), row spacing, and column widths
- **Customers Catalog** & **Products Catalog** for quick selection or saving new entries
- **Editable GST %** with preset dropdown (`0%`, `5%`, `12%`, `18%`, `28%`) and **Inter-state (IGST only)** toggle
- **Invoices Archive** with search, edit, print, and PDF export (Downloads / Desktop)
- **UPI QR Code**, **Authorized Signatory**, **Bank Details**, and **Page Setup** customization

---

## Install on macOS (`.dmg`)

### Option A: Download Installer from GitHub Actions (Recommended)
1. Open the [**Actions**](https://github.com/rohithsakre-droid/Billing-Software/actions) tab in this repository.
2. Click **Build macOS Installer (DMG)** in the left sidebar and open the latest successful run (green checkmark).
3. Scroll down to **Artifacts** at the bottom of the page and download **`BillingApp-macOS-DMG`**.
4. Double-click the downloaded zip to extract `BillingApp_macOS.dmg`, then open `BillingApp_macOS.dmg`.
5. Drag **`billing_app.app`** onto the **`Applications`** shortcut inside the DMG window.
6. **First-time launch (Gatekeeper):** Because the app is not notarized with a paid Apple Developer ID, right-click (or Control-click) `billing_app.app` in **Applications** → **Open** → **Open**.  
   *(Alternatively, run `xattr -cr /Applications/billing_app.app` in Terminal.)*

### Option B: Build from Source on macOS (Requires Flutter & Xcode)
```bash
git clone https://github.com/rohithsakre-droid/Billing-Software.git
cd Billing-Software
flutter pub get
flutter build macos --release
cp -R build/macos/Build/Products/Release/billing_app.app /Applications/
```

---

## Install on Windows (`.exe`)

### Option A: Download Installer from GitHub Actions (Recommended)
1. Open the [**Actions**](https://github.com/rohithsakre-droid/Billing-Software/actions) tab in this repository.
2. Click **Build Windows Installer** in the left sidebar and open the latest successful run (green checkmark).
3. Scroll down to **Artifacts** at the bottom of the page and download **`BillingApp-Windows-Installer`** (or **`BillingApp-Windows-Portable`** for a standalone zip).
4. Extract the zip and run **`BillingApp_Setup.exe`** to install the app (creates Start Menu and Desktop shortcuts).

### Option B: Build from Source on Windows (Requires Flutter & Visual Studio C++ Desktop Tools)
```powershell
git clone https://github.com/rohithsakre-droid/Billing-Software.git
cd Billing-Software
flutter pub get
flutter build windows --release
```
To create `BillingApp_Setup.exe` locally (requires [Inno Setup 6](https://jrsoftware.org/isinfo.php)):
```powershell
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" windows\installer.iss
```

---

## Run in Development
```bash
flutter pub get
flutter run -d macos    # or -d windows
```
