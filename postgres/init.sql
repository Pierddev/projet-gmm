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
