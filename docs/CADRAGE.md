# Cadrage — Sparkle Rush

## 1. Objectif
Créer un jeu Roblox solo, livrable en quelques semaines, qui génère des Earned Robux
suffisants pour atteindre le seuil DevEx (30 000 Robux gagnés) et être converti en
argent réel.

Ce n'est pas un objectif de "faire le jeu parfait" : c'est un objectif de **boucle de
jeu qui marche + monétisation qui marche**, testé et itéré vite.

## 2. Pitch
Un simulateur de boutique cosmétique. Le joueur récolte des ingrédients, fabrique des
produits de beauté, les vend à des clients, et réinvestit dans des upgrades pour aller
plus vite et plus loin. Thème inspiré de l'expérience réelle d'Énora Cosmetics
(univers, vocabulaire, types de produits) sans lien commercial direct avec la marque.

## 3. Public cible
Joueurs Roblox habitués aux jeux "simulator/collector" (souvent 8-14 ans et au-delà),
qui aiment les boucles courtes de progression et la personnalisation (couleurs,
décor de boutique, skins d'outils).

## 4. Boucle de jeu (MVP)
1. Le joueur récolte des ingrédients dans une zone (clic / collision avec des nœuds).
2. Il combine les ingrédients à un poste de fabrication pour créer un produit.
3. Il vend le produit à un NPC client (ou dépose dans un point de vente automatique).
4. Il gagne de la monnaie ("Paillettes").
5. Il dépense la monnaie en upgrades : vitesse de récolte, capacité d'inventaire,
   accès à une nouvelle zone/recette.
6. Au palier final, il peut faire un "Rebirth" : reset de la progression contre un
   multiplicateur permanent de gains.

## 5. Scope MVP (ce qui est IN)
- 1 map, 2 zones de récolte, 3 types d'ingrédients.
- 3 recettes de produits.
- 1 système de vente (NPC ou machine automatique).
- 1 système de monnaie + sauvegarde (DataStore).
- 3-5 upgrades achetables en monnaie du jeu.
- 1 système de Rebirth basique.
- 2 Gamepasses (ex: Auto-Collect, 2x Gains).
- 1 Dev Product (ex: pack de Paillettes).
- Leaderboard simple (classement des joueurs par Rebirths ou monnaie totale).

## 6. Hors scope (pour une V2 future)
- Événements saisonniers, trading, animaux de compagnie, PvP, systèmes sociaux
  avancés (guildes), traduction multilingue, personnalisation poussée du personnage.

## 7. Monétisation
- **Gamepasses** (achat unique, permanent) : Auto-Collect, Double Gains, VIP (accès
  zone bonus).
- **Dev Products** (achetables plusieurs fois) : packs de monnaie premium, boost
  temporaire de vitesse.
- Pas de paywall bloquant : tout doit être jouable gratuitement, les achats accélèrent
  seulement la progression (règle d'or des simulators qui durent).

## 8. Stack technique
- **Roblox Studio** (rendu, physique, UI) + **Luau** (scripting).
- **Rojo** pour coder en local (VS Code / Claude Code) et synchroniser avec Studio au
  lieu de tout écrire dans l'éditeur Roblox.
- **Git/GitHub** pour le versioning et l'historique.
- DataStoreService pour la sauvegarde des joueurs.

## 9. Jalons (planning indicatif)
| Semaine | Livrable |
|---|---|
| 1 | Setup Rojo + Git, prototype de récolte + fabrication (sans art) |
| 2 | Système de monnaie, vente, sauvegarde DataStore |
| 3 | Upgrades, Rebirth, 2 Gamepasses + 1 Dev Product |
| 4 | Habillage visuel minimal, UI propre, playtest avec quelques amis |
| 5 | Publication, lancement, premiers ajustements selon retours/rétention |

## 10. Métriques de succès
- Rétention Jour 1 > 20-25 % (benchmark correct pour un petit simulator).
- Temps de session moyen > 5 minutes.
- Conversion visiteurs → acheteurs d'au moins un Gamepass > 1-2 %.

## 11. Risques identifiés
- **Découverte** : sans budget pub, le jeu peut rester invisible. Mitigation : lancer
  avec un nom/thumbnail clair, viser les catégories de recherche "simulator", partager
  sur les réseaux (TikTok courtes vidéos de gameplay).
- **Scope creep** : tentation d'ajouter des features avant d'avoir validé la boucle de
  base. Mitigation : respecter strictement la section 5/6 ci-dessus pour le MVP.
- **Luau débutant** : courbe d'apprentissage. Mitigation : commencer par des scripts
  simples et bien architecturés (voir `docs/ARCHITECTURE.md`), itérer petit à petit.
