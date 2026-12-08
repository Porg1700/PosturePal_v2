# PosturePal 🧘‍♂️

**Houding-tracking app die AirPods Pro sensoren gebruikt om je te herinneren rechtop te zitten.**

![iOS](https://img.shields.io/badge/iOS-17%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/License-MIT-green)

---

## ✨ Features

| Feature | Beschrijving |
|---------|-------------|
| 🎧 **AirPods Pro tracking** | Gebruikt `CMHeadphoneMotionManager` voor live hoofd-oriëntatie (pitch/roll/yaw) |
| 🎯 **Slimme calibratie** | Éénmalig "neutraal" instellen bij eerste start, herkalibreren via Settings |
| 🔔 **Custom irritante piep** | Programmatisch gegenereerde 2 kHz square-wave (geen Apple standaard geluiden) |
| ⚙️ **Gevoeligheid instelbaar** | Laag (10°) / Middel (15°) / Hoog (20°) drempel voor forward head posture |
| 🌙 **Achtergrond monitoring** | Werkt met scherm uit, in tas – via silent audio keep-alive |
| 📊 **Statistieken** | Sessie-tijd, aantal herinneringen, houding-score, export naar CSV |
| 🎨 **Modern dark UI** | Minimalistisch, donkerblauw gradients, glassmorphism cards |
| 💾 **Lokaal opslaan** | UserDefaults + CSV export, geen cloud/account nodig |
| 🔒 **Privacy-first** | Geen data verlaat je telefoon, geen tracking |

---

## 🏗 Architectuur

```
PosturePal/
├── App/                    # App entry, background audio keep-alive
├── Models/                 # PostureManager, Calibration, Settings, Session
├── Views/                  # SwiftUI views (Home, Calibration, Settings, Statistics)
├── Audio/                  # AlertSoundGenerator (synth piep)
├── Utilities/              # MotionManager (CoreMotion wrapper), Extensions
└── Resources/              # Assets, Info.plist
```

**Key technologies:**
- **SwiftUI** + **Combine** voor reactive UI
- **CoreMotion** `CMHeadphoneMotionManager` voor AirPods sensordata
- **AVFoundation** `AVAudioEngine` voor programmatische geluidssynthese
- **UserDefaults** voor persistente instellingen & calibratie

---

## 🚀 Snelle start (macOS + Xcode)

```bash
# 1. Clone & open
git clone <jouw-repo>
cd PosturePal
open PosturePal.xcodeproj

# 2. In Xcode:
#    - Selecteer je iPhone als target (bovenin)
#    - Signing & Capabilities → Team: "Personal Team" (gratis Apple ID)
#    - Druk ▶ Run (Cmd+R)
```

**Klaar!** De app installeert op je iPhone. Werkt 7 dagen (gratis Apple ID limiet).

---

## 🪟 **Voor Windows-gebruikers: GitHub Actions CI**

Geen Mac? **GitHub bouwt de .ipa voor je in de cloud (gratis).**

👉 **Lees [`README_WINDOWS.md`](README_WINDOWS.md)** voor het complete stappenplan:
1. GitHub account aanmaken
2. Code pushen naar nieuwe repo
3. GitHub Actions bouwt `.ipa` (3-5 min)
4. `.ipa` downloaden
5. Installeren via **AltStore** of **Sideloadly** op Windows

---

## ⚙️ Configuratie

### Gevoeligheid (Settings)
| Niveau | Drempel (pitch forward) | Gebruik |
|--------|------------------------|---------|
| Laag | 10° | Lezen, telefoen |
| Middel | 15° | Standaard werkhouden |
| Hoog | 20° | Streng, training |

### Achtergrond-modus
- **Aan** (standaard): App blijft monitoren met scherm uit
- **Uit**: Bespaart batterij, werkt alleen met app open

### Calibratie
1. Zit **volledig rechtop** (oren boven schouders)
2. Druk "Kalibreer" – app onthoudt deze neutrale positie
3. Herkalibreer via Settings → "Opnieuw kalibreren"

---

## 📱 Ondersteunde apparaten

| Apparaat | Ondersteund? |
|----------|-------------|
| AirPods Pro (1e/2e gen) | ✅ Volledig |
| AirPods Max | ✅ Volledig |
| AirPods 3e gen | ✅ Volledig |
| AirPods 1/2, andere Bluetooth | ❌ Geen motion sensors |

**iOS 17+** vereist.

---

## 📊 Data & Export

- **Sessies** worden lokaal opgeslagen (UserDefaults)
- **Export CSV** via Settings → "Exporteer data"
- Kolommen: `date, duration_seconds, reminders_count, posture_score`
- Geen HealthKit, geen iCloud, geen analytics

---

## 🔧 Troubleshooting

| Probleem | Oplossing |
|----------|-----------|
| "Geen AirPods gevonden" | AirPods in oren, verbonden met iPhone, niet in case |
| Piep hoor ik niet | Volume check, niet op Do Not Disturb, AirPods als output |
| App crasht bij start | iOS 17+? AirPods Pro/Max? Herstart telefoon |
| Achtergrond werkt niet | Settings → PosturePal → Achtergrondmodus aan, geen Low Power Mode |
| Build faalt in GitHub Actions | Check Actions log → "Re-run jobs" proberen |

---

## 📄 Licentie

MIT License – vrij te gebruiken, aanpassen, delen.

---

## 🙏 Credits

- **CoreMotion** framework door Apple
- **SwiftUI** voor declaratieve UI
- Community feedback voor drempelwaarden (forward head posture literatuur)

---

> **Let op:** Gratis Apple ID = app verloopt na **7 dagen**. Herbouw via Xcode of GitHub Actions → opnieuw installeren. Voor permanent gebruik: Apple Developer Program ($99/jaar).