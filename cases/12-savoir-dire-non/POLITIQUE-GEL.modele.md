# Politique de gel : [nom de ta boîte], [période]

Une page. Si ça déborde, c'est trop long pour être lu.

## 1. Quand ?

- Début : [date et heure]
- Fin : [date et heure]
- Pourquoi ces dates : [la semaine où une panne coûte le plus cher, et combien à peu près si tu le sais]

## 2. Qu'est-ce qui est gelé ?

Rien ne part en prod pendant cette période, notamment :

- [nouvelles fonctionnalités]
- [changements d'infra : serveurs, réseau, DNS]
- [changements de schéma de base de données]
- [mises à jour non urgentes]

## 3. Qu'est-ce qui reste autorisé ?

- [correctifs de sécurité critiques]
- [réparation d'un incident en cours]
- [changements préparés et testés AVANT le gel, activables par un réglage, avec un retour arrière d'une ligne]

## 4. Comment on demande une exception ?

- Qui demande : [n'importe qui, par écrit, où ?]
- Qui décide : [une personne métier ET une personne technique]
- Ce qu'il faut avant d'accepter :
  - [le plan de retour arrière, écrit]
  - [une sauvegarde restaurée récemment]
  - [quelqu'un de disponible 2 heures après]

## 5. Qui est là ?

| Dates | Qui | Joignable comment |
|---|---|---|
| [ ] | [ ] | [ ] |

## 6. Comment on sort du gel ?

- [date de la première mise en prod après le gel]
- [ce qui a été mis en attente, par ordre de priorité]

---

Validé par : [nom métier] et [nom technique], le [date].
