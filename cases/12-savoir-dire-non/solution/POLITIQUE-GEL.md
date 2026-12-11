# Politique de gel : Quiche & Clic, fin d'année 2026

## 1. Quand ?

- Début : vendredi 18 décembre 2026, 18h
- Fin : dimanche 3 janvier 2027, 23h59
- Pourquoi : c'est la période des commandes de Noël et du Nouvel An. Une heure de boutique en panne le 23 décembre coûte plus qu'une journée en février.

## 2. Qu'est-ce qui est gelé ?

Rien ne part en prod pendant cette période, notamment :

- le code de quiche-app (nouvelles pages, panier, paiement) ;
- QUICHE-PROD-01 : pas de mise à jour système non urgente, pas de redémarrage planifié ;
- le schéma de la base SQLite ;
- les fichiers OpenTofu et le playbook Ansible.

## 3. Qu'est-ce qui reste autorisé ?

- Un correctif de sécurité critique (faille exploitée ou annoncée comme telle).
- La réparation d'un incident en cours.
- Les changements préparés, testés et déployés avant le 18 décembre, qui s'activent par un réglage (exemple : la bannière QUICHE_BANNIERE) et se désactivent en une ligne.

## 4. Comment on demande une exception ?

- Qui demande : n'importe qui, par écrit, dans le canal #boutique.
- Qui décide : Hubert ET Nico. Les deux, sinon c'est non.
- Avant d'accepter :
  - le retour arrière est écrit dans la demande ;
  - la dernière restauration testée (case 05) date de moins de 7 jours ;
  - Nico est disponible les 2 heures qui suivent.
- L'exception est notée dans la variable EXCEPTION_GEL du pipeline, avec sa référence. On la vide juste après.

## 5. Qui est là ?

| Dates | Qui | Joignable comment |
|---|---|---|
| 18 au 24 déc. | Nico | téléphone, réponse sous 30 min de 8h à 22h |
| 24 et 25 déc. | Nico, pour les incidents seulement | téléphone, réponse sous 1h |
| 26 déc. au 3 janv. | Nico, pour les incidents seulement | téléphone, réponse sous 1h |
| Si Nico ne répond pas | Josiane suit le runbook de la case 06 | |

## 6. Comment on sort du gel ?

- Première mise en prod : mardi 5 janvier 2027 à 10h. Pas le lundi matin, on garde la journée pour regarder les chiffres.
- En attente, par ordre de priorité :
  1. la modif du panier pour les commandes groupées ;
  2. la mise à jour système de QUICHE-PROD-01 ;
  3. la nouvelle page « Nos producteurs ».

---

Validé par : Hubert (gérant) et Nico (technique), le 14 décembre 2026.
