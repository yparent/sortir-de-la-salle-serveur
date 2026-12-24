#!/usr/bin/env python3
"""Case 24 : les 5 métriques DORA, calculées depuis l'historique Git.

Hypothèses (celles de Quiche & Clic, adapte-les) :
- un commit sur la branche principale (en suivant le premier parent) = un déploiement,
  puisque le serveur applique main toutes les 15 minutes (case 22) ;
- un déploiement « de réparation » (non planifié) a un message qui commence par
  revert, hotfix ou fix(prod) ;
- un déploiement « en échec » est le dernier déploiement planifié avant une réparation,
  si la réparation arrive dans les 24 heures.

Usage : python3 metriques_dora.py [--repo .] [--branche main] [--depuis 2026-12-01] [--jusqu-a 2026-12-31]
"""

import argparse
import re
import statistics
import subprocess
from datetime import datetime, timedelta, timezone

REPARATION = re.compile(r"^(revert|hotfix|fix\(prod\))", re.IGNORECASE)
FENETRE_ECHEC = timedelta(hours=24)


def git(repo, *args):
    r = subprocess.run(["git", "-C", repo, *args], capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit(f"git {' '.join(args[:2])} a échoué : {r.stderr.strip()}")
    return r.stdout


def deploiements(repo, branche, depuis, jusqua):
    """Commits de la branche principale (premier parent), du plus ancien au plus récent."""
    sortie = git(repo, "log", branche, "--first-parent", "--reverse",
                 f"--since={depuis}", f"--until={jusqua}", "--format=%H%x1f%ct%x1f%P%x1f%s")
    liste = []
    for ligne in sortie.splitlines():
        sha, ct, parents, sujet = ligne.split("\x1f")
        liste.append({
            "sha": sha,
            "quand": datetime.fromtimestamp(int(ct), tz=timezone.utc),
            "parents": parents.split(),
            "sujet": sujet,
            "reparation": bool(REPARATION.match(sujet)),
        })
    return liste


def delais_de_livraison(repo, d):
    """Temps entre l'écriture de chaque commit apporté par ce déploiement et sa mise en prod."""
    if len(d["parents"]) > 1:
        plage = f"{d['parents'][0]}..{d['sha']}"
        auteurs = git(repo, "log", plage, "--no-merges", "--format=%at").split()
    else:
        auteurs = git(repo, "log", "-1", d["sha"], "--format=%at").split()
    return [(d["quand"] - datetime.fromtimestamp(int(a), tz=timezone.utc)) for a in auteurs]


def duree(td):
    minutes = td.total_seconds() / 60
    if minutes < 90:
        return f"{minutes:.0f} min"
    heures = minutes / 60
    if heures < 48:
        return f"{heures:.1f} h"
    return f"{heures / 24:.1f} jours"


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--repo", default=".")
    p.add_argument("--branche", default="main")
    p.add_argument("--depuis", default="30 days ago")
    p.add_argument("--jusqu-a", dest="jusqua", default="now")
    a = p.parse_args()

    deps = deploiements(a.repo, a.branche, a.depuis, a.jusqua)
    if not deps:
        print("Aucun déploiement sur la période.")
        return

    total = len(deps)
    reparations = [d for d in deps if d["reparation"]]

    # Déploiements en échec, et temps de rétablissement.
    echecs, retablissements = set(), []
    for i, d in enumerate(deps):
        if not d["reparation"]:
            continue
        for precedent in reversed(deps[:i]):
            if not precedent["reparation"]:
                if d["quand"] - precedent["quand"] <= FENETRE_ECHEC and precedent["sha"] not in echecs:
                    echecs.add(precedent["sha"])
                    retablissements.append(d["quand"] - precedent["quand"])
                break

    delais = [x for d in deps for x in delais_de_livraison(a.repo, d)]
    jours = max((deps[-1]["quand"] - deps[0]["quand"]).total_seconds() / 86400, 1)

    print(f"Période : {deps[0]['quand']:%Y-%m-%d} au {deps[-1]['quand']:%Y-%m-%d}, {total} déploiements\n")
    print("Débit")
    print(f"  1. Fréquence de déploiement          {total / jours * 7:.1f} par semaine")
    print(f"  2. Délai de livraison (médiane)      {duree(statistics.median(delais))}"
          f"   (commit écrit -> en prod)")
    if retablissements:
        print(f"  3. Temps de rétablissement (médiane) {duree(statistics.median(retablissements))}"
              f"   (déploiement raté -> réparation en prod)")
    else:
        print("  3. Temps de rétablissement           aucun déploiement raté sur la période")
    print("Stabilité")
    print(f"  4. Taux d'échec des changements      {len(echecs) / total:.0%}"
          f"   ({len(echecs)} déploiement(s) suivi(s) d'une réparation en moins de 24 h)")
    print(f"  5. Taux de reprise                   {len(reparations) / total:.0%}"
          f"   ({len(reparations)} déploiement(s) non planifié(s), pour réparer)")


if __name__ == "__main__":
    main()
