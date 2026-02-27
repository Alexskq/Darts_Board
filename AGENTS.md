# AGENTS.md

## Contexte produit

App Rails pour fléchettes (ou jeux similaires) avec une seule fonctionnalité principale :

- Enregistrer une **partie terminée** en saisissant **l’ordre d’arrivée** des joueurs
- Attribuer des **points** en fonction du classement
- Afficher un **leaderboard global** des joueurs (points cumulés + stats simples)

Aucune saisie de scores pendant la partie. Pas de règles de jeu (501/Cricket) pour l’instant.

## Objectif du MVP (scope strict)

### User stories

1. En tant qu’utilisateur, je peux créer des joueurs (pseudo).
2. En tant qu’utilisateur, je peux créer une partie terminée en sélectionnant les joueurs et leur ordre (1..N).
3. En tant qu’utilisateur, je vois un leaderboard global trié par points décroissants.
4. En tant qu’utilisateur, je peux consulter l’historique des parties (liste simple) et supprimer une partie si besoin.

### Non-objectifs (hors scope)

- Authentification / multi-comptes
- Saisie des tirs / scores / tours
- Gestion des égalités
- Ligues / saisons / clubs
- Export / import
- API publique
- Notifications

## Stack technique (obligatoire)

- **Rails 8+**
- **Base de données : PostgreSQL**
- **JS : Importmap + Hotwire (Turbo + Stimulus)**
- **CSS : TailwindCSS**
- **Design system : shadcn/ui (version Rails-friendly via HTML + classes Tailwind)**
  - Utiliser des composants inspirés de shadcn/ui : Button, Card, Table, Input, Select, Dialog, Badge, Alert
  - Implémentation : partials Rails + Tailwind (pas de React requis)
  - Objectif : UI clean, moderne, cohérente, avec une mise en page “dashboard”

## Initialisation projet (référence)

Créer le projet avec Postgres et Importmap :

- `rails new darts_leaderboard -d postgresql --css tailwind --javascript importmap`

Ajouter Hotwire (si non présent) :

- `bin/rails turbo:install stimulus:install`

## Principes d’implémentation (importmap)

- Pas de bundler JS (pas de esbuild/vite/webpack)
- Stimulus uniquement pour les interactions simples du formulaire (ex: réordonner, validations UX, ajout/suppression de lignes)
- Favoriser le “HTML-first” + Turbo

## Règle de points (à implémenter)

Barème “dégressif selon le nombre de joueurs” :

- Si une partie a N joueurs, alors le joueur en position 1 gagne N points, position 2 gagne N-1, … position N gagne 1 point.
  Ex :
- 4 joueurs → [1er=4, 2e=3, 3e=2, 4e=1]

Pas d’égalité : `position` est unique par match.

## Modèle de données

### Tables

- `players`
  - `id`
  - `name` (string, unique, required)
  - `active` (boolean, default true)
  - timestamps

- `matches`
  - `id`
  - `played_on` (date, required, default today)
  - timestamps

- `match_results`
  - `id`
  - `match_id` (fk, required)
  - `player_id` (fk, required)
  - `position` (integer, required, >= 1)
  - `points` (integer, required, >= 0)
  - timestamps

### Relations

- Player has_many match_results
- Match has_many match_results, dependent: :destroy
- MatchResult belongs_to match and player

### Index & contraintes (PostgreSQL)

- index unique sur `players.name`
- index unique sur `match_results` : [`match_id`, `player_id`] (un joueur une fois par match)
- index unique sur `match_results` : [`match_id`, `position`] (une position unique par match)

### Validations (modèles)

- Player
  - presence `name`
  - uniqueness `name`
- Match
  - presence `played_on`
  - validate: au moins 2 résultats
- MatchResult
  - presence `match`, `player`, `position`, `points`
  - numericality `position >= 1`, `points >= 0`
  - uniqueness `player_id` scoped to match
  - uniqueness `position` scoped to match

