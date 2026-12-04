// Verificateur de la serie d'exercices Authentification (10 octobre 2026)
// Usage :  node verifier.js ouverte   (apres la Partie 2, inscription ouverte)
//          node verifier.js fermee    (apres la Partie 3, inscription reservee a l'administrateur)
// Option : URL du serveur en 2e argument (defaut http://localhost:3000)
const phase = process.argv[2];
const BASE = process.argv[3] || "http://localhost:3000";
if (!["ouverte", "fermee"].includes(phase)) { console.log("Usage : node verifier.js ouverte|fermee [url]"); process.exit(1); }

const suffixe = Date.now().toString(36);
let ok = 0, ko = 0;
const verifier = (nom, condition, detail) => {
  if (condition) { ok++; console.log("  OK  " + nom); }
  else { ko++; console.log("  KO  " + nom + (detail ? "   -> " + detail : "")); }
};
async function appel(methode, chemin, corps, jeton) {
  const h = { "Content-Type": "application/json" };
  if (jeton) h.Authorization = "Bearer " + jeton;
  try {
    const r = await fetch(BASE + chemin, { method: methode, headers: h, body: corps ? JSON.stringify(corps) : undefined });
    let json = null; try { json = await r.json(); } catch (e) {}
    return { s: r.status, j: json };
  } catch (e) { console.log("Serveur injoignable sur " + BASE + " : demarrez-le (node index.js) puis relancez."); process.exit(1); }
}
const MDP = "motdepasse-test-1";
const u = (nom, role) => ({ email: nom + "." + suffixe + "@valeau.ht", nom, role, motDePasse: MDP });

