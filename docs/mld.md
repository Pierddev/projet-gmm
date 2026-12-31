# MLD : Modèle Logique de Données

Le MLD traduit le [MCD](mcd.md) en **tables**, avec les clés primaires et étrangères.

## Tables

**Gras** : clé primaire. `#` : clé étrangère.

- category (**id**, name)
- equipment_model (**id**, name, model, brand, manual_path, #category_id)
- equipment (**id**, serial_number, purchase_date, status, is_archived, #equipment_model_id)
- beneficiary_type (**id**, name)
- beneficiary (**id**, name, email, phone, address, #beneficiary_type_id)
- loan (**id**, start_date, expected_end_date, actual_return_date, price, #equipment_id, #beneficiary_id)
- return_inspection (**id**, hygiene_status, observations, wear_level, decision, inspection_date, #loan_id, #app_user_id)
- app_user (**id**, first_name, last_name, email, password_hash)
- role (**id**, name)
- user_role (**#app_user_id, #role_id**)

## Diagramme

- `PK` : clé primaire, toujours unique et obligatoire.
- `FK` : clé étrangère.
- `UK` : valeur unique.
- `optional` : colonne facultative, la valeur peut rester vide (`NULL`). Toute colonne sans cette mention est obligatoire (`NOT NULL`).
- `varchar(50)` : texte de 50 caractères au maximum.

```mermaid
erDiagram
    category ||--o{ equipment_model : "classe"
    equipment_model ||--o{ equipment : "se décline en"
    equipment ||--o{ loan : "est prêté par"
    beneficiary_type ||--o{ beneficiary : "type"
    beneficiary ||--o{ loan : "emprunte"
    loan ||--o| return_inspection : "est contrôlé par"
    app_user ||--o{ return_inspection : "valide"
    app_user ||--|{ user_role : "possède"
    role ||--o{ user_role : "est attribué par"

    category {
        integer id PK
        varchar(50) name UK
    }
    equipment_model {
        integer id PK
        varchar(100) name
        varchar(50) model
        varchar(50) brand
        varchar(255) manual_path "optional"
        integer category_id FK
    }
    equipment {
        integer id PK
        varchar(50) serial_number UK
        date purchase_date
        varchar(20) status
        boolean is_archived
        integer equipment_model_id FK
    }
    beneficiary_type {
        integer id PK
        varchar(50) name UK
    }
    beneficiary {
        integer id PK
        varchar(100) name
        varchar(255) email "optional"
        varchar(20) phone
        varchar(255) address
        integer beneficiary_type_id FK
    }
    loan {
        integer id PK
        date start_date
        date expected_end_date
        date actual_return_date "optional"
        numeric(10,2) price "optional"
        integer equipment_id FK
        integer beneficiary_id FK
    }
    return_inspection {
        integer id PK
        varchar(20) hygiene_status
        text observations "optional"
        varchar(20) wear_level
        varchar(20) decision
        date inspection_date
        integer loan_id FK, UK
        integer app_user_id FK
    }
    app_user {
        integer id PK
        varchar(50) first_name
        varchar(50) last_name
        varchar(255) email UK
        varchar(255) password_hash
    }
    role {
        integer id PK
        varchar(50) name UK
    }
    user_role {
        integer app_user_id PK, FK
        integer role_id PK, FK
    }
```

## Valeurs autorisées

| Colonne | Valeur en base | Signification |
| --- | --- | --- |
| `equipment.status` | `available` | Disponible |
| | `on_loan` | En prêt |
| | `in_maintenance` | En maintenance |
| | `retired` | Réformé |
| `return_inspection.hygiene_status` | `compliant` | Conforme |
| | `non_compliant` | Non conforme |
| `return_inspection.wear_level` | `low` | Usure faible |
| | `medium` | Usure moyenne |
| | `high` | Usure forte |
| `return_inspection.decision` | `return_to_service` | Remise en circulation |
| | `repair` | Envoi en réparation |
| | `scrap` | Mise au rebut |
| `role.name` | `fleet_manager` | Gestionnaire de parc |
| | `beneficiary_manager` | Gestionnaire des bénéficiaires |
| | `medical_staff` | Personnel Médical |
| `beneficiary_type.name` | `individual` | Particulier |
| | `medical_office` | Cabinet médical |
| | `care_center` | Centre de soins |

## Bon à savoir

- `user_role` vient de l'association « posséder » : un utilisateur a plusieurs rôles, et un rôle concerne plusieurs utilisateurs. Il faut donc une table entre les deux.
- `loan_id` est unique dans `return_inspection` : c'est ce qui garantit une seule fiche par prêt.
- `loan.beneficiary_id` utilise `ON DELETE RESTRICT` : un bénéficiaire qui a déjà un prêt ne peut pas être supprimé, ce qui conserve l'historique.
- `actual_return_date` reste vide tant que le matériel n'est pas rendu.
- `price` est facultatif : c'est le montant total d'une location, vide pour un prêt gratuit.
- `manual_path` est limité à 255 caractères : c'est un chemin relatif vers un fichier du serveur, donc il reste court.
- La table s'appelle `app_user` car `user` est un mot réservé dans PostgreSQL.
- `password_hash` contient le mot de passe haché, jamais le mot de passe en clair.

## Règles à vérifier dans l'API

La structure des tables ne suffit pas à garantir ces règles :

- Un utilisateur doit avoir au moins un rôle.
- Seul un exemplaire `available` et non archivé peut être prêté.
- Enregistrer un prêt fait passer l'exemplaire à `on_loan`.
- Un exemplaire `on_loan` ne peut pas être archivé.
- `expected_end_date` et `actual_return_date` ne peuvent pas être avant `start_date`, et `price` ne peut pas être négatif.
- Seul un utilisateur ayant le rôle `medical_staff` (Personnel Médical) peut valider une fiche de contrôle.
- Une fiche de contrôle ne peut être validée que si `actual_return_date` est remplie.
- Un exemplaire rendu reste `on_loan` jusqu'à la validation de sa fiche.
- La décision de la fiche change ensuite l'état de l'exemplaire :
  `return_to_service` donne `available`, `repair` donne `in_maintenance`, `scrap` donne `retired`.

## Le tableau de suivi

Ces informations se calculent, aucune table supplémentaire n'est nécessaire :

| Besoin | Calcul |
| --- | --- |
| Taux de matériel emprunté | Exemplaires `on_loan` / exemplaires non archivés et non réformés. |
| Articles en rupture | Modèles ayant au moins un exemplaire non archivé et non réformé, mais aucun `available` parmi ceux-ci. |
| Retards | Prêts sans `actual_return_date` et dont `expected_end_date` est dépassée. |
