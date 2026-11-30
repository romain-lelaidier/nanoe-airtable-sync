# Installation

## 1. Installation manuelle (ordi perso)

1. Installer `uv` (https://docs.astral.sh/uv/getting-started/installation/)
2. Cloner le repository : `git clone git@github.com:romain-lelaidier/nanoe-airtable-sync.git`
3. Générer l'environnement Python avec `uv` : `uv sync`
4. Récupérer et copier le fichier d'environnement `.env` à la racine du projet
5. Exécuter les scripts avec la commande `uv run [my_script].py` (exemple : `uv run processor.py`)


## 2. Installation avec Portainer

1. Se connecter à Portainer (https://portainer.nanoe.net/)
2. Ouvrir la liste des stacks dans l'environnement `local`
3. Cliquer sur "Add stack"
    - nommer le stack (`airtable-sync`)
    - sélectionner la "Build method" : "Repository"
    - ce repository ne nécessite pas d'authentification : il suffit seulement de renseigner l'URL du repository (https://github.com/romain-lelaidier/nanoe-airtable-sync)
    - renseigner les variables d'environnement à partir du fichier `.env`
    - cliquer sur "Deploy the stack"
4. S'assurer que le container tourne avec succès en affichant ses logs depuis l'interface du stack