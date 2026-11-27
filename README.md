# Nanoé : airtable-sync

**Objectif** : traiter, combiner et envoyer sur Airtable toutes les données nécessaires à l'exploitation (base `Gestion Opérations`).

## run_airtable_full_sync

La fonction `run_airtable_full_sync`, dans le fichier `processor.py`, est au coeur du projet : c'est elle qui télécharge toutes les données, les traite et les envoie sur Airtable. Elle se base sur le fichier `config/sources.yaml`. Pour chaque entrée (source) de ce fichier :

1. **fetching** : les données brutes de la source sont téléchargées en fonction du type de source (`sql` ou `kobo`) au format `pandas.DataFrame`
2. **add-ons** : si des add-ons sont spécifiés dans la source (liste des clients, taux de rechargement...), ceux-ci sont téléchargés ou recalculés à partir des données déjà téléchargées
3. **post-processing** : la DataFrame contenant les données brutes est éventuellement traitée par Python afin de normaliser les données et les noms des champs. C'est ici que les add-ons sont combinés aux données de la source.
4. **syncing** : la DataFrame propre est envoyée sur Airtable selon les options spécifiées dans la source : ajout et/ou modification et/ou suppression d'entrées dans la table d'arrivée (par défaut, les trois)

Chaque source est identifiée par l'option `name` (exemple : `nr`, `staff`, etc.), et peut être désactivée avec l'option `active: false`.

## 1. Fetching

Sources définies dans le fichier `config/sources.yaml` :
- option `name` : nom de la source
- option `type` : type de source
    - `sql` $\rightarrow$ nécessite également l'option `sql_file`. La source sera récupérée depuis le SI en exécutant le query dans `sql_file` (dossier `si_queries`)
    - `kobo` $\rightarrow$ nécessite également les options `server` (serveur hébergeant les kobo), `asset_uid` (l'ID du formulaire à récupérer), `token_env` (nom de la variable d'environnement contenant le token d'accès à ce formulaire)

## 2. Add-ons

Définis pour chaque source avec l'option `addons` : liste des noms (clés) des addons, séparés par une virgule (exemple `addons: revenus,tr`).

Chaque clé doit correspondre à une fonction de téléchargement de l'add-on, renvoyant un objet quelconque (le plus souvent une DataFrame), agrémentée de la macro `@addon("cle")`, dans le fichier `processor.py`. La macro permet une gestion intelligente de l'add-on en évitant de télécharger plusieurs fois un même add-on, voire en récupérant l'add-on à partir des sources déjà téléchargées.

Les add-ons téléchargés sont envoyés en arguments nommés de la fonction de post-processing de la source.

## 3. Post-processing

Dans `utils/post_processors.py`, une fonction de signature `(pd.DataFrame, **kwargs) -> pd.DataFrame` peut être définie et agrémentée de la macro `@post_processor("nom_de_la_source")` afin de retraiter les données brutes issues de l'étape 1 et les add-ons issus de l'étape 2. C'est l'occasion notamment de normaliser les données à envoyer sur Airtable, combiner les colonnes pour le traitement des Kobos, lier les données aux add-ons (taux de rechargement, id client, etc.)

Les données brutes issues d'une source sans fonction de post-processing (macro non-déclarée) seront envoyées telles qu'elle à l'étape 4.

## 4. Syncing

Les données issues de l'étape 3 sont envoyées sur Airtable.

Le fichier `config/airtable.yaml` renseigne les champs à synchroniser pour chaque table de la base. Les champs sont renseignés par ID afin que les synchronisations soient robustes face au renommement d'un champ sur Airtable. Le matching `fldxxxxxx:field_key` indique que la colonne `field_key`, si elle est présente dans la DataFrame issue de l'étape 3, sera mappée sur le champ dont l'ID est `fldxxxxxx` sur Airtable.

Chaque source, par défaut, est envoyée sur la table dont la clé dans `config/airtable.yaml` correspond au nom de la source (option `name`). Mais une autre table peut être spécifiée avec l'option `airtable_key`, ce qui permet notamment d'envoyer plusieurs sources différentes sur une seule et même table Airtable.
