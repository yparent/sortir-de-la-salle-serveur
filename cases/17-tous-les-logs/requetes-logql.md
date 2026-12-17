# Six requêtes LogQL pour commencer

À coller dans Grafana, menu Explore, source de données Loki.
Une requête LogQL commence toujours par choisir des flux avec des labels `{...}`, puis filtre ou découpe les lignes.

## 1. Tout le journal de la boutique

```logql
{unit="quiche-app.service"}
```

## 2. Seulement les erreurs

```logql
{unit="quiche-app.service"} |~ `" 5\d\d |Traceback|Error`
```

`|=` cherche un texte exact, `|~` une expression régulière, `!=` exclut.

## 3. Qui appelle la boutique, classé (la requête du jour de Nico)

```logql
topk(10,
  sum by (ip) (
    count_over_time(
      {unit="quiche-app.service"}
        | regexp `^\S+ (?P<ip>\S+) "(?P<methode>\S+) (?P<chemin>\S+) [^"]*" (?P<statut>\d{3})`
        | ip != ""
      [1h]
    )
  )
)
```

Le `regexp` découpe chaque ligne en champs au moment de la requête. Rien n'est indexé : c'est pour ça que Loki coûte si peu de disque.

## 4. Les codes HTTP, minute par minute

```logql
sum by (statut) (
  count_over_time(
    {unit="quiche-app.service"}
      | regexp `"(?P<methode>\S+) (?P<chemin>\S+) [^"]*" (?P<statut>\d{3})`
      | statut != ""
    [1m]
  )
)
```

## 5. Les tentatives de connexion SSH refusées

```logql
{unit=~"ssh.service|sshd.service"} |~ `Failed|Invalid user`
```

Le nom du service est `ssh.service` sur Debian et Ubuntu, `sshd.service` ailleurs.

## 6. Qui a utilisé sudo, et pour faire quoi

```logql
{job="journal"} |= "sudo" |= "COMMAND="
```
