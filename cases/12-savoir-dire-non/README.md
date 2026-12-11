# Case 12 · Savoir dire non

Durée : 20 minutes. Pas de terminal ce soir, sauf pour le bonus.

## L'histoire

Samedi, 22h. SMS d'Hubert :

> On met en ligne la promo Quiche XXL le 20 décembre, ok ?

Le 20 décembre, c'est le dernier dimanche avant Noël. La plus grosse semaine de l'année pour Quiche & Clic. Nico est seul, la boutique tourne sur QUICHE-PROD-01, et la promo demande un nouveau produit, une bannière et une modif du panier.

Nico a deux réponses faciles :

- « ok » (et il passera son dimanche 20 à réparer le panier) ;
- « non » (et Hubert le fera faire par le neveu de Kévin).

Aucune des deux n'est la bonne.

## Le défi

Écrire la politique de gel de fin d'année de ta boutique (ou de ta boîte), puis répondre à Hubert avec un non qui propose autre chose.

Un bon non vient toujours avec une alternative.

## Les étapes

1. **Repère ta semaine critique** (5 min).
   Pour Quiche & Clic, c'est du 18 décembre au 3 janvier. Chez toi, c'est peut-être la clôture comptable, les soldes, la rentrée. Note les dates et pourquoi.

2. **Remplis le modèle** (10 min) : `POLITIQUE-GEL.modele.md`.
   Il y a six questions. Si tu bloques sur une, c'est qu'elle n'a jamais été tranchée chez toi. C'est déjà une info.

3. **Écris ta réponse à Hubert** (5 min).
   Trois morceaux :
   - ce que tu protèges (le chiffre de la semaine, pas ton confort) ;
   - ce que tu proposes à la place, avec une date ;
   - ce qu'il doit décider, lui.

4. **Fais relire par quelqu'un qui n'est pas de l'IT.**
   Si ta politique ne tient pas sur une page lisible par ton Hubert, elle ne sera pas respectée.

## L'IA en renfort

Donne ton brouillon de réponse à une IA avec ce prompt :

```
Voici le message de mon patron et ma réponse.
Joue le patron pressé qui veut sa promo.
Trouve les 3 objections qu'il va me faire et dis-moi
où ma réponse est floue ou sonne comme une excuse.
Ne réécris pas ma réponse.
```

La limite : l'IA ne connaît ni ton patron ni l'historique entre vous. Elle trouvera les objections logiques, pas celle qui va vraiment sortir (« la dernière fois que tu as dit non, on a perdu le client X »). Celle-là, c'est à toi de la préparer.

## Bonus technique (10 min)

Une politique que personne n'applique ne sert à rien. `verif-gel.sh` bloque un déploiement pendant le gel, sauf exception tracée :

```bash
GEL_DEBUT=2026-12-18 GEL_FIN=2027-01-03 bash verif-gel.sh
# pendant le gel : code de sortie 1, le déploiement s'arrête

EXCEPTION_GEL="INC-042 panier bloqué, validé par Hubert" bash verif-gel.sh
# passe, mais l'exception est écrite dans les logs du pipeline
```

Pour le brancher dans le pipeline de la case 10, ajoute ce job avant `build` :

```yaml
  gel:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - name: gel de fin d'année
        env:
          GEL_DEBUT: "2026-12-18"
          GEL_FIN: "2027-01-03"
          EXCEPTION_GEL: ${{ vars.EXCEPTION_GEL }}
        run: bash cases/12-savoir-dire-non/verif-gel.sh
```

Et dans `build`, remplace `needs: [lint, secrets]` par `needs: [lint, secrets, gel]`.

La variable `EXCEPTION_GEL` se règle dans Settings > Secrets and variables > Actions > Variables. On la vide dès que l'exception est passée.

## Pour aller plus loin

- Ce soir, regarde ton propre agenda de fin d'année : qu'est-ce qui est prévu en prod entre le 18 décembre et le 4 janvier ? Qui sera là ?
- Demain, case 13 : quand ça casse quand même, le post-mortem sans coupable.

La solution de Nico est dans `solution/`.
