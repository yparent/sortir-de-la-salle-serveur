# Solution de la case 21

L'ADR complet est dans `ADR-0001-pas-de-kubernetes.md`.

## La réponse de Nico à Kévin et Hubert

> Les Quiches du Coin ont peut-être de bonnes raisons. Nous, on a une appli, un serveur, une personne, et une marge de 150 fois notre plus gros pic. Kubernetes nous apporterait surtout une chose : survivre à la perte d'un serveur sans coupure. Pour ça, il faudrait trois machines, changer de base de données, et une astreinte à deux. J'ai écrit dans quels cas on en reparle. Et je veux bien l'apprendre, sur un cluster de test.

Hubert a signé l'ADR. Kévin a demandé ce qu'était un ADR.

## Pourquoi écrire la décision

- **Elle ne sera pas rediscutée à chaque salon.** Kévin peut lire la page, voir que la question a été posée sérieusement, et voir ce qui la ferait changer.
- **Elle protège la personne qui l'a prise.** Si dans deux ans la boutique doit passer sur Kubernetes, personne ne dira « Nico s'est trompé ». Les conditions de révision étaient écrites, et l'une d'elles s'est réalisée.
- **Elle se relit vite.** Une page, dans le repo, à côté du code qu'elle concerne.

## Les pièges

- **Décider pour son CV.** Kubernetes est une compétence qui compte sur le marché. Ce n'est pas une raison pour l'imposer à une PME qui n'en a pas besoin. Les deux peuvent se faire en parallèle : la formation d'un côté, la prod de l'autre.
- **Décider contre parce qu'on ne connaît pas.** « C'est trop compliqué » sans liste de ce que ça coûterait, ce n'est pas une décision, c'est une peur.
- **Écrire « jamais ».** Les besoins changent. Un ADR sans conditions de révision vieillit mal.
- **Comparer avec un concurrent dont on ne sait rien.** Les Quiches du Coin ont peut-être 15 développeurs et 40 services. Ou un prestataire qui leur facture un cluster. On ne compare pas des architectures, on compare des besoins.
