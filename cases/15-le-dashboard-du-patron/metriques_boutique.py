#!/usr/bin/env python3
"""Case 15 : transforme la base de la boutique en métriques Prometheus.

Le script lit la base SQLite en lecture seule et écrit un fichier .prom
dans le dossier du textfile collector de node_exporter.
Il ne touche jamais à la base.

Variables :
  QUICHE_DB         chemin de la base (défaut /var/lib/quiche/quiche.db)
  TEXTFILE_DIR      dossier lu par node_exporter (défaut /var/lib/node_exporter/textfile)
  QUICHE_FUSEAU     fuseau horaire de la boutique (défaut Europe/Paris)

Usage : python3 metriques_boutique.py          écrit le fichier
        python3 metriques_boutique.py --stdout affiche sans rien écrire
"""

import os
import sqlite3
import sys
import tempfile
import time
from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo

DB = os.environ.get("QUICHE_DB", "/var/lib/quiche/quiche.db")
DOSSIER = os.environ.get("TEXTFILE_DIR", "/var/lib/node_exporter/textfile")
FUSEAU = ZoneInfo(os.environ.get("QUICHE_FUSEAU", "Europe/Paris"))
FICHIER = "quiche.prom"


def utc_sqlite(dt):
    """Format des dates de la base : 'AAAA-MM-JJ HH:MM:SS' en UTC (datetime('now') de SQLite)."""
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%d %H:%M:%S")


def echapper(valeur):
    """Échappe une valeur de label Prometheus."""
    return valeur.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def collecter(conn):
    maintenant = datetime.now(FUSEAU)
    minuit = maintenant.replace(hour=0, minute=0, second=0, microsecond=0)
    semaine_derniere_debut = minuit - timedelta(days=7)
    semaine_derniere_meme_heure = maintenant - timedelta(days=7)

    lignes = []

    def metrique(nom, type_, aide, valeurs):
        lignes.append(f"# HELP {nom} {aide}")
        lignes.append(f"# TYPE {nom} {type_}")
        for labels, valeur in valeurs:
            lignes.append(f"{nom}{labels} {valeur}")

    # Commandes du jour, par produit. Les produits sans commande sont à 0 :
    # une courbe qui disparaît, c'est plus difficile à lire qu'une courbe à zéro.
    par_produit = conn.execute(
        """
        SELECT p.nom, COALESCE(SUM(c.quantite), 0)
        FROM produits p
        LEFT JOIN commandes c ON c.produit_id = p.id AND c.cree_le >= ?
        GROUP BY p.id, p.nom
        ORDER BY p.id
        """,
        (utc_sqlite(minuit),),
    ).fetchall()
    metrique(
        "quiche_commandes_aujourdhui",
        "gauge",
        "Quiches commandées depuis minuit (heure de la boutique), par produit.",
        [(f'{{produit="{echapper(nom)}"}}', qte) for nom, qte in par_produit],
    )

    ca_cents = conn.execute(
        """
        SELECT COALESCE(SUM(c.quantite * p.prix_cents), 0)
        FROM commandes c JOIN produits p ON p.id = c.produit_id
        WHERE c.cree_le >= ?
        """,
        (utc_sqlite(minuit),),
    ).fetchone()[0]
    metrique(
        "quiche_chiffre_affaires_aujourdhui_euros",
        "gauge",
        "Chiffre d'affaires TTC depuis minuit, en euros.",
        [("", f"{ca_cents / 100:.2f}")],
    )

    semaine_derniere = conn.execute(
        "SELECT COALESCE(SUM(quantite), 0) FROM commandes WHERE cree_le >= ? AND cree_le < ?",
        (utc_sqlite(semaine_derniere_debut), utc_sqlite(semaine_derniere_meme_heure)),
    ).fetchone()[0]
    metrique(
        "quiche_commandes_meme_heure_semaine_derniere",
        "gauge",
        "Quiches commandées il y a 7 jours, de minuit jusqu'à la même heure.",
        [("", semaine_derniere)],
    )

    total = conn.execute("SELECT COUNT(*) FROM commandes").fetchone()[0]
    metrique(
        "quiche_commandes_total",
        "counter",
        "Nombre total de commandes depuis l'ouverture de la boutique.",
        [("", total)],
    )

    derniere = conn.execute("SELECT MAX(cree_le) FROM commandes").fetchone()[0]
    if derniere:
        ts = datetime.strptime(derniere, "%Y-%m-%d %H:%M:%S").replace(tzinfo=timezone.utc).timestamp()
        metrique(
            "quiche_derniere_commande_timestamp_seconds",
            "gauge",
            "Horodatage Unix de la dernière commande.",
            [("", int(ts))],
        )

    # Permet de savoir si le script lui-même s'est arrêté.
    metrique(
        "quiche_metriques_generees_timestamp_seconds",
        "gauge",
        "Horodatage Unix de la dernière exécution réussie de ce script.",
        [("", int(time.time()))],
    )

    return "\n".join(lignes) + "\n"


def main():
    # mode=ro : le script ne peut pas modifier la base, même par erreur.
    conn = sqlite3.connect(f"file:{DB}?mode=ro", uri=True, timeout=5)
    try:
        contenu = collecter(conn)
    finally:
        conn.close()

    if "--stdout" in sys.argv:
        sys.stdout.write(contenu)
        return

    # Écriture atomique : on écrit un fichier temporaire dans le même dossier, puis on le renomme.
    # node_exporter ne lit jamais un fichier à moitié écrit.
    fd, tmp = tempfile.mkstemp(dir=DOSSIER, prefix=".quiche.", suffix=".tmp")
    try:
        with os.fdopen(fd, "w") as f:
            f.write(contenu)
        os.chmod(tmp, 0o644)
        os.replace(tmp, os.path.join(DOSSIER, FICHIER))
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise


if __name__ == "__main__":
    main()
