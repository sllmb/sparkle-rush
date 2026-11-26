# Sparkle Rush 🧴✨

Simulateur de boutique cosmétique sur Roblox — récolte, fabrication, vente, upgrades,
rebirth. Projet solo avec objectif réaliste : atteindre le seuil du **Developer
Exchange Program (DevEx)** pour convertir les Robux gagnés en argent réel.

## Documentation
- [`docs/CADRAGE.md`](docs/CADRAGE.md) — objectif, scope MVP, monétisation, planning,
  risques.
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — organisation du code, choix
  techniques, prochaines étapes.

## Prérequis
- [Roblox Studio](https://create.roblox.com/) installé.
- [Rojo](https://rojo.space/) (recommandé via [Aftman](https://github.com/LPGhatguy/aftman)
  ou l'extension VS Code "Rojo").
- Un éditeur de code (VS Code, Claude Code...).

## Démarrer en local
```bash
# Installer Rojo si besoin (exemple avec aftman)
aftman add rojo-rbx/rojo

# Lancer le serveur Rojo depuis la racine du projet
rojo serve
```
Puis, dans Roblox Studio : installer le plugin Rojo, ouvrir un fichier `.rbxl` vide,
et cliquer sur "Connect" pour synchroniser `src/` avec le jeu.

## Structure du projet
```
sparkle-rush/
├── default.project.json      # Mapping Rojo (dossiers -> arborescence Roblox)
├── docs/
│   ├── CADRAGE.md
│   └── ARCHITECTURE.md
└── src/
    ├── ReplicatedStorage/
    │   ├── Config/            # Équilibrage du jeu (GameConfig.lua)
    │   └── Modules/           # Utilitaires partagés (Signal.lua...)
    ├── ServerScriptService/
    │   ├── Data/              # DataService (DataStore)
    │   ├── Services/          # CurrencyService, HarvestService...
    │   └── Main.server.lua    # Point d'entrée serveur
    └── StarterPlayer/
        └── StarterPlayerScripts/
            └── ClientMain.client.lua  # Point d'entrée client
```

## Statut
🚧 Squelette initial — boucle de jeu pas encore câblée aux RemoteEvents/UI.
Voir les `TODO` dans `Main.server.lua` et `ClientMain.client.lua`, et le planning
dans `docs/CADRAGE.md` (section 9).
