-- =====================================================================
-- Projet GMM : création de la base de données
--
-- Ce script traduit docs/mld.md en SQL.
-- Docker l'exécute une seule fois, quand le volume de la base est vide.
--
-- L'ordre des tables est important : une table doit exister avant
-- qu'une clé étrangère (REFERENCES) puisse la désigner.
--
-- SERIAL : PostgreSQL génère l'id automatiquement (1, 2, 3...).
-- CHECK  : PostgreSQL refuse toute valeur qui n'est pas dans la liste.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Matériel
-- ---------------------------------------------------------------------

-- Catégorie de matériel (fauteuil roulant, lit médicalisé...)
CREATE TABLE category (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- Modèle de matériel, commun à plusieurs exemplaires
CREATE TABLE equipment_model (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    model VARCHAR(50) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    manual_path VARCHAR(255), -- chemin de la notice, facultatif
    category_id INTEGER NOT NULL REFERENCES category (id)
);

-- Exemplaire réel d'un modèle
CREATE TABLE equipment (
    id SERIAL PRIMARY KEY,
    serial_number VARCHAR(50) NOT NULL UNIQUE,
    purchase_date DATE NOT NULL,
    -- Disponible, En prêt, En maintenance, Réformé
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('available', 'on_loan', 'in_maintenance', 'retired')),
    is_archived BOOLEAN NOT NULL DEFAULT FALSE,
    equipment_model_id INTEGER NOT NULL REFERENCES equipment_model (id)
);


-- ---------------------------------------------------------------------
-- 2. Bénéficiaires et prêts
-- ---------------------------------------------------------------------

-- Type de bénéficiaire (particulier, cabinet médical, centre de soins)
CREATE TABLE beneficiary_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- Personne ou structure qui emprunte du matériel
CREATE TABLE beneficiary (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255), -- facultatif
    phone VARCHAR(20) NOT NULL,
    address VARCHAR(255) NOT NULL,
    beneficiary_type_id INTEGER NOT NULL REFERENCES beneficiary_type (id)
);

-- Prêt (ou location) d'un exemplaire à un bénéficiaire
CREATE TABLE loan (
    id SERIAL PRIMARY KEY,
    start_date DATE NOT NULL,
    expected_end_date DATE NOT NULL,
    actual_return_date DATE, -- vide tant que le matériel n'est pas rendu
    price NUMERIC(10, 2), -- montant total, vide pour un prêt gratuit
    equipment_id INTEGER NOT NULL REFERENCES equipment (id),
    -- RESTRICT : interdit de supprimer un bénéficiaire qui a déjà un prêt
    beneficiary_id INTEGER NOT NULL REFERENCES beneficiary (id) ON DELETE RESTRICT
);


-- ---------------------------------------------------------------------
-- 3. Utilisateurs et rôles
-- ---------------------------------------------------------------------

-- Utilisateur de l'application ("user" est un mot réservé de PostgreSQL)
CREATE TABLE app_user (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL -- jamais le mot de passe en clair
);

-- Rôle donnant des droits dans l'application
CREATE TABLE role (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- Lien entre utilisateurs et rôles : un utilisateur peut avoir plusieurs rôles
CREATE TABLE user_role (
    app_user_id INTEGER NOT NULL REFERENCES app_user (id),
    role_id INTEGER NOT NULL REFERENCES role (id),
    -- Clé primaire double : interdit de donner deux fois le même rôle
    PRIMARY KEY (app_user_id, role_id)
);


-- ---------------------------------------------------------------------
-- 4. Contrôle au retour du matériel
-- ---------------------------------------------------------------------

-- Fiche de contrôle remplie par le personnel médical
CREATE TABLE return_inspection (
    id SERIAL PRIMARY KEY,
    -- Conforme, Non conforme
    hygiene_status VARCHAR(20) NOT NULL
        CHECK (hygiene_status IN ('compliant', 'non_compliant')),
    observations TEXT, -- facultatif
    -- Usure faible, moyenne, forte
    wear_level VARCHAR(20) NOT NULL
        CHECK (wear_level IN ('low', 'medium', 'high')),
    -- Remise en circulation, Envoi en réparation, Mise au rebut
    decision VARCHAR(20) NOT NULL
        CHECK (decision IN ('return_to_service', 'repair', 'scrap')),
    inspection_date DATE NOT NULL,
    -- UNIQUE : une seule fiche de contrôle par prêt
    loan_id INTEGER NOT NULL UNIQUE REFERENCES loan (id),
    app_user_id INTEGER NOT NULL REFERENCES app_user (id)
);


-- ---------------------------------------------------------------------
-- 5. Données de départ (valeurs du cahier des charges)
-- ---------------------------------------------------------------------

INSERT INTO role (name) VALUES
    ('fleet_manager'),       -- Gestionnaire de parc
    ('beneficiary_manager'), -- Gestionnaire des bénéficiaires
    ('medical_staff');       -- Personnel Médical

INSERT INTO beneficiary_type (name) VALUES
    ('individual'),     -- Particulier
    ('medical_office'), -- Cabinet médical
    ('care_center');    -- Centre de soins
