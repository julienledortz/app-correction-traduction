# Plan de développement — App Menu Bar macOS

## Vue d'ensemble

App macOS native vivant dans la **barre de menu** (status bar), permettant de corriger l'orthographe/grammaire et de traduire du texte via l'API Claude.

---

## Stack technique

| Composant | Choix | Raison |
|-----------|-------|--------|
| Language | Swift 5.9+ | Natif macOS, accès complet aux APIs système |
| UI | SwiftUI | Moderne, rapide à développer |
| LLM | API Claude (claude-haiku-4-5) | Rapide, économique pour ce cas d'usage |
| HTTP | URLSession (natif) | Pas de dépendance externe nécessaire |
| Config | Keychain + UserDefaults | Stockage sécurisé clé API, préférences |

---

## Architecture

```
MenuBarApp/
├── App/
│   ├── MenuBarApp.swift          # Entry point, NSStatusItem
│   └── AppDelegate.swift         # Cycle de vie
├── Views/
│   ├── PopoverView.swift         # Vue principale du popover
│   ├── TextInputView.swift       # Zone de saisie/résultat
│   └── SettingsView.swift        # Clé API, langue cible
├── Services/
│   ├── ClaudeService.swift       # Appels API Claude
│   └── ClipboardService.swift    # Lecture/écriture presse-papiers
├── Models/
│   └── ActionType.swift          # Enum: .correct / .translate
└── Resources/
    └── Assets.xcassets           # Icône menu bar
```

---

## Fonctionnalités

### Phase 1 — MVP

**1. Menu Bar Icon**
- Icône dans la barre du haut via `NSStatusItem`
- Clic → ouvre un **popover** flottant

**2. Popover UI**
- `TextEditor` pour coller ou saisir le texte
- Deux boutons : **Corriger** / **Traduire**
- Zone de résultat avec bouton **Copier**
- Sélecteur de langue cible (FR, EN, ES…)

**3. Raccourci global**
- Hotkey configurable (ex: `⌘⇧Space`) pour ouvrir l'app depuis n'importe où
- Implémenté via `CGEventTap` ou la lib `KeyboardShortcuts` (Swift Package Manager)

**4. Intégration presse-papiers**
- Auto-récupération du contenu du presse-papiers à l'ouverture (optionnel)
- Bouton pour copier le résultat en un clic

### Phase 2 — Améliorations

- Historique des 10 dernières actions
- Détection automatique de la langue source
- Présets de ton : formel, informel, professionnel
- Action combinée "corriger + traduire"
- Distribution via `.dmg` ou App Store (sandboxing à prévoir)

---

## Prompts Claude

```swift
// Correction orthographe & grammaire
"Corrige l'orthographe et la grammaire du texte suivant sans en modifier le sens ni le style. Retourne uniquement le texte corrigé : \(text)"

// Traduction
"Traduis le texte suivant en \(targetLanguage). Retourne uniquement la traduction : \(text)"
```

---

## Étapes de développement

### Semaine 1 — Fondations
- [ ] Projet Xcode configuré (LSUIElement = true pour app sans Dock)
- [ ] NSStatusItem + NSPopover fonctionnel
- [ ] Popover SwiftUI basique (TextEditor + boutons)
- [ ] Intégration API Claude (correction)

### Semaine 2 — Features
- [ ] Traduction + sélecteur de langue cible
- [ ] Clipboard auto-paste à l'ouverture
- [ ] Raccourci clavier global (KeyboardShortcuts via SPM)
- [ ] Bouton copier le résultat

### Semaine 3 — Polish
- [ ] SettingsView : clé API, langue par défaut
- [ ] Stockage clé API dans Keychain
- [ ] Gestion des erreurs (réseau, API, clé manquante)
- [ ] Icône menu bar + animations de chargement
- [ ] Build release + distribution `.dmg`

---

## Points d'attention

| Sujet | Détail |
|-------|--------|
| **Sécurité** | Clé API stockée dans le Keychain, jamais en UserDefaults |
| **Entitlements** | `com.apple.security.network.client` requis pour HTTPS |
| **LSUIElement** | `true` dans Info.plist pour ne pas apparaître dans le Dock |
| **Accessibilité** | Permission Accessibility nécessaire pour lire la sélection active |
| **Sandboxing** | À activer si distribution App Store (restrictions réseau à prévoir) |

---

## Dépendances externes (optionnelles)

| Package | Usage | URL |
|---------|-------|-----|
| KeyboardShortcuts | Raccourcis globaux configurables | https://github.com/sindresorhus/KeyboardShortcuts |

---

## Modèle Claude recommandé

- **`claude-haiku-4-5`** pour la production : latence faible (~1s), coût minimal
- **`claude-sonnet-4-6`** si meilleure qualité de correction souhaitée
