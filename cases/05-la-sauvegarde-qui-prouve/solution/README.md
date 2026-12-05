# Solution · Ce que Nico a découvert

## Premier test, juste après la mise en place

```
$ sudo bash restauration-test.sh
Restauration de la dernière sauvegarde dans /tmp/restauration-test.RVCQpF
  Intégrité de la base restaurée : ok
  Produits : 5 restaurés, 5 en prod  [OK]
  Dernier témoin restauré : 2026-12-05 06:33:04 UTC
  RPO réel si la prod mourait maintenant : 0 minute(s) de données perdues
  Durée de la restauration : 1 s

RESTAURATION VALIDÉE
```

Facile : il venait de sauvegarder.

## Le test du lundi matin suivant

```
  Intégrité de la base restaurée : ok
  Produits : 5 restaurés, 5 en prod  [OK]
  Dernier témoin restauré : 2026-12-04 04:33:14 UTC
  RPO réel si la prod mourait maintenant : 1560 minute(s) de données perdues
```

1 560 minutes. 26 heures. Le contrat avec les clients B2B de Quiche & Clic promet 24 heures maximum.

La sauvegarde de la nuit avait échoué : le dépôt SFTP était plein. Le script avait bien écrit l'erreur dans son log. Personne ne lit ce log.

Sans le témoin, Nico aurait cru être à 24 heures. Avec le témoin, il a vu l'écart avant qu'un vrai incident le lui montre.

Ce qu'il a changé :
- une alerte quand `sauvegarde.sh` sort en erreur (case 16) ;
- un `restic forget --prune` qui tourne vraiment, pour que le dépôt ne se remplisse plus ;
- le test de restauration toutes les nuits, plus seulement le lundi.

## Et si le témoin manque

```
  Témoin : aucune ligne. Lance temoin.sh avant de sauvegarder.

RESTAURATION EN ÉCHEC (1 problème(s))
```

Le script refuse de valider une restauration qu'il ne peut pas dater. C'est voulu.

## Ce que le script ne vérifie pas

Il compte les produits et contrôle l'intégrité technique. Il ne sait pas si le chiffre d'affaires de la veille est juste. Ça, c'est la case 13, avec le métier.
