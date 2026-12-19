# KICKSTORM

Simulateur de DJ hardtechno en 3D (Godot 4.8).

## Lancer
- **Sans Godot** : double-clique sur `KICKSTORM.exe`.
- **Avec Godot** : Importer → `project.godot` → **F5**.

Le premier lancement prépare les sons (environ 10 s), les suivants sont instantanés.

## Musique
Copie tes MP3 / OGG / WAV dans `music/`, puis menu **Musique → Recharger et analyser**.
Le BPM et le premier temps sont détectés automatiquement (sinon : nom `Titre 155bpm.mp3` ou TAP en jeu).

## Touches
| Deck A | Deck B | Action |
|---|---|---|
| A | U | Play / Pause |
| Z | I | Cue |
| E | O | Sync |
| R | P | Tap BPM |
| Q | J | Coupe les basses |
| S / D | K / L | Nudge |
| T (maintenir) | M (maintenir) | Roll |
| G | H | Casque (pré-écoute) |
| 1 2 3 4 | 7 8 9 0 | Hot cues (Maj = effacer) |
| F1 F2 F3 F4 | F5 F6 F7 F8 | Boucles 1 / 2 / 4 / 8 temps |

Pads : W sirène · X airhorn · C cris · B laser · N impact
Flèches : crossfader · V : caméra · Tab : aide · Échap : pause

## Carrière
- Agenda d'offres, carte du monde (11 villes, chacune avec son goût musical), voyages
- Véhicules (voiture, van, tour bus, jet), fatigue, burn-out, logement
- Manager, équipe (éclairagiste, ingé son, community manager, tour manager)
- Fans, top 100 mondial, rivaux, battles, interviews presse
- Sortie de tes propres morceaux (single, EP, album), charts
- Sponsors, merch, météo et saisons

## Contenu
- 14 morceaux générés (acid, hoover, screech, industriel) avec intro, breakdown et drop
- Waveforms, hot cues, boucles, roll, casque, 4 effets, 5 pads
- La foule détecte les drops, arrive et repart selon l'énergie
- 7 salles, 9 équipements, 14 succès, classement, tutoriel
- Jeu de lumière qui change de scène, brouillard volumétrique, CO2, pyro, confettis
- 5 caméras

## Version 7 : refonte visuelle « Broadcast festival premium »
- Nouvelle identité : logo KICKSTORM, icône, écran de chargement avec astuces.
- Menu principal en barre latérale avec icônes, en-tête de statistiques, transitions et sons d'interface.
- HUD de set façon retransmission TV (pastille LIVE, énergie, combo).
- Écran de résultats avec note S/A/B/C/D animée.
- Caméra « Réalisateur » par défaut (plans automatiques, flou de profondeur) ; V pour changer.
- Textures HD (béton, brique, métal, bois, sol, herbe, sable), étalonnage couleur et palettes de lumière propres à chaque salle.
- Détails de salle : affiches, bars, barrières, régie, panneaux de sortie, tours de délai.
- Personnages retravaillés (corps, visages, mains).

## Licences des ressources
- Polices Barlow Condensed et Inter : SIL Open Font License (assets/fonts).
- Icônes Lucide : licence ISC (assets/LICENSE_Lucide_icons_ISC.txt).
- Textures, affiches, logo : générés pour le projet.

## Version 8
- DJ et collabs : relations avec les autres DJ (Ennemi → Ami proche), messages et dîners, morceaux en collab, b2b joués à deux (vous enchaînez chacun votre tour), soirées en duo, offres de dates en b2b.
- Investissements : bar, parts de festival, appartement locatif, ton club, bourse fictive.
- Véhicules : moto, Sprinter, voiture de sport, hélicoptère, yacht, et location à la semaine.
- Maisons à acheter : Amsterdam, Tokyo, Berlin, château.
- Matériel de show : canons à bulles, jets CO2, lasers robotisés, cascade d'étincelles, kinetic lights, mur de flammes, hologramme, show de drones.
- Foule à l'échelle des vraies capacités, animations du DJ (dont une spéciale à chaque drop) et 8 visuels LED.

