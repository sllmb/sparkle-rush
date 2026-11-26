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

## État actuel
- `DataService` : chargement/sauvegarde DataStore fonctionnels (profil par défaut
  si pas de données existantes), sauvegarde périodique toutes les 2 minutes.
- `CurrencyService` : ajout/dépense de monnaie, applique le multiplicateur de
  rebirth.
- `HarvestService` : logique de récolte avec vérification de capacité d'inventaire.
- `Remotes` (ReplicatedStorage/Modules) : registre central des RemoteEvents, créés
  une fois par `Remotes.CreateAll()` au démarrage serveur.
- Boucle de récolte câblée de bout en bout : un nœud taggé `HarvestNode` (avec un
  `ProximityPrompt` + attribut `IngredientName`) déclenche `HarvestRequest` côté
  client ; le serveur vérifie un cooldown anti-triche basé sur le vrai temps de
  récolte avant d'appeler `HarvestService:Harvest`.
- Pas encore d'UI ni de fabrication/vente — voir ci-dessous.

## Convention pour créer un nœud de récolte dans Studio
1. Placer une Part dans le Workspace (zone de récolte).
2. Ajouter un `ProximityPrompt` en enfant de la Part.
3. Taguer la Part avec CollectionService : tag `HarvestNode`.
4. Ajouter un attribut String `IngredientName` sur la Part (ex: `"Petale"`, doit
   correspondre à une clé de `GameConfig.Ingredients`).
Aucune modification de code n'est nécessaire pour ajouter un nouveau nœud : le
client détecte automatiquement tout objet avec ce tag.

## Prochaines étapes techniques (dans l'ordre)
1. Construire quelques nœuds de récolte dans Studio en suivant la convention
   ci-dessus, pour tester la boucle de bout en bout.
2. Ajouter `CraftingService` (combine les ingrédients selon `GameConfig.Recipes`)
   + le `RemoteEvent` `CraftRequest` (déjà déclaré dans `Remotes.lua`, pas encore
   connecté côté serveur).
3. Ajouter `SellService` (vente à un NPC ou une machine) via `SellRequest`.
4. Ajouter `UpgradeService` et `RebirthService` (suivent le même patron que
   `CurrencyService`), connectés à `BuyUpgradeRequest`.
5. Ajouter une UI minimale (ScreenGui) qui écoute `PlayerStateChanged` pour
   afficher monnaie/inventaire en temps réel.
6. Intégrer `MarketplaceService` pour les Gamepasses/Dev Products une fois leurs IDs
   créés dans le Creator Hub (à renseigner dans `GameConfig.MonetizationIds`).