## Création d’une partie (transaction + calcul points)

Création du match et de ses résultats dans une transaction :

- Entrée attendue : liste ordonnée de `player_ids` représentant le classement final.
- N = nombre de joueurs
- Pour i (0..N-1) :
  - position = i+1
  - points = N - i

Interdire la création si :

- N < 2
- player_ids contient des doublons
- player_ids contient un joueur inactif (si on choisit de filtrer côté UI)

## Écrans / routes (minimum)

### Leaderboard

- `GET /` → leaderboard global

Affiche pour chaque joueur actif :

- total_points = somme des points de tous ses match_results
- matches_played = count(match_results)
- wins = count(position == 1)

Tri :

1. total_points desc
2. wins desc
3. name asc

UI (Tailwind + shadcn-inspired) :

- Container : `max-w-4xl mx-auto px-4 py-8`
- Header : titre + CTA “Ajouter une partie”
- Table dans une Card : Rang, Joueur, Points, Parties, Victoires

### Joueurs

- `GET /players`
- `POST /players`
- `PATCH /players/:id`
- Optionnel : toggle active/inactive

UI :

- Liste dans une Card + Table
- Form “Nouveau joueur” avec Input + Button
- Actions : boutons simples (primary/secondary)

### Parties

- `GET /matches` (historique)
- `GET /matches/new`
- `POST /matches`
- `DELETE /matches/:id`

Form création match :

- played_on (date)
- classement final sous forme d’une liste ordonnée
  - MVP : dropdowns “Position 1..N” (simple et fiable)
  - Bonus : drag & drop via Stimulus (optionnel)
- Afficher les erreurs dans un Alert

Historique :

- Liste des matches triée par date
- Afficher top 3 + nombre de participants
- Bouton “Supprimer”

## UI / Design guidelines (Tailwind + shadcn-inspired)

- Utiliser Tailwind pour tout le style
- Composants (partials Rails) :
  - `shared/_card.html.erb`
  - `shared/_button.html.erb`
  - `shared/_table.html.erb`
  - `shared/_input.html.erb`
  - `shared/_select.html.erb`
  - `shared/_alert.html.erb`
- Classes cohérentes (focus ring, hover, spacing)
- Ne pas sur-designer : priorité à la lisibilité et à la vitesse

## Stimulus (importmap) — interactions autorisées (MVP)

- Ajouter / retirer des lignes de classement (si formulaire dynamique)
- Empêcher la sélection d’un même joueur 2 fois (UX)
- Recalculer/afficher les points prévisionnels en live (optionnel)

Ne pas dépendre de librairies JS lourdes ou d’un bundler.

## Queries attendues (exemples)

### Leaderboard (ActiveRecord / SQL)

Objectif : requête agrégée groupée par joueur :

- SUM(points) as total_points
- COUNT(\*) as matches_played
- SUM(CASE WHEN position = 1 THEN 1 ELSE 0 END) as wins

### Historique des matches

- order played_on desc, created_at desc
- includes(match_results: :player) pour éviter N+1

## Critères d’acceptation

- Je peux créer 2+ joueurs
- Je peux créer une partie avec N joueurs distincts et positions 1..N
- Les points sont attribués exactement selon la règle dégressive
- Le leaderboard reflète le cumul des points
- Supprimer une partie la retire immédiatement du leaderboard (car recalculé via somme)
- UI cohérente Tailwind et composants “shadcn-inspired”
- JS compatible importmap (Stimulus seulement)

## Checklist qualité

- Validations DB + modèle
- Transactions lors de la création match + résultats
- Pas de N+1 sur leaderboard / historique
- Erreurs claires (joueur dupliqué, N<2, etc.)
- Seed optionnel : 10 joueurs, 20 matches

## Notes

- Si une fonctionnalité semble “cool mais pas nécessaire”, elle est hors scope.
- Priorité : stabilité des données, simplicité UX, leaderboard fiable.
