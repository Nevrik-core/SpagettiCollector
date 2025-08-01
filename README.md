# SpagettiCollector

**SpagettiCollector** is a simple macOS app built with Flutter that collects code from multiple files into a single document.
Perfect for vibe-coders who want to quickly extract and bundle snippets from their favorite projects.

![screenshot](screenshots/main_ui.png)

---

## Why this app?

While working with AI (e.g., ChatGPT), a typical problem arises —
you lose context and struggle to present the full structure of your project.

**SpagettiCollector** was born out of this frustration —
I got tired of manually copying code from multiple files, adding filename comments, writing paths, and formatting everything.
Now the app does it for me — clean, clear, and instant.

---

## Features

* Drag & Drop folders or select files manually
* Filters only code files by default
* Automatically adds relative path before each code block
* Minimalistic Flutter-based UI

---

## Installation

1. Clone the repository:

```bash
git clone https://github.com/Nevrik-core/SpagettiCollector.git
cd SpagettiCollector
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run the app:

```bash
flutter run -d macos
```

---

## 🖥 Supported Platforms

| Platform | Status | Notes                  |
| -------- | ------ | ---------------------- |
| macOS    | ✅      | **Primary target**     |
| Windows  | ⚠️     | Needs font/path tweaks |
| Linux    | ⚠️     | May require GTK config |

> **This is a Flutter app**, which means it can be **easily ported to other platforms**.

To enable a platform:

```bash
flutter config --enable-windows-desktop
flutter config --enable-linux-desktop
flutter config --enable-macos-desktop
```

Then:

```bash
flutter create .
```

To build for distribution (`.exe`, `.app`, `.deb`):

```bash
flutter build macos   # or windows / linux
flutter build windows
flutter build linux
```

---

## ⚙Customizing File Filters

By default, **SpagettiCollector** collects only code-related files based on this list:

```dart
final allowedExtensions = [
  '.dart',
  '.js',
  '.ts',
  '.py',
  '.cpp',
  '.cs',
  '.java',
  '.html',
  '.css',
  '.json',
  '.yaml',
  '.yml',
  '.txt',
];
```

You can edit this list manually in `main.dart`.

---

## Packages Used

* [`desktop_drop`](https://pub.dev/packages/desktop_drop)
* [`file_selector`](https://pub.dev/packages/file_selector)
* [`path`](https://pub.dev/packages/path)
* [`clipboard`](https://pub.dev/packages/clipboard)
* [`scrollable_positioned_list`](https://pub.dev/packages/scrollable_positioned_list)

---

## Contributing

We welcome PRs, ideas, and improvements!
See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

---

## Author

Built with ❤️ by [NandrIllusions](https://github.com/Nevrik-core)
🔗 [github.com/Nevrik-core/SpagettiCollector](https://github.com/Nevrik-core/SpagettiCollector)

---

## 📄 License

[LICENSE](LICENSE)

MIT © 2025 NandrIllusions
