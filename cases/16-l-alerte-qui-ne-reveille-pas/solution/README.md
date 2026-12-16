# Solution de la case 16

## Fichiers

- `compose.yaml` : la pile des cases 14-15, plus blackbox_exporter 0.30.0 et Alertmanager 0.35.1 ;
- `blackbox.yml` : deux façons de tester une URL ;
- `prometheus.yml` : les sondes de la boutique et le lien vers Alertmanager ;
- `alertes.yml` : disque (case 14), SLO, métier, veilleur ;
- `alertmanager.yml` : routes, horaires, inhibitions, récepteurs ;
- `tests-alertes.yml` : 5 scénarios testés avec promtool ;
- `secrets/*.example` : les modèles des deux secrets. Les vrais fichiers ne sont jamais commités.

## Ce que Nico reçoit, et quand

| Situation | Message ? | Quand |
| --- | --- | --- |
| La boutique ne répond plus | Oui, un seul | 2 à 3 minutes après, jour et nuit |
| Une sonde ratée de temps en temps | Non | |
| La boutique rate 1 test sur 20 pendant des heures | Oui | En journée seulement |
| Aucune commande depuis 2 h, un mardi à 11h | Oui | Tout de suite |
| Aucune commande depuis 2 h, un dimanche à 3h | Non | |
| Disque à 82 % à 23h | Non | À 8h le lendemain s'il y est toujours |
| Disque plein dans moins de 24 h | Oui | Tout de suite, et le « 80 % » est mis en sourdine |
| Prometheus ou le serveur tombe | Oui, par healthchecks.io | 5 à 10 minutes après |

Lundi, Nico recevait 31 messages par nuit. Avec cette configuration, une nuit normale, il n'en reçoit aucun.

## Le budget d'erreur, en clair

L'objectif est 99,5 % de tests réussis sur 30 jours. 0,5 % de 30 jours, c'est 3 h 36. C'est le budget : la boutique a le droit d'être en panne 3 h 36 par mois sans que l'objectif soit raté.

On n'alerte pas sur « un test a échoué ». On alerte sur la vitesse à laquelle on brûle ce budget :

- **14,4 fois trop vite** (plus de 7,2 % d'échecs sur 1 heure et sur 5 minutes) : tout le budget part en 2 jours. Ça mérite un message, même à 3h du matin.
- **6 fois trop vite** (plus de 3 % d'échecs sur 6 heures et sur 30 minutes) : tout part en 5 jours. Ça peut attendre la journée.

Pourquoi deux fenêtres à chaque fois ? La longue évite de sonner pour un hoquet. La courte fait taire l'alerte quelques minutes après la réparation, au lieu d'attendre une heure.

Les seuils 14,4 et 6 viennent du chapitre « Alerting on SLOs » du Site Reliability Workbook de Google.

## Pourquoi l'alerte « Pas de commande » a ses propres horaires

`PasDeCommandeDepuis2h` porte le label `horaires: ouverture`. Alertmanager l'envoie seulement du lundi au samedi, de 9h à 19h, heure de Paris. Les horaires sont déclarés dans Alertmanager et pas dans la règle Prometheus : la fonction `hour()` de PromQL travaille en UTC, et elle se tromperait d'une heure en hiver et de deux en été.

## Le veilleur

`Watchdog` sonne en permanence. Alertmanager l'envoie toutes les minutes à healthchecks.io, et nulle part ailleurs. Si les pings s'arrêtent, healthchecks.io prévient Nico.

Ça couvre les pannes que la supervision ne peut pas voir elle-même : serveur éteint, Docker arrêté, Prometheus planté, Alertmanager mal configuré.

## Les choix de sécurité

- Le token Telegram et l'URL de ping sont dans des fichiers à part (`bot_token_file`, `url_file`). Alertmanager masque d'ailleurs l'URL dans ses logs.
- `--cluster.listen-address=` désactive le mode haute disponibilité d'Alertmanager. Sans ça, il ouvre le port 9094 sur toutes les interfaces pour parler à d'autres Alertmanager qui n'existent pas.
- Tout le reste écoute sur 127.0.0.1, comme aux cases 14 et 15.

## Les pièges

- **Les routes s'évaluent dans l'ordre, et la première qui correspond gagne.** La route `horaires="ouverture"` est placée avant la route `gravite="critique"`. Inverse-les, et « pas de commande » te réveillera le dimanche à 3h.
- **`$value` dans un `and`.** C'est la valeur de la première expression. Nico avait mis la fenêtre d'1 heure en premier : le message disait « 16 % d'échecs » alors que la boutique était totalement en panne depuis 5 minutes. Les tests promtool l'ont repéré.
- **Envoyer les avertissements sur le même canal la nuit.** C'est exactement ce qui fait couper les notifications. `active_time_intervals` les retient jusqu'au matin.
- **Une sonde qui vérifie ce qui est facile.** `/health` disait « ok » le 12 décembre. Teste ce que fait le client, pas ce qui est simple à coder.
- **Un veilleur qui part sur le même serveur.** S'il est surveillé par une machine qui tombe en même temps, il ne sert à rien. Il doit sortir.
