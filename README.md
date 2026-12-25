# XiphLoad Setup for Windows

[Download the Windows installer](https://github.com/aditya-del-ctrl/XiphLoad-Setup/releases) Â· [Desktop app source](https://github.com/aditya-del-ctrl/XiphLoad)

The per-user x64 installer bundles XiphLoad 1.6.0, the Chromium extension 1.1.0, a local connection guide and an uninstaller. It works offline after download. Windows startup is optional and off by default. This preview is unsigned. Windows may block the installer or the app. Keep your security protections enabled.

## Connect a browser

1. Run setup and leave **Show how to connect Chrome, Edge or Brave** checked. Reopen the guide from the Start menu under **XiphLoad** if needed.
2. Follow the guide to load the included extension folder once. This is an unpacked developer preview. Setup does not change your browser settings or install extensions silently.
3. After loading the extension, fully exit and relaunch the browser. The popup requests permission from the browser to open when a regular window is focused. Chrome 127+ and compatible browsers support this API. Background launches, browser restrictions and minimized windows may prevent the popup. Use the extension icon to open it manually.
4. Use **Show popup on browser startup** to disable it. Automatic download interception is a separate switch. Launch the desktop app to receive links.

If you installed an older unpacked copy, remove it before loading this copy to avoid duplicate requests. Reload the extension from the browser extensions page after an upgrade.

## Removal

Remove the extension from each browser. Quit XiphLoad from the tray, then uninstall XiphLoad in Windows Settings under Installed apps. Downloaded files and history are preserved. See [privacy details](PRIVACY.md).

## Build and verification

The [Windows workflow](.github/workflows/setup.yml) checks the published EXE against its pinned SHA-256 hash, compiles the setup, tests install, upgrade and removal, and creates SHA256SUMS.txt. To compile locally use Inno Setup 6.7.1 with the matching [desktop release](https://github.com/aditya-del-ctrl/XiphLoad/releases/tag/v1.6.0) at input/XiphLoad.exe. Run `ISCC.exe installer.iss` from the repository root. Run `node --test tests/extension.test.cjs` for extension checks.

## Code signing policy

The [desktop signing policy](https://github.com/aditya-del-ctrl/XiphLoad#code-signing-policy) applies to both repositories. Signing approval is pending. The planned attribution after acceptance is “Free code signing provided by [SignPath.io](https://signpath.io/), certificate by [SignPath Foundation](https://signpath.org/).”

Maintainers with write access author and review changes. Repository owners assigned as SignPath approvers must approve every release signing request. MFA is required. A signed setup requires a verified signed desktop app, a signed Inno helper and a signed installer. See [activation and release instructions](signpath/README.md). Existing unsigned previews remain unsigned.

[License](LICENSE) Â· [Third-party notices](LICENSES.html)
