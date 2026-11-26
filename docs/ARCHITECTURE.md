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

## Convention pour créer un nœud interactif dans Studio (récolte ou fabrication)
Les nœuds de récolte et les postes de fabrication suivent exactement la même
convention — seul le tag et l'attribut changent (voir `INTERACTION_TYPES` dans
`ClientMain.client.lua`) :

| Type de nœud | Tag CollectionService | Attribut à ajouter | Exemple de valeur |
|---|---|---|---|
| Nœud de récolte | `HarvestNode` | `IngredientName` (String) | `"Petale"` |
| Poste de fabrication | `CraftStation` | `RecipeName` (String) | `"SavonParfume"` |
| Point de vente (temporaire) | `SellPoint` | `ProductName` (String) | `"SavonParfume"` |
| Panneau d'upgrade | `UpgradeStation` | `UpgradeName` (String) | `"VitesseRecolte"` |
| Borne de Rebirth | `RebirthStation` | *(aucun attribut)* | — |

Cas particulier : la borne de Rebirth n'a pas d'attribut (l'action ne dépend
d'aucun paramètre) et force un `ProximityPrompt.HoldDuration` de 3 secondes
(maintenir la touche, pas juste cliquer) pour éviter qu'un joueur réinitialise sa
progression par accident — sans avoir besoin de construire une UI de confirmation.

Étapes dans Studio, pour chaque nœud :
1. Placer une Part dans le Workspace.
2. Ajouter un `ProximityPrompt` en enfant de la Part.
3. Taguer la Part avec le tag correspondant (via l'onglet "Tag Editor" du plugin
   CollectionService, ou en Luau avec `CollectionService:AddTag(part, "HarvestNode")`).
4. Ajouter l'attribut String correspondant, avec une valeur qui existe bien dans
   `GameConfig.Ingredients` ou `GameConfig.Recipes`.

Aucune modification de code n'est nécessaire pour ajouter un nouveau nœud : le
client détecte automatiquement tout objet avec un de ces tags.

## Décision : vente simple d'abord, NPC ensuite
La vente "cible" du jeu est un NPC client animé qui se déplace via
`PathfindingService` et fait la queue (plusieurs clients en attente). C'est un
sous-système à part entière (machine à états, spawn/despawn, gestion de la file),
volontairement reporté : `SellService` existe déjà et ne changera pas quand le NPC
arrivera — seul ce qui *appelle* `SellService:Sell()` changera (un `SellPoint` fixe
aujourd'hui, un NPC à qui on parle demain). Objectif : valider la boucle de jeu
complète en premier, sans bloquer sur la partie la plus complexe techniquement.

### Plan pour le système NPC (V1.5, après validation de la boucle)
1. `CustomerSpawnerService` : fait apparaître un NPC (modèle avec Humanoid) à
   intervalle régulier, avec un produit aléatoire qu'il veut acheter.
2. File d'attente : une liste ordonnée de positions fixes ; chaque NPC vise la
   prochaine position libre via `Humanoid:MoveTo()` + `PathfindingService` pour
   contourner les obstacles.
3. Machine à états par NPC : `WalkingToQueue -> WaitingInQueue -> WalkingToCounter
   -> BeingServed -> Leaving`.
4. Quand un NPC atteint `BeingServed` et que le joueur interagit (ProximityPrompt
   sur le NPC), appeler `SellService:Sell(player, npc.WantedProduct)`.
5. Gérer les échecs de pathfinding (chemin bloqué) : NPC qui abandonne après un
   délai plutôt que de rester bloqué indéfiniment.

## Prochaines étapes techniques (dans l'ordre)
1. Construire tous les nœuds (récolte, fabrication, vente, upgrades, rebirth) dans
   Studio en suivant la convention ci-dessus, pour tester la boucle complète de
   bout en bout (récolte → fabrication → vente → monnaie → upgrade/rebirth).
2. Ajouter une UI minimale (ScreenGui) qui écoute `PlayerStateChanged` pour
   afficher monnaie/inventaire/produits en temps réel (actuellement invisible sans
   regarder les valeurs côté serveur).
3. Construire le système NPC décrit ci-dessus, en remplacement du `SellPoint`.
4. Intégrer `MarketplaceService` pour les Gamepasses/Dev Products une fois leurs IDs
   créés dans le Creator Hub (à renseigner dans `GameConfig.MonetizationIds`).
