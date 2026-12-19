<div align="center">

<img src="assets/brand/wordmark.png" alt="KICKSTORM" width="520">

### Simulateur de carrière de DJ hardtechno en 3D

Mixe en direct, fais bouger des foules de 80 000 personnes et passe du Rex Club au n°1 mondial.

![Godot](https://img.shields.io/badge/Godot-4.8-478CBF?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/GDScript-100%25-355570)
![Plateforme](https://img.shields.io/badge/plateforme-Windows-0078D6?logo=windows&logoColor=white)
![Version](https://img.shields.io/badge/version-14-E0303A)
[![Télécharger](https://img.shields.io/badge/télécharger-KICKSTORM.exe-2ea043?logo=github)](https://github.com/guerguet-matisse/kickstorm/releases/latest/download/KICKSTORM.exe)
![Statut](https://img.shields.io/badge/statut-en%20développement-F2B33D)

</div>

---

![Set en direct](docs/screenshots/set-live.jpg)

## Sommaire

- [Présentation](#présentation)
- [Fonctionnalités](#fonctionnalités)
- [Captures d'écran](#captures-décran)
- [Installation](#installation)
- [Commandes](#commandes)
- [Architecture technique](#architecture-technique)
- [Qualité et tests](#qualité-et-tests)
- [Crédits et licences](#crédits-et-licences)

## Présentation

**KICKSTORM** est un jeu de DJ en 3D, entièrement codé en GDScript avec Godot 4. Il réunit deux jeux en un :

- **une vraie table de mix** : deux platines avec waveforms, calage du BPM, hot cues, boucles, effets et pads, jouable avec tes propres morceaux ;
- **une simulation de carrière** : agenda, voyages, équipe, finances, réputation, rivalités et classement mondial.

Chaque set est noté selon l'énergie de la foule, la propreté des transitions et l'impact des drops, et la foule réagit en temps réel.

## Fonctionnalités

### Mix en direct
- 2 decks avec waveforms, synchronisation, tap BPM, nudge, roll et pré-écoute au casque
- 4 hot cues et boucles de 1 à 8 temps par deck, 4 effets, 5 pads de show
- Détection automatique du BPM et du premier temps sur tes MP3, OGG ou WAV
- 14 morceaux hardtechno générés (acid, hoover, screech, industriel)
- Studio de production avec de vrais samples CC0 : séquence de kick, lead, arrangement et export

### Salles et foule
- 22 salles et festivals inspirés de lieux réels (Rex Club, Berghain, Tresor, Bassiani, Printworks, Awakenings…) dans 18 villes, avec leurs **vraies capacités**
- Jusqu'à **45 000 personnages animés sur le GPU** (danse, sauts, headbang), le reste de la foule en version simplifiée
- Circle pits et wall of death au moment des drops
- Lumières, brouillard volumétrique, lasers, CO2, pyrotechnie, hologramme, show de drones
- Caméra « Réalisateur » avec transitions douces et sans traverser les murs

### Carrière
- Offres de dates, tournées de 10 dates, saisons (Ibiza l'été, clubs l'hiver)
- B2B à 2, 3 ou 4 DJ, collabs, relations, messages des autres DJ, ennemi juré et battles
- Top 100 DJ Mag, interviews (Boiler Room, Mixmag, BBC Radio 1…), réseaux sociaux, fan-clubs
- Équipe, santé (sommeil, alimentation, forme), fatigue et burn-out, sets marathon de 23 h à 7 h
- Véhicules, location, maisons, investissements, matériel de show
- Masques et tenues de scène, sets secrets, affiches de festival générées
- Moments scénarisés : la porte du Berghain, la dernière nuit du Printworks, un closing au lever du soleil…
- Événements aléatoires : orage, fan sur scène, coupure de courant, police
- 26 succès

## Captures d'écran

| Foule animée | Écran de résultats | Menu de carrière |
|:---:|:---:|:---:|
| ![Foule](docs/screenshots/foule.jpg) | ![Résultats](docs/screenshots/resultats.jpg) | ![Menu](docs/screenshots/menu.jpg) |

## Installation

### Version prête à jouer (Windows)
1. Télécharge **[KICKSTORM.exe](https://github.com/guerguet-matisse/kickstorm/releases/latest/download/KICKSTORM.exe)** (dernière version, 119 Mo) ou consulte les [Releases](../../releases).
2. Lance-le. Le premier démarrage prépare les sons (environ 10 s).

### Depuis les sources
1. Installe [Godot 4.8](https://godotengine.org/download).
2. Clone le dépôt :
   ```bash
   git clone https://github.com/guerguet-matisse/kickstorm.git
   ```
3. Dans Godot : **Importer** → `project.godot` → **F5**.

### Ajouter ta musique
Copie tes fichiers dans `music/`, puis va dans **Musique → Recharger et analyser**.
Si la détection du BPM se trompe, nomme le fichier `Titre 155bpm.mp3` ou utilise TAP en jeu.

## Commandes

| Deck A | Deck B | Action |
|:---:|:---:|---|
| A | U | Play / Pause |
| Z | I | Cue |
| E | O | Sync |
| R | P | Tap BPM |
| Q | J | Couper les basses |
| S / D | K / L | Nudge |
| T (maintenir) | M (maintenir) | Roll |
| G | H | Casque (pré-écoute) |
| 1 2 3 4 | 7 8 9 0 | Hot cues (Maj = effacer) |
| F1 à F4 | F5 à F8 | Boucles 1 / 2 / 4 / 8 temps |

| Touche | Action |
|:---:|---|
| W X C B N | Pads : sirène, airhorn, cris, laser, impact |
| ← → | Crossfader |
| V | Changer de caméra |
| Entrée | Accepter le rappel en fin de set |
| Espace | Réagir aux incidents |
| Y | Boire (sets marathon) |
| Tab | Aide |
| F11 / Alt+Entrée | Plein écran / fenêtré |
| Échap | Pause |

## Architecture technique

Tout le jeu est construit en code depuis une scène unique, sans assets 3D externes.

```
KICKSTORM/
├── main.tscn              Scène racine
├── scripts/
│   ├── main.gd            Menus, navigation, écrans de résultats
│   ├── game_state.gd      Autoload : données, sauvegarde, réglages
│   ├── career.gd          Systèmes de carrière (offres, économie, relations…)
│   ├── gig.gd             Set en direct : console, notation, incidents
│   ├── deck.gd            Lecture, BPM, cues, boucles
│   ├── synth.gd           Génération des morceaux et du studio
│   ├── club.gd            Salles 3D, lumières, caméra Réalisateur
│   ├── crowd.gd           Foule (MultiMesh + shaders GPU), circle pits
│   ├── show_fx.gd         Effets de show (lasers, CO2, drones…)
│   ├── venues.gd          Décors et palettes par salle
│   ├── dj_model.gd        Personnage du DJ, masques et tenues
│   └── ui_theme.gd        Thème « Broadcast », infobulles
├── assets/                Polices, icônes, textures, samples, logo
└── music/                 Tes morceaux
```

Points techniques :
- **Foule** : `MultiMesh` pour les personnages proches, shader de vertex qui anime des humanoïdes low-poly par instance (rythme, énergie, drops) pour des dizaines de milliers de spectateurs.
- **Audio** : synthèse procédurale des morceaux, samples PCM bruts chargés à l'exécution, analyse BPM et premier temps.
- **Interface** : thème entièrement en code, mise à l'échelle `canvas_items`, taille d'interface réglable de 80 à 110 %.

## Qualité et tests

Le projet a été vérifié avec des tests automatiques en mode headless :
- 45 sets couvrant toutes les salles, tous les modes et chaque incident
- 900 clics aléatoires dans tous les menus
- 4 carrières simulées de 900 jours avec des actions aléatoires
- Équilibrage validé sur des carrières de 1 000 jours (un bon DJ atteint le n°1 vers le jour 600)

L'historique détaillé des versions est dans [CHANGELOG.md](CHANGELOG.md).

## Crédits et licences

**Conception :** Matisse Guerguet, avec l'assistance de Claude (Anthropic).

| Ressource | Licence |
|---|---|
| Polices Barlow Condensed et Inter | SIL Open Font License (`assets/fonts`) |
| Icônes Lucide | ISC (`assets/LICENSE_Lucide_icons_ISC.txt`) |
| Samples Stargate Sample Pack | CC0 (`assets/samples`) |
| Textures, affiches, logo, sons de foule | Créés pour le projet |

Les noms de clubs, festivals et médias réels servent seulement de décor : le jeu n'est affilié à aucun d'entre eux.

© 2026 Matisse Guerguet. Tous droits réservés.
