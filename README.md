# ◈ QiuOS Lite 1.0 (Violet Edition)

**QiuOS Lite** to prawdziwy, bootowalny system operacyjny Linux zbudowany na bazie **Alpine Linux 3.21** (musl + OpenRC — bez ciężkiego systemd) z autorską **fioletową nakładką pulpitu** na **Hyprland (Wayland)**.

- **Ultra-lekki**: ~160–220 MB RAM na starcie z pełnym pulpitem Wayland, górnym paskiem i dolnym dockiem
- **Fioletowa nakładka QiuOS Lite**: spójny styl Amethyst & Neon Orchid (`#0D0817`, `#A855F7`, `#E879F9`) — pływający **górny pasek Waybar**, **dolny fioletowy dock** z ikonami aplikacji, launcher **Wofi**, fioletowy styl okien GTK (Thunar), terminal **Foot** (~10 MB RAM), powiadomienia **Mako** i autorska fioletowa tapeta 1080p
- **Gotowy pod VMware / VirtualBox / QEMU**: automatyczne wykrywanie maszyny wirtualnej (`vmwgfx`, `open-vm-tools`, automatyczny fallback renderowania programowego, brak problemu z niewidocznym kursorem)
- **Auto-login Live + Instalator**: po uruchomieniu `.iso` od razu loguje użytkownika `qiu` (hasło: `qiu`) prosto do pulpitu Hyprland; w każdej chwili możesz uruchomić `qiuos-install`, aby zainstalować system na dysku

---

## Jak zbudować plik `.iso`?

### Opcja 1: GitHub Actions w chmurze (zalecana — zero instalacji na Windows)
1. Utwórz nowe repozytorium na GitHubie i wrzuć zawartość tego folderu.
2. Otwórz zakładkę **Actions** → **Build QiuOS Lite ISO** → kliknij **Run workflow**.
3. Po ok. 3–4 minutach pobierz gotowy obraz **`qiuos-lite-1.0-x86_64.iso`** z sekcji **Artifacts** (lub z **Releases**, jeśli wypchniesz tag np. `v1.0.0`).

### Opcja 2: Lokalnie na Windows (Docker Desktop lub WSL)
1. Zainstaluj Docker Desktop (`winget install Docker.DockerDesktop`) i uruchom go.
2. W PowerShell uruchom:
   ```powershell
   .\build\build-windows.ps1
   ```
3. Gotowy plik `.iso` pojawi się w folderze `dist\qiuos-lite-1.0-x86_64.iso`.

---

## Jak uruchomić w VMware Workstation / Player

1. Kliknij **Create a New Virtual Machine** → **Installer disc image file (iso)** → wybierz `qiuos-lite-1.0-x86_64.iso`.
2. **Guest Operating System**: `Linux` → `Other Linux 6.x kernel 64-bit`.
3. **Zalecane zasoby**:
   - **RAM**: `1024 MB` lub `2048 MB` (system zużywa ~180 MB)
   - **CPU**: `2` rdzenie
   - **Display**: opcjonalnie zaznacz **Accelerate 3D graphics** (ale system działa też bez tego dzięki automatycznemu fallbackowi `llvmpipe`).
4. Uruchom maszynę — **QiuOS Lite** sam zaloguje się na pulpit Cyber Hyprland!

---

## Najważniejsze skróty klawiszowe (`SUPER` = klawisz Windows)

| Skrót | Akcja |
| :--- | :--- |
| `SUPER + Enter` | Otwórz terminal **Foot** |
| `SUPER + Spacja` lub `SUPER + D` | Menu aplikacji **Wofi** (lub kliknij `◈ QiuOS` w lewym górnym rogu) |
| `SUPER + E` | Menedżer plików **Thunar** |
| `SUPER + Q` | Zamknij aktywne okno |
| `SUPER + F` | Pełny ekran |
| `SUPER + V` | Przełącz okno pływające / kafelkowe |
| `SUPER + 1..5` | Przełącz obszar roboczy (Workspace) |
| `SUPER + Shift + E` | Menu zasilania (Wyłącz / Restart / Instalator na dysk) |
| `SUPER + H` | Pokaż ekran powitalny i skróty |
| `PrintScreen` | Zrzut wybranego obszaru do schowka |

---

## Struktura projektu

- `build/mkimg.qiuos.sh` — profil Alpine `mkimage.sh` (jądro LTS + pakiety Hyprland/Wayland/VMware w trybie offline)
- `build/genapkovl-qiuos.sh` — generator overlayu `qiuos-lite.apkovl.tar.gz` (usługi OpenRC, auto-login, `/etc/apk/world`)
- `build/build-iso.sh` — główny skrypt budujący hybrydowe `.iso` (BIOS + UEFI)
- `build/build-windows.ps1` — launcher budowania na Windows (Docker / WSL)
- `.github/workflows/build-iso.yml` — automatyczne budowanie `.iso` w chmurze na GitHub Actions
- `overlay/` — kompletny system plików pulpitu Cyber Hyprland, Waybar, Wofi, Mako, Foot, Fastfetch, tapeta i skrypty QiuOS
