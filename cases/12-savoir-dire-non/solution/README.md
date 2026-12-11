# Solution de la case 12

## La réponse de Nico à Hubert

Envoyée le dimanche matin. Le samedi à 22h, on ne répond pas à chaud.

> Bonjour Hubert. Le 20, c'est le dernier dimanche avant Noël, notre plus grosse journée. Si la modif du panier casse ce jour-là, on perd des commandes au pire moment et je suis seul pour réparer.
>
> Je te propose ça :
> - la Quiche XXL entre au catalogue jeudi 17, testée la veille, et le texte de la bannière est prêt ;
> - le 20 au matin, j'active la bannière, c'est un réglage, pas du code. Si ça pose problème, je l'enlève en une minute ;
> - la modif du panier (prix dégressif) part le 5 janvier, quand on aura le temps de la surveiller.
>
> En attendant, Kévin peut appliquer la remise à la main sur les grosses commandes.
>
> À toi de choisir : la promo le 20 sans la modif du panier, ou la promo complète le 5 janvier. Les deux me vont.

## Ce qui fait que ce non passe

- **Il parle du chiffre d'Hubert, pas du week-end de Nico.** Le risque est exprimé en commandes perdues.
- **Il donne une date.** « Pas maintenant » sans date, c'est un non. « Le 5 janvier », c'est un planning.
- **Il découpe.** La promo, ce n'est pas un bloc. La bannière et le produit sont sans risque, le panier non. On livre ce qui est sûr, on reporte le reste.
- **Il laisse la décision à Hubert.** Deux options acceptables, c'est lui qui choisit. Il ne se sent pas bloqué, il arbitre.
- **Il propose un contournement métier.** La remise appliquée à la main n'est pas élégante, mais elle fait le travail pendant 15 jours.

## Ce qu'Hubert a répondu

> Ok pour le 20 sans le panier. Mais tu me fais la page de politique de gel, je veux la montrer à Kévin.

D'où `POLITIQUE-GEL.md`.

## Ce que la politique change vraiment

Avant, chaque demande de fin d'année était une négociation, et Nico perdait une fois sur deux. Avec une page signée par Hubert, la question n'est plus « Nico veut-il bien ? » mais « est-ce que ça rentre dans la règle ? ». Ce n'est plus Nico qui dit non, c'est la règle qu'Hubert a validée.

La ligne la plus importante est la 3 : les changements préparés avant et activables par un réglage. C'est elle qui permet de dire oui pendant le gel sans prendre de risque. La bannière de quiche-app est configurable par QUICHE_BANNIERE depuis le début : le travail des cases précédentes sert ici.

## Les pièges

- **Un gel sans fin datée.** Tout s'accumule, et le 4 janvier on déploie quinze changements d'un coup. C'est le pire déploiement de l'année.
- **Un gel décidé par l'IT seule.** Le métier le contourne au premier client qui insiste.
- **Un gel sans exception possible.** Le jour où il faut un correctif de sécurité, on viole la règle et elle perd toute valeur.
- **Le gel comme excuse pour ne rien préparer.** La promo du 20 se prépare le 16, pas le 19.
