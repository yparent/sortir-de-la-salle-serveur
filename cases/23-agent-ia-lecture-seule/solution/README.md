# Solution de la case 23

## Fichiers

- `../creer-compte-diag.sh` : crée `diag-ia`, le met seulement dans `systemd-journal`, vérifie qu'il n'a ni `sudo` ni `docker`, installe `collecte-diag` ;
- `../collecte-diag.sh` : rassemble l'état du serveur en lecture seule et masque les données sensibles ;
- `../PROMPT-DIAGNOSTIC.md` : la consigne donnée à l'agent.

## Ce que Nico a vérifié

Avec le compte `diag-ia` :

| Commande | Résultat |
| --- | --- |
| `touch /etc/test` | refusé |
| `journalctl --vacuum-time=1s` | refusé |
| `collecte-diag 30` | fonctionne, sans aucun droit root |

Et sur le masquage, avec un échantillon de lignes :

| Avant | Après |
| --- | --- |
| `203.0.113.42 "GET /api/produits"` | `[IP masquée] "GET /api/produits"` |
| `127.0.0.1`, `192.168.1.50`, `10.0.0.3` | conservées (adresses locales et privées) |
| `josiane.martin@quiche-et-clic.fr` | `[e-mail masqué]` |
| `QUICHE_PAIEMENT_CLE_API=sk_live_...` | `QUICHE_PAIEMENT_CLE_API=[masqué]` |
| `Authorization: Bearer eyJ...` | `Authorization: Bearer [masqué]` |
| `?token=abc123` | `?token=[masqué]` |

La première version du masquage laissait passer le jeton après `Bearer`. L'échantillon de test l'a montré, d'où la règle : on teste le masquage avec de fausses données sensibles avant de lui confier les vraies.

## La réponse de Nico à Kévin

> L'IA aura les yeux, pas les mains. Elle lit tout, elle propose des pistes, et le prestataire décide. Si elle se trompe, au pire, il perd cinq minutes à vérifier une fausse piste. Avec le root, au pire, on perd la boutique.

## Les pièges

- **La lecture seule dans le prompt.** « Tu ne dois rien modifier » ne protège de rien. Un log peut contenir du texte qui donne d'autres consignes à l'agent (une injection de prompt). Seuls les droits du compte protègent.
- **Le groupe docker.** Il permet de lancer un conteneur qui monte tout le disque en écriture. Un compte « en lecture seule » dans le groupe docker est root.
- **Les sudoers « juste pour journalctl ».** `journalctl` en sudo avec des arguments libres permet `--vacuum`, donc d'effacer des logs. Et un pager comme `less` lancé en root permet d'ouvrir un shell. Le groupe `systemd-journal` évite tout ça.
- **Faire confiance au masquage.** Il rate toujours quelque chose : un nom de client dans une URL, un format de jeton inconnu. Relis avant d'envoyer.
- **L'agent qui « répare juste ce petit truc ».** Même une bonne idée passe par Git (case 22). L'agent propose, un humain fusionne.
- **Sur une machine de test sans systemd**, `journalctl` peut refuser l'accès au compte `diag-ia` si le dossier du journal n'appartient pas au groupe `systemd-journal`. Sur une Debian ou une Ubuntu normale, c'est le cas par défaut.
