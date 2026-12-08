# 🪟 PosturePal – Windows Gebruikers Handleiding

**Geen Mac? Geen probleem.** GitHub Actions bouwt de `.ipa` gratis in de cloud. Je installeert hem via **AltStore** of **Sideloadly** op Windows.

> ⏱ **Totaal eerste keer: ~15 minuten**  
> ⏱ **Elke week (herinstalleren): ~5 minuten**

---

## 📋 Wat je nodig hebt

| Item | Kosten | Link |
|------|--------|------|
| **GitHub account** | Gratis | [github.com/signup](https://github.com/signup) |
| **Apple ID** (gewone, gratis) | Gratis | [appleid.apple.com](https://appleid.apple.com) |
| **iPhone met iOS 17+** | – | – |
| **AirPods Pro / Max** | – | – |
| **Windows PC** (voor AltStore/Sideloadly) | – | – |
| **USB-kabel** (iPhone ↔ Windows) | – | – |

---

## 🎯 Stap-voor-stap Plan

### Stap 1: Repository aanmaken & code pushen (2 min)

**Optie A: Via GitHub website (meest visueel)**

1. Ga naar [github.com/new](https://github.com/new)
2. Repository name: `PosturePal` → **Public** ✅ → **Create repository**
3. Klik **“uploading an existing file”** → sleep de **gehele `PosturePal` map** (uitgepakt uit mijn levering) naar het venster
4. Commit message: `Initial commit` → **Commit changes**

**Optie B: Via GitHub CLI (sneller als je `gh` hebt)**

```bash
# In de uitgepakte PosturePal map:
gh repo create PosturePal --public --source=. --push
```

> ✅ **Check:** Ga naar je repo → **Actions** tab → je ziet "Build iPA" workflow al draaien of wachten.

---

### Stap 2: GitHub Actions bouwt de .ipa (3–5 min)

1. In je repo: klik **Actions** tab
2. Klik **"Build iPA"** in linker sidebar
3. Klik **Run workflow** → **Run workflow** (groene knop)
4. Wacht ~3–5 minuten (groen vinkje = klaar)
5. Klik op de **laatste run** → onder **Artifacts** → download **`PosturePal-ipa.zip`**
6. Pak uit → je hebt nu `PosturePal.ipa`

> 💡 **Tip:** Voeg de repo toe aan **sterretjes** (⭐) voor makkelijk terugvinden.

---

### Stap 3: AltStore installeren op Windows (5 min, eenmalig)

**AltStore is de betrouwbaarste gratis sideload-tool voor Windows.**

1. Download **AltServer voor Windows**: [altstore.io](https://altstore.io) → "Download for Windows"
2. Installeer `AltServerSetup.exe` (standaard next-next-finish)
3. **Belangrijk:** AltServer start automatisch bij Windows opstart (system tray icoon)
4. Sluit iTunes **volledig** als die openstaat
5. Open **AltServer** (system tray) → **Install AltStore** → kies je iPhone
6. Vul **Apple ID** in (de gratis) → wacht tot "AltStore installed on iPhone"

**Op je iPhone nu:**
- Ga naar **Instellingen → Algemeen → VPN en Apparaatbeheer**
- Zoek je Apple ID onder "ONTWIKKELAAR-APP" → **Vertrouwen**
- Open **AltStore** app op iPhone → meld aan met zelfde Apple ID

---

### Stap 4: .ipa installeren via AltStore (1 min)

**Methode 1: Via AltStore app op iPhone (eenvoudigst)**
1. Zet `PosturePal.ipa` in **iCloud Drive** of **Bestanden** op iPhone (via Files app / iCloud.com op Windows)
2. Open **AltStore** op iPhone → tab **Mijn apps** → **+** (linksboven)
3. Kies `PosturePal.ipa` → installeer → wacht tot "Installed"

**Methode 2: Via AltServer op Windows (sneller bij herhaling)**
1. iPhone verbinden met USB aan Windows
2. AltServer (system tray) → **Install App** → kies `PosturePal.ipa`
3. Kies je iPhone → wacht tot klaar

> ✅ **Succes!** PosturePal staat nu op je beginscherm.

---

### Stap 5: App starten & kalibreren (1 min)

1. Open **PosturePal** op iPhone
2. Zet **AirPods Pro in je oren** (verbonden met iPhone)
3. Zit **volledig rechtop** (oren boven schouders, kin iets omlaag)
4. Druk **"Kalibreer"** → wacht op bevestiging
5. Ga door met werk – bij zakken (>15°) hoor je de piep

---

## 🔄 **Elke week: Herinstalleren (5 min)**

Gratis Apple ID = app verloopt na **7 dagen**. Dit is een Apple-beperking.

**Snelste manier:**

1. GitHub → **Actions** tab → laatste run → **Re-run jobs** (rechtsboven)
2. Wacht 3–5 min → download nieuwe `.ipa`
3. AltStore op iPhone → **Mijn apps** → **+** → nieuwe `.ipa` kiezen
4. Klaar! Instellingen & calibratie blijven bewaard (UserDefaults)

> ⏰ **Tip:** Zet een wekelijkse herinnering in je telefoon.

---

## 🛠 Alternatief: Sideloadly (als AltStore niet werkt)

1. Download: [sideloadly.io](https://sideloadly.io) → Windows versie
2. iPhone via USB → Sideloadly herkent apparaat
3. Apple ID invullen → `PosturePal.ipa` selecteren → **Start**
4. Op iPhone: Instellingen → Algemeen → VPN en Apparaatbeheer → Vertrouwen

---

## ❓ Veelvoorkomende Problemen

| Probleem | Oplossing |
|----------|-----------|
| **GitHub Actions: "macOS runner not available"** | Wacht even, probeer "Re-run jobs". Gratis runners zijn soms bezig. |
| **AltStore: "Could not install AltStore"** | iTunes **volledig** sluiten (Task Manager → iTunes Helper killen). Herstart PC. |
| **AltStore: "App verification failed"** | iPhone: Instellingen → Algemeen → VPN en Apparaatbeheer → Apple ID → **Vertrouwen** |
| **App: "Geen AirPods gevonden"** | AirPods **in oren**, case open, verbonden met iPhone (Control Center check). |
| **App: Geen piep** | Volume omhoog, niet op Stil/Do Not Disturb, AirPods als audio-uitgang geselecteerd. |
| **Achtergrond werkt niet** | Instellingen → PosturePal → Achtergrondmodus **AAN**. Low Power Mode **UIT**. |
| **Build faalt: "Code signing error"** | In GitHub repo: Settings → Actions → General → Workflow permissions → **Read and write permissions** ✅ |

---

## 📁 Bestandsstructuur (wat je uploaded)

```
PosturePal/                    ← DEZE MAP upload je naar GitHub
├── .github/
│   └── workflows/
│       └── build.yml          ← CI configuratie
├── PosturePal.xcodeproj/      ← Xcode project
├── PosturePal/                ← Broncode
│   ├── App/
│   ├── Models/
│   ├── Views/
│   ├── Audio/
│   ├── Utilities/
│   └── Resources/
├── README.md
├── README_WINDOWS.md          ← Dit bestand
└── .gitignore
```

**Upload de gehele `PosturePal` map** (dus met `.github`, `PosturePal.xcodeproj`, `PosturePal/`, etc.)

---

## 🔐 Privacy & Beveiliging

- **Geen data verlaat je telefoon** – alles lokaal in UserDefaults
- **Geen analytics, geen tracking**
- **GitHub Actions** ziet alleen broncode, **geen Apple ID/wachtwoorden**
- **AltStore/Sideloadly** gebruiken je Apple ID lokaal om de app te tekenen (7-dagen certificaat)

---

## 🆘 Hulp nodig?

1. Check **GitHub Actions logs** (klik op failed run → zie foutmelding)
2. Check **AltStore Discord**: [discord.gg/altstore](https://discord.gg/altstore)
3. Maak een **Issue** in je eigen GitHub repo → ik kan meekijken als je me toevoegt

---

## 🎉 Succes!

Je hebt nu een **volledig werkende houding-app** op je iPhone, gebouwd vanuit Windows, gratis, zonder Mac.

**Veel plezier met rechtop zitten!** 🧘‍♂️

---

*Laatste update: 2026-12-08 | PosturePal v1.0*