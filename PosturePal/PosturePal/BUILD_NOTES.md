# Build Notes voor PosturePal

## 🎯 Belangrijk: App Icons

De GitHub Actions build heeft **app icons** nodig. De asset catalog (`AppIcon.appiconset`) verwacht PNG bestanden in specifieke maten.

### Optie 1: Eigen icon toevoegen (aanbevolen)
1. Maak een **1024x1024 PNG** icon (bijv. via Figma, Canva, of een designer)
2. Noem het `icon_source.png`
3. Plaats in: `PosturePal/PosturePal/Resources/Assets.xcassets/AppIcon.appiconset/`
4. Commit & push → GitHub Actions genereert automatisch alle maten

### Optie 2: Placeholder gebruiken (werkt, maar lelijk)
De workflow bevat een script (`generate_icons.sh`) dat probeert een placeholder te maken via Python/sips. Dit werkt op de GitHub macOS runners.

### Optie 3: In Xcode toevoegen (als je lokaal bouwt)
1. Open `PosturePal.xcodeproj` in Xcode
2. Ga naar **Assets.xcassets** → **AppIcon**
3. Sleep je 1024x1024 PNG in de "iOS 1024pt" slot
4. Xcode vult de rest automatisch aan

---

## 🔧 Build Configuratie

### Gratis Apple ID (Personal Team)
- Werkt perfect voor GitHub Actions
- App geldig **7 dagen** na installatie
- Elke week: "Re-run jobs" in GitHub Actions → nieuwe .ipa → opnieuw installeren

### Betaald Apple Developer Account ($99/jaar)
- App geldig **1 jaar**
- TestFlight mogelijk
- In GitHub Actions: voeg `DEVELOPMENT_TEAM` toe aan workflow (Team ID uit Apple Developer portal)

---

## 📱 Testen op iPhone

### Vereisten
- iPhone met **iOS 17+**
- **AirPods Pro (1e/2e gen) of AirPods Max** (alleen deze hebben motion sensors)
- AirPods **in oren** tijdens gebruik

### Eerste keer
1. Open app → "Geen AirPods gevonden" = normaal als AirPods niet in oren
2. Zet AirPods in oren → wacht op "Verbonden"
3. Zit **rechtop** (oren boven schouders, kin iets naar binnen)
4. Druk **"Kalibreer"** → wacht op telling 3-2-1
4. Klaar! App monitor je houding

### Achtergrond werking
- Settings → PosturePal → **Achtergrondmodus: AAN**
- iPhone Instellingen → Algemeen → Apparaatbeheer → Jouw Apple ID → **Vertrouwen**
- Low Power Mode **UIT** (anders werkt achtergrond niet betrouwbaar)

---

## ⚠️ Veelvoorkomende Build Issues

| Error | Oplossing |
|-------|-----------|
| `Code signing error` | Workflow gebruikt `CODE_SIGNING_REQUIRED=NO` - werkt voor development builds |
| `No signing certificate` | Gratis Apple ID = automatisch via Xcode Cloud / Personal Team |
| `App icon missing` | Zie boven: voeg `icon_source.png` toe of laat script draaien |
| `Provisioning profile` | Nodig voor betaald account, niet voor gratis |
| `Build timeout` | Verhoog `timeout-minutes` in workflow (max 30 min gratis) |

---

## 🔄 Herbouwen na 7 dagen

1. Ga naar GitHub repo → **Actions** tab
2. Klik op laatste "Build iPA" run
3. Druk **"Re-run jobs"** (rechtsboven)
4. Wacht 3-5 min → download nieuwe `.ipa`
5. Installeer via AltStore/Sideloadly

**Tip:** Zet een wekelijkse herinnering in je kalender.

---

## 📞 Support

- **GitHub Issues**: Maak een issue in je eigen repo
- **AltStore Discord**: https://discord.gg/altstore (voor sideload problemen)
- **Apple Developer Forums**: Voor code signing / provisioning vragen

---

*PosturePal v1.0 - Built with SwiftUI & CoreMotion*