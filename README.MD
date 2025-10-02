# Roblox ADB Pull Utility

A small Windows batch script that checks your ADB setup, verifies a connected & authorized Android device, and pulls the installed **Roblox** app APKs (base + splits) from the device into a destination folder.

> **Target package:** `com.roblox.client`  
> **Platform:** Windows (.bat)  
> **Requires:** Android Debug Bridge (ADB)

---

## Features

- ✅ Verifies **ADB** is installed and available in `PATH`
- ✅ Verifies a **connected & authorized** Android device
- 📦 Pulls **all APK parts** of `com.roblox.client`:
  - `base.apk`
  - Split APKs like `split_config.arm64_v8a.apk`, `split_config.xxhdpi.apk`, etc.
- 🗂️ Saves files to a **destination folder** (argument or current directory)
- 🧾 Clear success/error messages

---

## Prerequisites

1. **ADB installed**
   - Install Android Platform-Tools and add the folder containing `adb.exe` to your system `PATH`.
2. **Android device**
   - Enable **Developer options** → **USB debugging**.
   - Connect via USB (or use wireless ADB if already set up).
3. **Roblox installed** on the device (`com.roblox.client`).

---

## Download / Clone

Place the script in any folder of your choice inside your repository, e.g.:

```
/tools/roblox-adb-pull.bat
```

*(The file name is arbitrary; use any name you prefer.)*

---

## Usage

Run from **Command Prompt (cmd.exe)** or double-click the `.bat` file.

### 1) Save to the **current** folder

```bat
roblox-adb-pull.bat
```

The script will save APKs into the folder it is run from.

### 2) Save to a **specific** folder

```bat
roblox-adb-pull.bat "D:\Backups\RobloxAPKs"
```

If the folder does not exist, the script will attempt to create it.

---

## What the script does (step-by-step)

1. **Encoding & environment**
   - Sets console code page to UTF-8 and enables delayed expansion for safe variable handling.

2. **ADB check**
   - Runs `adb version`.  
   - If missing, prints a clear error and exits.

3. **Device check**
   - Runs a trivial shell command on the device (`adb shell echo TestDeviceConnection`).  
   - If no device or unauthorized, prints guidance and exits.

4. **Destination folder**
   - Uses the provided first argument as the destination folder, or defaults to the current directory.
   - Creates the folder if needed.

5. **Find Roblox APK paths**
   - Executes:
     ```bat
     adb shell pm path com.roblox.client
     ```
   - Parses lines like:
     ```
     package:/data/app/.../base.apk
     package:/data/app/.../split_config.arm64_v8a.apk
     ```

6. **Pull files**
   - Calls `adb pull "<remote_path>" "<dest>\<filename>"` for each found path.
   - Prints per-file success/error messages.

---

## Example output

```
=== Starting ADB and Device Connection Check ===
"SUCCESS: ADB found."
"SUCCESS: ADB device connected and authorized."

----------------------------------------------------
!!! All checks passed successfully! Running main script...
----------------------------------------------------

=========================================================
Target folder for saving files: "D:\Backups\RobloxAPKs"
=========================================================

Getting paths for com.roblox.client from device...

Found: base.apk
Source: /data/app/~~.../com.roblox.client-.../base.apk
Saving to: "D:\Backups\RobloxAPKs\base.apk"
[SUCCESS] File base.apk saved successfully.

Found: split_config.arm64_v8a.apk
Source: /data/app/~~.../com.roblox.client-.../split_config.arm64_v8a.apk
Saving to: "D:\Backups\RobloxAPKs\split_config.arm64_v8a.apk"
[SUCCESS] File split_config.arm64_v8a.apk saved successfully.

Files exported. Press any key to exit...
```

---

## Troubleshooting

- **“ADB not found”**
  - Install Platform-Tools and ensure the folder with `adb.exe` is added to your system `PATH`.
- **“Device is not connected or unauthorized”**
  - Check the USB cable/port.
  - Ensure **USB debugging** is enabled.
  - Watch your device screen and **accept the RSA key** prompt.
  - Try:
    ```bat
    adb devices
    adb kill-server
    adb start-server
    ```
- **No outputs from `pm path`**
  - Ensure Roblox is installed on the device (`com.roblox.client`).
  - Try:
    ```bat
    adb shell pm list packages | findstr roblox
    ```
- **Permission denied on pull**
  - Normal app APKs under `/data/app/` are readable via ADB for user-installed apps.  
    If you’re pulling from a work profile or restricted environment, policy may block access.

---

## Notes & Limitations

- **Windows only** (this is a `.bat` script). For macOS/Linux, create a shell script variant.
- **Split APKs**: Roblox typically installs as a split APK set. This script **only pulls files**; it does **not** re-package them.
- **Re-installation hint** (optional): to install a split set elsewhere, you’d typically use `adb install-multiple`:
  ```bat
  adb install-multiple base.apk split_config.arm64_v8a.apk split_config.xxhdpi.apk
  ```
  *(This script doesn’t perform installation—just extraction.)*
- **Wireless ADB** (optional): if you prefer Wi-Fi ADB:
  ```bat
  adb tcpip 5555
  adb connect <device-ip>:5555
  ```
  Then run the script.

---

## Repository Structure (suggested)

```
.
├─ tools/
│  └─ roblox-adb-pull.bat
├─ README.md
└─ .gitignore
```

---

## Security & Legal

- Extract APKs **only from devices you own or have explicit permission to access**.
- Respect app licenses and terms of service. Do not redistribute APKs unlawfully.

---

## FAQ

**Q: Can I change the target package?**  
A: Yes. Replace `com.roblox.client` in the script with another package name.

**Q: Where do the APKs live on the device?**  
A: Typically under `/data/app/<package>-<random>/`, returned by `pm path`.

**Q: Will this work without USB?**  
A: Yes, if you have **wireless ADB** connected (`adb connect <ip>:<port>`).

**Q: Does the device need root?**  
A: No. For user-installed apps, `pm path` returns readable locations for `adb pull`.

---

## License

Choose a license appropriate for your project (e.g., MIT). Example:

```
MIT License — see LICENSE file for details.
```

---

## Credits

- Script author: *You / Your Team*  
- Inspired by common ADB workflows for backing up split APK installs.
