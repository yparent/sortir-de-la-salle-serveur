-- Quiche & Clic : schéma de la base.
-- CREATE TABLE IF NOT EXISTS : on peut le relancer sans risque.
-- Note : produits.nom n'est pas unique. Nico n'y avait pas pensé en 2018.

CREATE TABLE IF NOT EXISTS produits (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    nom         TEXT    NOT NULL,
    prix_cents  INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS commandes (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    produit_id  INTEGER NOT NULL REFERENCES produits(id),
    quantite    INTEGER NOT NULL DEFAULT 1,
    cree_le     TEXT    NOT NULL DEFAULT (datetime('now'))
);

-- Table témoin, utilisée à la case 05 pour mesurer le vrai RPO.
CREATE TABLE IF NOT EXISTS temoin (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    cree_le  TEXT NOT NULL DEFAULT (datetime('now'))
);
