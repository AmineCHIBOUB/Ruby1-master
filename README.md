# Pesée : suivre son poids et ses pas

Application Ruby on Rails. On note une mesure par jour ; l’application trace la moyenne des 7 derniers jours, plus parlante qu’un chiffre isolé.

![Le tableau de bord](docs/carnet.png)

## Voir le site

**[pesee-demo.onrender.com](https://pesee-demo.onrender.com)**

Un clic sur « Ouvrir la démonstration » crée un carnet d’exemple, sans inscription. Après une période sans visite, le premier chargement prend environ une minute.

## Fonctionnalités

- **Tableau de bord** : poids moyen, évolution sur 30 jours, pas de la semaine et régularité
- **Courbe** sur 30 jours, 3 mois, 1 an ou tout l’historique, avec le détail au survol
- **Pas** : objectif personnel, 14 derniers jours et calendrier d’activité de 18 semaines
- **Carnet** : une mesure par jour, avec une note, à modifier ou supprimer
- **Import et export CSV** : un fichier avec une ligne fausse est refusé en entier
- Compte personnel : chacun ne voit que ses mesures, et peut tout effacer
- Thème clair ou sombre, et pages adaptées au téléphone
- Mode démonstration : un carnet d’exemple par visiteur, sans inscription

## Lancer le projet

Avec Docker :

```sh
docker build -t pesee .
docker run -p 3000:3000 -e HTTPS=false -e DEMO=true -e SECRET_KEY_BASE=$(openssl rand -hex 64) pesee
```

Puis http://localhost:3000. Pour développer, avec Ruby 3.4 :

```sh
cd src
bundle install
bin/rails db:prepare db:seed
bin/rails server
```

Le compte local est `demo@example.com`, mot de passe `motdepasse`.

| Variable | Rôle |
|---|---|
| `SECRET_KEY_BASE` | Obligatoire en production |
| `DEMO` | `true` : carnets d’exemple effacés après un jour, création de compte fermée |
| `HTTPS` | `false` pour essayer en local sans HTTPS |
| `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASSWORD`, `MAIL_FROM`, `APP_HOST` | Envoi du lien « mot de passe oublié ». Sans eux, le lien n’est pas proposé. |

## Choix techniques

- **Rails 7.2, SQLite et Devise**, sans framework JavaScript ni CSS : les pages et les graphiques sont rendus par le serveur.
- `Courbe` calcule la moyenne sur 7 jours réels, même s’il manque des mesures, en un seul passage.
- Un jour non noté n’est pas compté comme zéro dans la moyenne des pas.
- L’unicité d’une mesure par jour est garantie par la base, pas seulement par le formulaire.
- Politique de sécurité du contenu (CSP) limitée au site lui-même et aux photos d’Unsplash.

## Tests

```sh
cd src && bin/rails test
```

Ils couvrent les moyennes, les saisies refusées, l’import, la séparation entre les comptes et le mode démonstration.

Les notes prises pendant le cours de Ruby sont dans [docs/notes-de-cours.md](docs/notes-de-cours.md).

Photo [Unsplash](https://unsplash.com/license), icônes [Lucide](https://lucide.dev) (ISC), police Schibsted Grotesk (OFL).

## À faire

- Passer à Rails 8 : la version 7.2 utilisée ici n'est plus maintenue depuis août 2026.
