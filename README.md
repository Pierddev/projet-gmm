# Projet BTS SIO : Projet GMM

Structure suggérée pour le dépot du [projet BTS SIO](https://gitlab.com/docusland/bts-sio-projet-gmm).

Le dépôt ici est structuré de la manière suivante : 

```
TUI <--> API <--> DB

```


## Installation de ce projet

Créez un fichier .env contenant les informations suivantes : 
```shell
POSTGRES_DB=bts_sio_gmm
POSTGRES_USER=myuser
POSTGRES_PASSWORD=change_me_to_a_secure_password
```

## TUI

Le TUI est une interface graphique de terminal. Ainsi, s'agissant d'une interface client elle est disponible depuis le conteneur docker.
On peut donc y accéder de la manière suivante : 
```shell
docker compose run --rm tui
```

Mais il est guère pratique de l'utiliser. 
Ainsi ce client, étant à destination d'être un client lourd, il pourra être compilé en toute fin de projet et à lancer depuis votre IDE ou terminal directement. 
Un fichier Makefile a été mis à disposition afin de faciliter le développement et le lancement de services. 


## API
L'api quant à elle, implémentée en FastAPI est accessible à l'url suivante : [http://localhost:8000](http://localhost:8000).
Elle dispose également d'un Swagger accessible ici : [http://localhost:8000/docs](http://localhost:8000/docs)
L'API est connectée à une base de données PostgreSQL.

## PostgreSQL
La base de données de votre application. 
Elle est accessible par le biais du client de BDD de votre choix, sur le PORT 5432. 
Les identifiants sont ceux que vous avez spécifié dans le fichier .env.

