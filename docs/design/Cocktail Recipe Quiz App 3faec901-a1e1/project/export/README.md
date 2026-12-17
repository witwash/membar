# Membar app icon — export

Source of truth: `Membar Icon Export.dc.html` (three 1024×1024 render stages). Re-capture from there if the mark changes.

## Files

| File | Use |
| --- | --- |
| icon-1024.png | Square master. iOS app icon, flutter_launcher_icons source, macOS/Windows. Opaque (no alpha) — safe for App Store. |
| adaptive-foreground-1024.png | Android adaptive foreground. Transparent; artwork sits inside the centre 66% safe circle. |
| adaptive-background-1024.png | Android adaptive background (the dark radial ground). |
| icon-512.png | Play Store listing / web icon. |
| icon-192.png | Web favicon / PWA. |

## flutter_launcher_icons

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.14.1

flutter_launcher_icons:
  image_path: "assets/icon/icon-1024.png"
  android: "ic_launcher"
  adaptive_icon_background: "assets/icon/adaptive-background-1024.png"
  adaptive_icon_foreground: "assets/icon/adaptive-foreground-1024.png"
  ios: true
  remove_alpha_ios: true
  web:
    generate: true
    image_path: "assets/icon/icon-1024.png"
    background_color: "#161519"
    theme_color: "#f2761e"
  windows:
    generate: true
    image_path: "assets/icon/icon-1024.png"
  macos:
    generate: true
    image_path: "assets/icon/icon-1024.png"
```

Then: `dart run flutter_launcher_icons`

If you prefer a flat adaptive background over the gradient, use `adaptive_icon_background: "#1b1a1f"`.

## Colours

- Ground: #161519 → #26232b (radial)
- Card stock: #f4f1ed → #ddd7d0, 3px keyline #17161b
- Orenji: #f2761e
- Forest green: #33684a / #57a06d / #b9dcc4
- Cherry: #c93f49 / #a83039
