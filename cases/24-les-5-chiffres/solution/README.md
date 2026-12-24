# Solution de la case 24

## Le résultat sur l'historique de démonstration

Voir [`resultat-decembre.txt`](resultat-decembre.txt). Sur l'historique fictif de Quiche & Clic (1er au 23 décembre 2026) :

- 17 déploiements, soit 5,3 par semaine ;
- délai de livraison médian : 52 minutes entre l'écriture d'un commit et sa mise en prod ;
- 1 déploiement raté (la Quiche XXL affichée à 2,49 € au lieu de 24,90 €, le 17 décembre) ;
- temps de rétablissement : 38 minutes ;
- taux d'échec et taux de reprise : 6 % chacun.

Ces chiffres sont ceux de l'histoire, fabriqués par `fabrique-historique-demo.sh`. Ils ne valent rien comme référence pour ton équipe.

## Ce que Nico montre à Hubert

| Métrique | Avant décembre | Fin décembre |
|---|---|---|
| Fréquence de déploiement | 1 par mois, un dimanche soir | 5 par semaine |
| Délai de livraison | quelques semaines | moins d'une heure |
| Temps de rétablissement | inconnu (personne ne savait revenir en arrière) | 38 min |
| Taux d'échec | inconnu | 6 % |
| Taux de reprise | inconnu | 6 % |

La ligne la plus parlante, c'est la colonne « Avant » : trois métriques sur cinq étaient inconnues. Avant de s'améliorer, Quiche & Clic a dû commencer à mesurer.

## Les pièges rencontrés

- `git log` sans `--first-parent` compte chaque commit de branche comme un déploiement. Sur la démo, on passe de 17 à 48 déploiements et le délai de livraison s'effondre. Faux dans les deux cas.
- Le gel (case 12) fait chuter la fréquence de déploiement entre le 18 décembre et le 3 janvier. C'est voulu. Compare des mois comparables, ou note le gel dans le tableau.
- Sans convention `fix(prod)` / `hotfix` / `revert`, le taux de reprise vaut 0 % et tout le monde est content. C'est le chiffre le plus facile à rendre faux sans le vouloir.