(async () => {
  const caissier = u("caissier", "caissier");
  const admin1 = { email: "admin1@valeau.ht", nom: "Admin Un", role: "administrateur", motDePasse: MDP };

  if (phase === "ouverte") {
    console.log("\n[Exercice 2.1 - inscription]");
    let r = await appel("POST", "/inscription", caissier);
    verifier("inscription valide -> 201", r.s === 201, "statut recu " + r.s);
    verifier("la reponse ne contient NI mot de passe NI hash", r.j && !JSON.stringify(r.j).toLowerCase().match(/hach|hash|motdepasse|mot_de_passe|\$2[aby]\$/), JSON.stringify(r.j));
    r = await appel("POST", "/inscription", caissier);
    verifier("meme email deux fois -> 409", r.s === 409, "statut recu " + r.s);
    r = await appel("POST", "/inscription", { email: "x." + suffixe + "@valeau.ht", nom: "X" });
    verifier("champs manquants -> 400", r.s === 400, "statut recu " + r.s);
    r = await appel("POST", "/inscription", { ...u("court", "caissier"), motDePasse: "abc" });
    verifier("mot de passe trop court -> 400", r.s === 400, "statut recu " + r.s);
    r = await appel("POST", "/inscription", u("inconnu", "super-patron"));
    verifier("role inexistant -> 400", r.s === 400, "statut recu " + r.s);
    r = await appel("POST", "/inscription", admin1);
    verifier("compte admin1 cree (ou deja present) -> 201 ou 409", r.s === 201 || r.s === 409, "statut recu " + r.s);

    console.log("\n[Exercice 2.2 - connexion]");
    r = await appel("POST", "/connexion", { email: caissier.email, motDePasse: MDP });
    verifier("bons identifiants -> 200 avec un champ token", r.s === 200 && r.j && typeof r.j.token === "string", "statut " + r.s + " " + JSON.stringify(r.j));
    const tokC = r.j && r.j.token;
    if (tokC) {
      const charge = JSON.parse(Buffer.from(tokC.split(".")[1], "base64url").toString());
      verifier("le jeton contient id, nom, role et une expiration (exp)", charge.id && charge.nom && charge.role === "caissier" && charge.exp, JSON.stringify(charge));
      verifier("le jeton ne contient AUCUN mot de passe / hash", !JSON.stringify(charge).toLowerCase().match(/hach|hash|motdepasse|mot_de_passe|\$2[aby]\$/));
    }
    const mauvais = await appel("POST", "/connexion", { email: caissier.email, motDePasse: "faux-faux-faux" });
    const inconnu = await appel("POST", "/connexion", { email: "nobody." + suffixe + "@valeau.ht", motDePasse: MDP });
    verifier("mauvais mot de passe -> 401", mauvais.s === 401, "statut recu " + mauvais.s);
    verifier("email inconnu -> 401 (pas 404)", inconnu.s === 401, "statut recu " + inconnu.s);
    verifier("meme message d'erreur dans les deux cas", mauvais.j && inconnu.j && JSON.stringify(mauvais.j) === JSON.stringify(inconnu.j), JSON.stringify(mauvais.j) + " / " + JSON.stringify(inconnu.j));
    r = await appel("POST", "/connexion", { email: caissier.email });
    verifier("corps incomplet -> 400", r.s === 400, "statut recu " + r.s);

    console.log("\n[Exercice 2.2 bis - verrouillage apres 5 echecs]");
    const victime = u("victime", "caissier");
    await appel("POST", "/inscription", victime);
    const statuts = [];
    for (let i = 0; i < 5; i++) statuts.push((await appel("POST", "/connexion", { email: victime.email, motDePasse: "faux-" + i })).s);
    verifier("les 5 premiers echecs -> 401", statuts.every(s => s === 401), statuts.join(","));
    r = await appel("POST", "/connexion", { email: victime.email, motDePasse: MDP });
    verifier("6e tentative avec le BON mot de passe -> 423 (compte verrouille)", r.s === 423, "statut recu " + r.s);

    console.log("\n[Exercices 2.3 et 2.4 - jeton et roles]");
    r = await appel("GET", "/rapports/ventes");
    verifier("sans jeton -> 401", r.s === 401, "statut recu " + r.s);
    r = await appel("GET", "/rapports/ventes", null, "pas.un.vrai.jeton");
    verifier("jeton invalide -> 401", r.s === 401, "statut recu " + r.s);
    r = await appel("GET", "/rapports/ventes", null, tokC);
    verifier("caissier (role non autorise) -> 403", r.s === 403, "statut recu " + r.s);
    const ra = await appel("POST", "/connexion", { email: admin1.email, motDePasse: MDP });
    r = await appel("GET", "/rapports/ventes", null, ra.j && ra.j.token);
    verifier("administrateur -> 200", r.s === 200, "statut recu " + r.s + " (admin1 a-t-il ete cree avec le mot de passe " + MDP + " ?)");
  } else {
    console.log("\n[Partie 3 - inscription reservee a l'administrateur]");
    let r = await appel("POST", "/inscription", u("pirate", "administrateur"));
    verifier("inscription SANS jeton -> 401", r.s === 401, "statut recu " + r.s + (r.s === 201 ? "  (la faille est toujours ouverte !)" : ""));
    const rc = await appel("POST", "/inscription", u("faux", "caissier"));
    verifier("inscription sans jeton, role caissier -> 401 aussi", rc.s === 401, "statut recu " + rc.s);
    const ra = await appel("POST", "/connexion", { email: admin1.email, motDePasse: MDP });
    verifier("admin1 peut toujours se connecter", ra.s === 200 && ra.j && ra.j.token, "statut " + ra.s);
    const tokA = ra.j && ra.j.token;
    const rn = await appel("POST", "/inscription", u("employe", "caissier"));
    r = await appel("POST", "/inscription", u("employe2", "caissier"), tokA);
    verifier("inscription AVEC jeton administrateur -> 201", r.s === 201, "statut recu " + r.s);
    await appel("POST", "/inscription", u("simple", "caissier"), tokA);
    const rl = await appel("POST", "/connexion", { email: "simple." + suffixe + "@valeau.ht", motDePasse: MDP });
    r = await appel("POST", "/inscription", u("autre", "caissier"), rl.j && rl.j.token);
    verifier("inscription avec jeton d'un NON-administrateur -> 403", r.s === 403, "statut recu " + r.s);
  }
  console.log("\nResultat : " + ok + " reussi(s), " + ko + " echec(s)");
  process.exit(ko ? 2 : 0);
})();
