// Série d'exercices Authentification — squelette de départ (à compléter)
// Lancement :  node index.js
const express = require("express");
const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");

const {Pool} = require("pg");

// Connexion a PostgreSQL - adapter si besoin (base creee le 1er aout : val_eau)
const pool = new Pool({
    host: process.env.PGHOST || "localhost",
    port: process.env.PGPORT || 5432,
    user: process.env.PGUSER || "postgres",
    password: process.env.PGPASSWORD || "$tudent2o26",
    database: process.env.PGDATABASE || "authentification",
});

const SECRET = "cle-de-formation-valeau"; // formation uniquement : en vrai projet, variable d'environnement
const COUT = 12;                          // cahier des charges : bcrypt, coût >= 12
const ROLES = ["administrateur", "direction", "comptable", "caissier",
               "gestionnaire_stock", "responsable_production", "chauffeur"];

const app = express();
app.use(express.json());

// ---- Exercice 2.3 : middleware d'authentification
function exigerAuthentification(req, res, next) {
  // TODO : lire l'en-tête Authorization (Bearer <jeton>), vérifier avec jwt.verify,
  //        placer la charge utile dans req.utilisateur, sinon répondre 401.
  const authHeader = req.headers['authorization'];

  if (!authHeader || !authHeader.startsWith('Bear')) {
    return res.status(401).json({message: 'Jeton manquant ou format invalide'});
  }
  const token = authHeader.split('.')[1];
  try {
    const payload = jwt.verify(token, SECRET);
    req.utilisateur = payload;
    next();
  } catch (error) {
    return res.status(401).json({message: 'jeton invalide'});
  }
}

// ---- Exercice 2.4 : middleware de rôles
function exigerRoles(...rolesAutorises) {
  return (req, res, next) => {
    // TODO : 403 si req.utilisateur.role n'est pas dans rolesAutorises
    if (!req.utilisateur || !rolesAutorises.includes(req.utilisateur.role)) {
      return res.status(403).json({message: 'Acces interdit : role insuffisant'});
    }
    next();
  };
}

app.get("/rapports/ventes", exigerAuthentification, exigerRoles('direction','administrateur', 'comptable', 'responsable_production'), (req, res) =>{
  res.json({
    rapport: "ventes",
    demande_par: req.utilisateur.nom 
  });
});

// ---- Exercice 2.1 : inscription (ouverte à tous pour l'instant)
app.post("/inscription",  async (req, res) => {
  // TODO : valider les champs (400), hacher le mot de passe, INSERT paramétré,
  //        409 si l'email existe (code 23505), 201 sans jamais renvoyer le hash.
  const {email, nom, role, motDePasse} = req.body;
  if(!email || !nom || !role ||!motDePasse) {
    return res.status(400).json({erreur: "champs obligatoires :"+" email, nom, role, motDePasse"});
  }
  if(motDePasse.length < 8) {
    return res.status(400).json({erreur:"Mot de passe : 8 caracteres minimum"});
  }
  if(!ROLES.includes(role)) {
    return res.status(400).json({erreur: "Role inconnu"});
  }

  try {
    const hache = await bcrypt.hash(motDePasse, COUT);
    const r = await pool.query(
      "INSERT INTO utilisateurs (email, nom, role, mot_de_passe_hache) VALUES ($1, $2, $3, $4) RETURNING id, email, nom, role",
      [email, nom,role, hache]

    );
    res.status(201).json(r.rows[0]);
  } catch(e) {
    if(e.code === "23505") return res.status(400).json({erreur: "cet email est deja utiliser"})
      console.error(e);
    res.status(500).json({erreur:"Erreur serveur"});
  }
});

// ---- Exercice 2.2 : connexion
app.post("/connexion", async (req, res) => {
  // TODO : 400 / 401 (même message dans les deux cas) / 423 (compte verrouillé) / 200 { token }
    const {email, motDePasse} = req.body;
    if(!email || !motDePasse){
      return res.status(400).json({erreur: "champs obligatoires: email, motDePasse"});
    }
    try {
      const r = await pool.query(
        "SELECT * "+
        "FROM utilisateurs WHERE email = $1", [email]
      );
      const u = r.rows[0];
      if(!u) {
        return res.status(401).json({erreur: "Email ou mot de passe incorrect"});
      }
      if(u.tentatives_echouees >= 5) {
        return res.status(423).json({erreur: "compte verouille apres 5 tentatives echouees"});
      }

      const valide = await bcrypt.compare(motDePasse, u.mot_de_passe_hache);
      if(!valide) {
        await pool.query(
          "UPDATE utilisateurs SET tentatives_echouees = tentatives_echouees + 1"+
          "WHERE id = $1", [u.id]
        );
        return res.status(401).json({erreur: "Email ou mot de passe incorrect"});
      }
      const token = jwt.sign(
        {id: u.id, nom: u.nom, role: u.role},
        SECRET,
        {expressIn: EXPRESS_IN}
      );
      await pool.query(
        "UPDATE utilisateurs SET tentatives_echouees = 0 "+
        " WHERE id = $1", [u.id]
      );
      res.json({token});
    
  }
  catch(e) {
    console.error(e);
    res.status(500).json({erreur:"Erreur serveur"});
  }
});

// ---- Exercice 2.4 : route protégée
// TODO : GET /rapports/ventes réservé à direction, administrateur, comptable, responsable_production

// ---- Route de test (déjà écrite) : vérifie que le serveur et la base répondent
app.get("/sante", async (req, res) => {
  try {
    await db.query("SELECT 1");
    res.json({ serveur: "ok", base: "ok" });
  } catch (e) {
    console.error(e);
    res.status(500).json({ serveur: "ok", base: "indisponible" });
  }
});

const PORT = 3000;
app.listen(PORT, () => console.log("Serveur démarré sur http://localhost:" + PORT));
