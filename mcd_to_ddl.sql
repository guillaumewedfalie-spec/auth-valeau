CREATE TABLE unite_vente(
    id_unite SERIAL PRIMARY KEY,
    libelle VARCHAR(50) NOT NULL
);

CREATE TABLE produit(
    id_produit SERIAL PRIMARY KEY,
    nom_produit VARCHAR(100) NOT NULL
    id_unite INT REFERENCES unite_vente(id_unite)
);

CREATE TABLE prix(
    id_prix SERIAL PRIMARY KEY,
    valeur DECIMAL(10,2) NOT NULL,
    date_application DATE NOT NULL,
    id_produit INT REFERENCES produit(id_produit)
);

CREATE TABLE equipement(
    id_equipement SERIAL PRIMARY KEY;
    nom_equipement VARCHAR(100) NOT NULL,
    statut VARCHAR(50)
);

CREATE TABLE intervention_maintenance(
    id_intervention SERIAL PRIMARY KEY,
    description TEXT,
    date_intervention TIMESTAMP NOT NULL, 
    id_equipement INT REFERENCES equipement(id_equipement)
);

CREATE TABLE intrant(
    id_intrant SERIAL PRIMARY KEY,
    nom_intrant VARCHAR(100) NOT NULL
);

CREATE TABLE lot(
    id_lot SERIAL PRIMARY KEY,
    code_lot VARCHAR(50) UNIQUE NOT NULL,
    date_production TIMESTAMP NOT NULL,
    id_produit INT REFERENCES produit(id_produit)
);

CREATE TABLE mesure_qualite(
    id_mesure SERIAL PRIMARY KEY,
    valeur_mesure DECIMAL(10,2) NOT NULL,
    conforme BOOLEAN NOT NULL,
    id_lot INT REFERENCES lot(id_lot)
);

CREATE TABLE consommation_lot_intrant(
    id_lot INT REFERENCES lot(id_lot),
    id_intrant INT REFERENCES intrant(id_intrant),
    quantite_consommee DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_lot, id_intrant)
);

CREATE TABLE allocation_lot(
    id_allocation SERIAL PRIMARY KEY,
    usage_prevu VARCHAR(100),
    id_lot INT REFERENCES lot(id_lot)
);

CREATE TABLE perte(
    id_perte SERIAL PRIMARY KEY,
    quantite_perdue DECIMAL(10,2) NOT NULL,
    motif TEXT,
    id_lot INT REFERENCES lot(id_lot)
);

CREATE TABLE rebut(
    id_rebut SERIAL PRIMARY KEY,
    quantite_rebut DECIMAL(10,2) NOT NULL,
    motif TEXT,
    id_lot INT REFERENCES lot(id_lot)
);

CREATE TABLE article(
    id_article SERIAL PRIMARY KEY,
    designation VARCHAR(100) NOT NULL,
    code_barre VARCHAR(50)
);

CREATE TABLE mouvement_stock(
    id_mouvement SERIAL PRIMARY KEY,
    type_mouvement VARCHAR(10) CHECK (type_mouvement IN ('ENTREE', 'SORTIE')),
    quantite DECIMAL(10,2) NOT NULL,
    date_mouvement TIMESTAMP NOT NULL,
    id_article INT REFERENCES article(id_article)
);

CREATE TABLE inventaire(
    id_inventaire SERIAL PRIMARY KEY,
    date_inventaire DATE NOT NULL,
    cloture BOOLEAN DEFAULT FALSE
);

CREATE TABLE ligne_inventaire(
    id_ligne_inv SERIAL PRIMARY KEY,
    quantite_constatee DECIMAL(10,2) NOT NULL,
    id_inventaire INT REFERENCES inventaire(id_inventaire),
    id_article INT REFENCES article(id_article)
);

CREATE TABLE client(
    id_client SERIAL PRIMARY KEY,
    nom_client VARCHAR(100) NOT NULL,
    telephone VARCHAR(20)
);

CREATE TABLE vente(
    id_vente SERIAL PRIMARY KEY,
    date_vente TIMESTAMP NOT NULL,
    id_client INT REFERENCES client(id_client)
);

CREATE TABLE ligne_vente(
    id_ligne_vente SERIAL PRIMARY KEY,
    quantite INT NOT NULL,
    prix_unitaire_applique DECIMAL(10,2) NOT NULL,
    id_vente int REFERENCES vente(id_vente),
    id_produit INT REFERENCES produit(id_produit)
);

CREATE TABLE facture_recu(
    id_facture VARCHAR(50) UNIQUE NOT NULL,
    numero_facture VARCHAR(10,2) NOT NULL,
    montant_total DECIMAL(10,2) NOT NULL,
    id_vente INT REFERENCES vente(id_vente)
);

CREATE TABLE encaissement(
    id_encaissement SERIAL PRIMARY KEY,
    montant_encaisse DECIMAL(10,2) NOT NULL,
    mode_paiement VARCHAR(50),
    id_facture INT REFERENCES facture_recu(id_facture)
);

