# Projet BTS SIO SLAM — Contexte GSB (Galaxy Swiss Bourdin)

**Module :** Conception et développement d'applications (SLAM)

**Sujet :** Application de gestion et de suivi du matériel de mobilité (GMM)

**Architecture :** Application 3-tiers conteneurisée

## 1. Contexte du projet

Le laboratoire **Galaxy Swiss Bourdin (GSB)**, issu de la fusion entre le géant américain _Galaxy Pharmacorp_ et le laboratoire européen _Swiss Bourdin_, dispose d'un département dédié à la mise à disposition de matériel médical adapté à la mobilité (fauteuils roulants électriques, lits médicalisés, verticalisateurs, etc.).

Ces équipements sont régulièrement **prêtés ou loués** à des particuliers, des cabinets médicaux ou des centres de soins. Afin d'assurer un suivi strict de la sécurité et de l'hygiène, **chaque retour de matériel doit obligatoirement faire l'objet d'un contrôle d'état et de conformité** réalisé par un personnel médical habilité (ergothérapeutes, techniciens biomédicaux).

Le service informatique du laboratoire souhaite moderniser son système d'information en développant une nouvelle application en client lourd conteneurisée.

## 2. Architecture technique imposée

L'application doit respecter une architecture découplée moderne :

- **Python :** GUI TKinter ou TUI Textual
- **Back-end :** Python (Fast API) sous forme d'**API REST API-first**.
- **Documentation API :** Swagger / OpenAPI intégré.
- **Base de données :** PostgreSQL.
- **Déploiement & Environnement :** Conteneurisation intégrale avec **Docker & Docker Compose** (`frontend`, `backend`, `database`).
    

## 3. Travail à réaliser (Cahier des charges fonctionnel)

### Gestion du parc de matériel

- Consulter la liste du matériel avec filtres (par état, disponibilité, catégorie).
- Ajouter, modifier et archiver une fiche matériel (numéro de série, date d'achat, nom, modèle, marque, notice d'utilisation, catégorie, état courant : _Disponible, En prêt, En maintenance, Réformé_).
    

### Gestion des prêts / locations

- Enregistrer une mise à disposition (association d'un matériel à un bénéficiaire avec dates de début et de fin prévues).
- Consulter l'historique des prêts pour un équipement donné.
- Consulter l'historique des prêts des bénéficiaires

### Tableau de suivi
- Affichage de statistiques sur le taux de matériel emprunté
- Affichage des articles en rupture
- Suivi des bénéficiaires en retards sur les retours
    

### Suivi médical au retour du matériel

- Saisir une **fiche de contrôle de retour** par un membre du personnel médical habilité :
    - Matériel concerné et prêt associé.
    - Statut d'hygiène et de désinfection (Conforme / Non conforme).
    - État mécanique/électronique (Observations, niveau d'usure).
    - Décision médicale : _Remise en circulation_, _Envoi en réparation_, _Mise au rebut_.
    - Date du diagnostic
        
- Seul un utilisateur ayant le rôle **« Personnel Médical »** peut valider une fiche de retour.
    

### Securité et Authentification

- Mettre en place une authentification sécurisée via l'API (JWT).
- Gestion des rôles : 
    - **Gestionnaire de parc** : CRUD matériel et prêts
    - **Gestionnaire des bénéficiaires** : CRUD bénéficiaires
    - **Personnel Médical** : Saisie des contrôles de retour
- Un utilisateur peut avoir plusieurs rôles
    

## 4. Livrables attendus

- **Dépôt Git** contenant le code source complet du projet
- **Fichier `docker-compose.yml`** permettant de lancer l'intégralité du projet en une commande (`docker compose up -d`)
- **Documentation API Swagger** accessible directement via le back-end
- **Schéma Relationnel de Données (MCD / MLD)** de la base PostgreSQL
- **Fichier `README.md`** expliquant la procédure d'installation et de déploiement local
    