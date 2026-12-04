CREATE TABLE journal (
    id_journal SERIAL PRIMARY KEY,
    code_journal VARCHAR(10) NOT NULL UNIQUE,
    libelle VARCHAR(100) NOT NULL
);

CREATE TABLE periode (
    id_periode SERIAL PRIMARY KEY,
    annee INT NOT NULL,
    mois INT NOT NULL CHECK (mois BETWEEN 1 AND 12),
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    statut_cloture VARCHAR(15) NOT NULL DEFAULT 'OUVERTE' CHECK (statut_cloture IN ('OUVERTE','CLOTURE'))
    UNIQUE (annee, mois),
    CHECK (date_fin >= date_debut)
);

CREATE TABLE compte (
    id_compte SERIAL PRIMARY KEY,
    numero_compte VARCHAR(20) NOT NULL UNIQUE,
    libelle_compte VARCHAR(150) NOT NULL,
    type_compte VARCHAR(20) NOT NULL CHECK (type_compte IN ('ACTIF','PASSIF','CHARGE','PRODUIT'))   
);

CREATE TABLE ecriture (
    id_ecriture SERIAL PRIMARY KEY,
    date_ecriture DATE NOT NULL,
    libelle_piece VARCHAR(255) NOT NULL,
    devise VARCHAR(3) NOT NULL DEFAULT 'HTG' CHECK (devise IN('HTG','USD')),
    taux_change NUMERIC(10,4) DEFAULT 1.0000 CHECK (taux_change > 0),
    date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    auteur_id INT NOT NULL,
    id_journal INT NOT NULL REFERENCES journal(id_journal) ON DELETE RESTRICT,
    id_periode INT NOT NULL REFERENCES periode(id_periode) ON DELETE RESTRICT,
    id_ecriture_contrepasee INT UNIQUE REFERENCES ecriture(id_ecriture) ON DELETE RESTRICT
);

CREATE TABLE ligne_ecriture (
    id_ligne SERIAL PRIMARY KEY,
    montant_debit_htg NUMERIC(15,2)  NOT NULL DEFAULT 0.00 CHECK(montant_debit_htg >=0),
    montant_credit_htg NUMERIC(15,2) NOT NULL DEFAULT 0.00 CHECK(montant_credit_htg >=0),
    montant_devise NUMERIC(15, 2) NOT NULL DEFAULT 0.00 CHECK (montant_devise >=0),
    id_ecriture INT NOT NULL REFERENCES ecriture(id_ecriture) ON DELETE RESTRICT,
    id_compte INT NOT NULL REFERENCES compte(id_compte) ON DELETE RESTRICT,
    CHECK(
        (montant_debit_htg > 0 AND montant_credit_htg = 0) OR
        (montant_credit_htg > 0 AND montant_debit_htg = 0)     
    )
);

CREATE TABLE compte_bancaire (
    id_banque SERIAL PRIMARY KEY,
    nom_banque VARCHAR(100) NOT NULL,
    numero_compte_bancaire VARCHAR(50) NOT NULL UNIQUE,
    devise VARCHAR(3) NOT NULL DEFAULT 'HTG' CHECK (devise IN ('HTG', 'USD')),
    id_compte INT NOT NULL UNIQUE REFERENCES compte(id_compte) ON DELETE RESTRICT
);

CREATE TABLE immobilisation (
    id_immo SERIAL PRIMARY KEY,
    designation VARCHAR(150) NOT NULL,
    date_acquisition DATE NOT NULL,
    valeur_origine NUMERIC(15,2) NOT NULL CHECK (valeur_origine > 0),
    duree_amortissement INT NOT NULL CHECK (duree_amortissement > 0),
    id_compte INT NOT NULL REFERENCES compte(id_compte) ON DELETE RESTRICT
);

    