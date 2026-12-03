#!/usr/bin/env python3
"""Quiche & Clic, la boutique fictive du calendrier #SortirDeLaSalleServeur.

Uniquement la bibliothèque standard de Python (3.9 ou plus). Aucune dépendance à installer.

Usage :
  python3 app.py init-db        crée les tables si elles n'existent pas
  python3 app.py seed           insère le catalogue (attention : à chaque appel)
  python3 app.py count          affiche le nombre de produits
  python3 app.py serve          lance la boutique

Configuration par variables d'environnement :
  QUICHE_DB        chemin de la base SQLite   (défaut : ./quiche.db)
  QUICHE_BIND      adresse d'écoute           (défaut : 127.0.0.1)
  QUICHE_PORT      port d'écoute              (défaut : 8000)
  QUICHE_BANNIERE  message affiché en haut de la boutique
"""

import html
import json
import os
import sqlite3
import sys
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ICI = Path(__file__).resolve().parent
DB = os.environ.get("QUICHE_DB", str(ICI / "quiche.db"))
BIND = os.environ.get("QUICHE_BIND", "127.0.0.1")
PORT = int(os.environ.get("QUICHE_PORT", "8000"))
BANNIERE = os.environ.get("QUICHE_BANNIERE", "Livraison en 24h partout en Lorraine")


def connexion():
    conn = sqlite3.connect(DB, timeout=5)
    conn.row_factory = sqlite3.Row
    return conn


def init_db():
    with connexion() as conn:
        conn.executescript((ICI / "schema.sql").read_text(encoding="utf-8"))
    print(f"Base prête : {DB}")


def seed():
    with connexion() as conn:
        conn.executescript((ICI / "seed.sql").read_text(encoding="utf-8"))
    print("Catalogue inséré.")


def count():
    with connexion() as conn:
        n = conn.execute("SELECT COUNT(*) FROM produits").fetchone()[0]
    print(n)


def produits():
    with connexion() as conn:
        rows = conn.execute("SELECT id, nom, prix_cents FROM produits ORDER BY id").fetchall()
    return [dict(r) for r in rows]


def page_accueil():
    lignes = "\n".join(
        f"<li>{html.escape(p['nom'])} <strong>{p['prix_cents'] / 100:.2f} €</strong></li>"
        for p in produits()
    )
    return f"""<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><title>Quiche &amp; Clic</title>
<style>body{{font-family:sans-serif;max-width:40rem;margin:2rem auto;padding:0 1rem}}
.banniere{{background:#1d2b4f;color:#f5c542;padding:.6rem 1rem;border-radius:6px}}
li{{padding:.3rem 0}}</style></head>
<body><p class="banniere">{html.escape(BANNIERE)}</p>
<h1>Quiche &amp; Clic</h1><p>La quiche lorraine livrée chez vous, depuis Nancy.</p>
<ul>
{lignes}
</ul>
<p><small>Boutique fictive du calendrier #SortirDeLaSalleServeur.</small></p>
</body></html>"""


class Boutique(BaseHTTPRequestHandler):
    server_version = "QuicheEtClic/1.0"

    def _envoyer(self, code, corps, type_contenu="application/json; charset=utf-8"):
        donnees = corps.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", type_contenu)
        self.send_header("Content-Length", str(len(donnees)))
        self.end_headers()
        self.wfile.write(donnees)

    def _json(self, code, objet):
        self._envoyer(code, json.dumps(objet, ensure_ascii=False))

    def do_GET(self):
        if self.path == "/":
            self._envoyer(200, page_accueil(), "text/html; charset=utf-8")
        elif self.path == "/health":
            try:
                with connexion() as conn:
                    conn.execute("SELECT 1 FROM produits LIMIT 1")
                self._json(200, {"status": "ok"})
            except sqlite3.Error as err:
                self._json(503, {"status": "ko", "erreur": str(err)})
        elif self.path == "/api/produits":
            self._json(200, produits())
        elif self.path == "/api/stats":
            with connexion() as conn:
                derniere_heure = conn.execute(
                    "SELECT COUNT(*) FROM commandes WHERE cree_le >= datetime('now', '-1 hour')"
                ).fetchone()[0]
            self._json(200, {"commandes_derniere_heure": derniere_heure})
        else:
            self._json(404, {"erreur": "introuvable"})

    def do_POST(self):
        if self.path != "/api/commandes":
            self._json(404, {"erreur": "introuvable"})
            return
        try:
            taille = int(self.headers.get("Content-Length", "0"))
            donnees = json.loads(self.rfile.read(taille) or b"{}")
            produit_id = int(donnees["produit_id"])
            quantite = int(donnees.get("quantite", 1))
            if quantite < 1:
                raise ValueError("quantite doit être positive")
        except (ValueError, KeyError, json.JSONDecodeError) as err:
            self._json(400, {"erreur": f"commande invalide : {err}"})
            return
        with connexion() as conn:
            existe = conn.execute("SELECT 1 FROM produits WHERE id = ?", (produit_id,)).fetchone()
            if not existe:
                self._json(404, {"erreur": "produit inconnu"})
                return
            cur = conn.execute(
                "INSERT INTO commandes (produit_id, quantite) VALUES (?, ?)",
                (produit_id, quantite),
            )
        self._json(201, {"commande_id": cur.lastrowid, "statut": "enregistrée"})

    def log_message(self, fmt, *args):
        horodatage = datetime.now(timezone.utc).isoformat(timespec="seconds")
        sys.stderr.write(f"{horodatage} {self.address_string()} {fmt % args}\n")


def serve():
    serveur = ThreadingHTTPServer((BIND, PORT), Boutique)
    print(f"Quiche & Clic écoute sur http://{BIND}:{PORT} (base : {DB})", flush=True)
    try:
        serveur.serve_forever()
    except KeyboardInterrupt:
        pass


COMMANDES = {"init-db": init_db, "seed": seed, "count": count, "serve": serve}

if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in COMMANDES:
        print(__doc__)
        sys.exit(1)
    COMMANDES[sys.argv[1]]()