## Version 9
- Rappel : si la foule est chaude en fin de set, elle réclame un dernier morceau (ENTRÉE pour l'accepter).
- Tournées de 10 dates avec bonus de série, médias (Radio FG, HÖR, Boiler Room, Arte, BBC Radio 1, Mixmag), cérémonie annuelle du Top 100 DJ Mag.
- Ennemi juré : clashs, dates volées, sabotage, battle de revanche.
- Studio de production : séquence de kick, vrais samples CC0, lead, arrangement ; le morceau est enregistré dans le dossier musique. Demandes de remix payées selon la note.
- Messages des autres DJ (onglet Messages) : invitations, b2b, afters, demandes de conseils, clashs.
- Nouvelles villes et salles : Lyon (Nuits Sonores, La Sucrière), Bruxelles (Fuse), Tbilissi (Bassiani), Mexico (Patrick Miller), São Paulo (D-Edge).
- Événements en set : orage (envoie un drop !), fan sur scène (ESPACE), police (ESPACE pour négocier).
- Économie de saison : Ibiza x1,7 l'été, clubs mieux payés l'hiver, prix des voyages selon la saison.
- Samples : Stargate Sample Pack, CC0 (assets/samples).

## Version 10
- Closings de festival en B2B à 3 ou 4 DJ : chacun son tour aux platines.
- Réseaux sociaux (onglet Réseaux) : clips de tes sets, stories, annonces, posts provocateurs ; posts viraux.
- Fans : photos, autographes, fan-clubs par ville (bonus d'énergie quand tu joues dans leur ville).
- Santé : sommeil, alimentation (régime), forme (sport, salle) ; joue sur l'énergie et la récupération.
- Sets marathon (23 h - 7 h) au Berghain, Tresor, Bassiani… : fatigue en direct, touche Y pour boire.

## Version 11
- Son de la foule : ambiance qui suit l'énergie, clameur sur les drops, « OH ! » sur chaque temps des montées, huées si le calage déraille, sifflets quand ça tape fort (sons générés pour le jeu).
- Équilibrage complet testé sur des carrières simulées de 1 000 jours : la réputation dépend davantage de la qualité des sets (un bon DJ devient n°1 vers le jour 600, un DJ moyen vers le jour 850) ; santé qui tend vers tes habitudes au lieu de chuter.
- Moments uniques : la porte du Berghain, la dernière nuit du Printworks (le club ferme ensuite), ton premier closing au lever du soleil, le retour à la maison au Rex Club, le b2b avec ton idole n°1 mondial.

## Version 12
- Plein écran sans la barre de Windows (par défaut), F11 ou Alt+Entrée pour basculer, réglage dans Options.
- Circle pits et wall of death : la foule s'écarte pendant les longues montées puis se rentre dedans au drop.
- Masques (cagoule, masque LED, casque chromé, masque à gaz, crâne néon) et tenues de scène ; après 8 sets masqué, ton masque devient ta signature (+15 % de fans).
- Sets secrets : annoncé comme « Invité surprise », la foule doit te reconnaître (ton morceau, 2 drops, ou ton masque signature).
- Affiches de festival générées : ton nom grossit avec ton classement ; panneau géant dans les festivals.

## Version 13
- Son de foule : uniquement une clameur de stade sur les drops (sans sifflets).
- Caméra Réalisateur avec transitions douces entre les plans ; aucune caméra ne traverse plus les murs.
- Foule plus variée : débardeurs, t-shirts, manches longues, shorts, cheveux longs, casquettes, chignons, crêtes, crânes rasés, capuches, sacs à dos, silhouettes plus ou moins larges, tenues fluo.
- Infobulles : survole une statistique, un onglet, un bouton ou un réglage de la table de mix pour savoir à quoi il sert.

## Version 13.1 (chasse aux bugs)
- Tests automatiques : 45 sets (toutes les salles, tous les modes, b2b, closings, marathon, set secret, moments, battles, chaque incident, rappel), 900 clics au hasard dans tous les menus, 4 carrières de 900 jours avec actions au hasard, 7 productions studio extrêmes.
- Corrigé : hologramme mal construit dans les clubs à plafond bas ; un morceau sans kick obtenait une très bonne note ; morceaux trop courts au studio (minimum 12 mesures) ; accents supprimés des titres et caractères interdits possibles dans le nom de fichier.

## Version 14
- Toute la foule est animée : jusqu'à 45 000 vrais petits personnages (tête, bras, jambes) qui dansent, sautent, headbanguent et lèvent les bras, animés par la carte graphique ; seuls les plus lointains restent simplifiés.
- Interfaces recalibrées : barre latérale qui tient dans l'écran, textes longs qui passent à la ligne, table de mix plus compacte, fenêtre (mode fenêtré) à la taille de ton écran, réglage « Taille de l'interface » (80 à 110 %) dans Options.
