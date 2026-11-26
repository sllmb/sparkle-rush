# Architecture technique — Sparkle Rush

## Principe général
Architecture "Services" classique en Roblox/Luau :
- Un **Service** = un ModuleScript côté serveur responsable d'un domaine précis
  (monnaie, récolte, sauvegarde...). Un seul service est "propriétaire" d'une donnée.
- Les scripts d'entrée (`Main.server.lua`, `ClientMain.client.lua`) ne contiennent
  presque pas de logique : ils initialisent et câblent les services entre eux.
- La communication client ↔ serveur passe uniquement par des `RemoteEvent` /
  `RemoteFunction` placés dans `ReplicatedStorage`.
- Toute donnée d'équilibrage (prix, recettes, coûts d'upgrade) vit dans
  `ReplicatedStorage/Config/GameConfig.lua`, jamais codée en dur dans un service.

## Pourquoi Rojo plutôt que coder dans l'éditeur Roblox ?
- Permet de versionner le code avec Git/GitHub (l'éditeur Roblox Studio seul ne le
  permet pas nativement).
- Permet de coder avec un éditeur externe (VS Code, Claude Code) avec autocomplétion,
  recherche multi-fichiers, historique de modifications propre.
- `default.project.json` décrit comment les dossiers de `src/` sont "mappés" dans
  l'arborescence Roblox (ServerScriptService, ReplicatedStorage, etc.) quand Rojo
  synchronise avec Studio.

## Flux de démarrage
1. `Main.server.lua` se lance automatiquement (ServerScriptService).
2. Il `require()` les ModuleScripts de services (`DataService`, `CurrencyService`,
   `HarvestService`).
3. `DataService` écoute `Players.PlayerAdded` pour charger le profil du joueur
   depuis le DataStore.
4. Les autres services lisent/modifient ce profil via `DataService:Get(player)`.

## État actuel (squelette)
- `DataService` : chargement/sauvegarde DataStore fonctionnels (profil par défaut
  si pas de données existantes), sauvegarde périodique toutes les 2 minutes.
- `CurrencyService` : ajout/dépense de monnaie, applique le multiplicateur de
  rebirth.
- `HarvestService` : logique de récolte avec vérification de capacité d'inventaire.
- Rien n'est encore câblé aux `RemoteEvent` ni à une UI — voir les `TODO` dans
  `Main.server.lua` et `ClientMain.client.lua` pour les prochaines étapes (semaine 1
  du planning dans `CADRAGE.md`).

## Prochaines étapes techniques (dans l'ordre)
1. Créer les `RemoteEvent`/`RemoteFunction` nécessaires et les câbler.
2. Construire les nœuds de récolte (parties physiques + `ProximityPrompt`) dans
   Studio, pas en Luau — le placement visuel se fait dans l'éditeur.
3. Ajouter `CraftingService` (combine les ingrédients selon `GameConfig.Recipes`).
4. Ajouter `UpgradeService` et `RebirthService` (suivent le même patron que
   `CurrencyService`).
5. Intégrer `MarketplaceService` pour les Gamepasses/Dev Products une fois leurs IDs
   créés dans le Creator Hub (à renseigner dans `GameConfig.MonetizationIds`).
