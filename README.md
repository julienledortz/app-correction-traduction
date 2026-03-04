# Correction & Traduction

App macOS native vivant dans la **barre de menu**, permettant de corriger l'orthographe/grammaire et de traduire du texte via un LLM local (Ollama + Mistral).

![Swift](https://img.shields.io/badge/Swift-5.9-orange) ![macOS](https://img.shields.io/badge/macOS-13%2B-blue) ![License](https://img.shields.io/badge/license-MIT-green)

## Fonctionnalites

- **Correction** orthographe et grammaire en un clic
- **Traduction** vers 10 langues (FR, EN, ES, DE, IT, PT, NL, JA, ZH, AR)
- **100% local** — tout tourne sur votre machine via Ollama + Mistral 7B
- **Raccourci global** `Cmd+Shift+Space` depuis n'importe quelle app
- **Auto-paste** du presse-papiers a l'ouverture
- **Copier le resultat** en un clic
- **Lancement automatique** au demarrage de macOS (configurable)
- **Aucune cle API** necessaire, aucune donnee envoyee a l'exterieur

## Prerequis

- macOS 13.0 (Ventura) ou superieur
- [Homebrew](https://brew.sh) (pour installer Ollama)

## Installation

### 1. Installer Ollama et le modele Mistral

```bash
brew install ollama
brew services start ollama
ollama pull mistral
```

### 2. Builder l'app

```bash
# Installer XcodeGen si necessaire
brew install xcodegen

# Generer le projet Xcode
xcodegen generate

# Builder en Release
xcodebuild -project CorrectionTraduction.xcodeproj \
  -scheme CorrectionTraduction \
  -configuration Release build \
  CONFIGURATION_BUILD_DIR=$(pwd)/build
```

### 3. Lancer

```bash
open build/CorrectionTraduction.app
```

Ou copier dans Applications :

```bash
cp -R build/CorrectionTraduction.app /Applications/
```

## Utilisation

1. Cliquer sur l'icone dans la barre de menu
2. Coller ou saisir du texte
3. Cliquer **Corriger** ou choisir une langue et cliquer **Traduire**
4. Le resultat s'affiche en dessous — cliquer **Copier** pour le recuperer

**Raccourci global** : `Cmd+Shift+Space` ouvre l'app depuis n'importe ou.

## Architecture

```
MenuBarApp/
├── App/
│   ├── MenuBarApp.swift              # Point d'entree @main
│   └── AppDelegate.swift             # NSStatusItem + NSPopover + Ollama auto-start
├── Views/
│   ├── PopoverView.swift             # UI principale + ViewModel
│   └── SettingsView.swift            # Reglages (autorun, langue, auto-paste)
├── Services/
│   ├── ClaudeService.swift           # Appels Ollama (LLMService)
│   ├── ClipboardService.swift        # Presse-papiers
│   ├── KeychainService.swift         # Stockage securise
│   └── LaunchAtLoginService.swift    # Autorun via SMAppService
├── Models/
│   ├── ActionType.swift              # .correct / .translate + prompts
│   └── Language.swift                # 10 langues supportees
└── Resources/
    ├── Assets.xcassets/              # Icone de l'app
    ├── Info.plist
    └── MenuBarApp.entitlements
```

## Stack technique

| Composant | Choix |
|-----------|-------|
| Language | Swift 5.9+ |
| UI | SwiftUI |
| LLM | Ollama + Mistral 7B (local) |
| HTTP | URLSession (natif) |
| Autorun | SMAppService |
| Stockage | Keychain + UserDefaults |

## License

MIT