CREATE TABLE note_credit(
    id_note_credit SERIAL PRIMARY KEY,
    montant_credit DECIMAL(10,2) NOT NULL,
    motif TEXT,
    id_facture INT REFERENCES facture_recu(id_facture)
);

CREATE TABLE chauffeur(
    id_chauffeur SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    permis VARCHAR(50)
);

CREATE TABLE vehicule(
    id_vehicule SERIAL PRIMARY KEY,
    immatriculation VARCHAR(20) UNIQUE NOT NULL,
    modele VARCHAR(50)
);

CREATE TABLE tournee(
    id_tournee SERIAL PRIMARY KEY,
    date_tournee DATE NOT NULL,
    id-chauffeur INT REFERENCES chauffeur(id-chauffeur)
    id_vehicule INT REFERENCES vehicule(id_vehicule)
);

CREATE TABLE fiche_chargement(
    id_fiche SERIAL PRIMARY KEY,
    statut_validation BOOLEAN DEFAULT FALSE,
    id_tournee INT REFERENCES tournee(id_tournee)
);

CREATE TABLE ligne-tournee(
    id_ligne_tournee SERIAL PRIMARY KEY,
    ordre_livraison INT NOT NULL,
    id_tournee INT REFERENCES tournee(id_tournee),
    id_vente INT REFERENCES vente(id-vente)
);

CREATE TABLE dette_chauffeur(
    id_dette SERIAL PRIMARY KEY,
    montant DECIMAL(10,2) NOT NULL,
    motif VARCHAR(50) CHECK (motif IN ('CREDIT', 'AVANCE', 'ECART')),
    id_chauffeur INT REFERENCES chauffeur(id_chauffeur)
);

CREATE TABLE remboursement(
    id_remboursement SERIAL PRIMARY KEY,
    montant_rembourse DECIMAL(10,2) NOT NULL,
    id_dette INT REFERENCES dette_chauffeur(id_dette)
);

CREATE TABLE depense_tournee(
    id_depense SERIAL PRIMARY KEY,
    montant DECIMAL(10,2) NOT NULL,
    nature VARCHAR(100),
    id_tournee INT REFERENCES tournee(id_tournee)
);

CREATE TABLE compte(
    id_compte SERIAL PRIMARY KEY,
    numero_compte VARCHAR(20) UNIQUE NOT NULL,
    intitule VARCHAR(100) NOT NULL
);

CREATE TABLE journal(
    id_journal SERIAL PRIMARY KEY,
    code_journal VARCHAR(10) UNIQUE NOT NULL,
    libelle VARCHAR(50) NOT NULL
);

CREATE TABLE periode(
    id_periode SERIAL PRIMARY KEY,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    cloture BOOLEAN DEFAULT FALSE
);

CREATE TABLE immobilisation(
    id_immo SERIAL PRIMARY KEY,
    valeur_origine DECIMAL(12,2) NOT NULL,
    duree_amortissement INT NOT NULL
);

CREATE TABLE ecriture(
    id_ecriture SERIAL PRIMARY KEY,
    numero_piece VARCHAR(50),
    date_ecriture DATE NOT NULL,
    id_journal INT REFERENCES journal(id_journal),
    id_periode INT REFERENCES periode(id_periode)
);

CREATE TABLE ligne_ecriture(
    id_ligne_ecriture SERIAL PRIMARY KEY,
    debit DECIMAL(12,2) DEFAULT 0.00,
    credit DECIMAL(12,2) DEFAULT 0.00,
    id_ecriture INT REFERENCES ecriture(id_ecriture),
    id_compte INT REFERENCES compte(id_compte)
);

CREATE TABLE profil(
    id_profil SERIAL PRIMARY KEY,
    nom_profil VARCHAR(50) NOT NULL
);

CREATE TABLE droit(
    id_droit SERIAL PRIMARY KEY,
    libelle_droit VARCHAR(100) NOT NULL
);

CREATE TABLE utilisateur(
    id_utilisateur SERIAL PRIMARY KEY,
    login VARCHAR(50) UNIQUE NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    id_profil INT REFERENCES profil(id_profil)
);

CREATE TABLE rattachement_responsable_produit(
    id_utilisateur INT REFERENCES utilisateur(id_utilisateur),
    id_produit INT REFERENCES produit(id_produit),
    PRIMARY KEY (id_utilisateur, id_produit)
);

CREATE TABLE demande_double_validation(
    id_demande SERIAL PRIMARY KEY,
    statut VARCHAR(20) DEFAULT 'EN_ATTENTE',
    date_demande TIMESTAMP NOT NULL,
    id_utilisateur INT REFERENCES utilisateur(id_utilisateur)
);

CREATE TABLE journal_audit(
    id_audit SERIAL PRIMARY KEY,
    action_effectue VARCHAR(255) NOT NULL,
    date_action TIMESTAMP NOT NULL,
    id_utilisateur INT REFERENCES utilisateur(id_utilisateur)
);

