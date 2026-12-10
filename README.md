# Formation IA et vision par ordinateur avancée

Dépôt des participants de la formation **IA et vision par ordinateur avancée** proposée par [Pyranhia](https://pyranhia.eu).

Il contient les scripts des mises en pratique, à compléter au fil des deux jours.

## Contenu

```
form_iacv_ws/
├── check_setup.R                        # Vérification du poste avant la formation
├── jour_1_atelier_1_organiser.R         # Écrire la table de métadonnées
├── jour_1_atelier_2_jointure.R          # Joindre la table aux détections
├── jour_1_atelier_3_metadata.R          # Inventaire et contrôle des métadonnées
├── jour_1_atelier_4_viame.R             # Lire et contrôler un export VIAME
├── jour_1_atelier_5_fuite.R             # Mesurer la fuite de données
├── jour_1_atelier_6_unite.R             # Choisir l'unité du split
├── jour_1_atelier_7_tirages.R           # Premiers tirages avec make_split()
├── jour_2_atelier_1_split.R             # Construire un split robuste
├── jour_2_atelier_2_troncature.R        # Troncature du train, listes VIAME
├── jour_2_atelier_3_mlflow.R            # MLflow, principes
├── jour_2_atelier_4_mlflow_runs.R       # Enregistrer et comparer deux entraînements
├── jour_2_atelier_5_bout_en_bout.R      # De bout en bout sur votre export
├── runs_reference/                      # Entraînements de référence du jour 2
└── renv.lock                            # Versions des packages (reproductibilité)
```

Les scripts sont pré-remplis avec des sections `<Votre code ici>` à compléter. Le dernier, `jour_2_atelier_5_bout_en_bout.R`, s'écrit entièrement à partir des précédents.

## Utilisation

La formation se déroule sur vos postes, avec R, RStudio, uv et MLflow installés comme indiqué dans les prérequis techniques.

1. Clonez ce dépôt :

```bash
git clone https://github.com/pyranhia/form_iacv_ws.git
```

2. Ouvrez le projet `form_iacv_ws.Rproj` pour activer l'environnement `renv`.
3. Installez les packages, aux versions fixées pour la formation. Si `renv` demande « Do you want to proceed? », répondez `Y` :

```r
renv::restore()
```

4. Installez le package `seal`. Un message sur des « GitHub authentication credentials » peut s'afficher : il n'empêche pas l'installation, ignorez-le.

```r
renv::install("pyranhia/seal")
```

5. Lancez `check_setup.R` (bouton *Source*) : chaque vérification doit afficher `[OK]`. Sinon, suivez le « Que faire » affiché.

## MLflow

Les scripts du jour 2 enregistrent des runs sur un serveur MLflow lancé sur votre poste.

- Dans l'onglet Terminal de RStudio, projet ouvert, créez un dossier dédié à côté du dépôt (la première fois seulement), placez-vous dedans, puis lancez le serveur :

```bash
mkdir ../mlflow_iacv
cd ../mlflow_iacv
mlflow server --port 5001 --workers 1
```

- Laissez ce terminal ouvert. Relancez toujours le serveur depuis ce même dossier : il y enregistre les runs.
- Votre fichier `.Renviron` personnel (`file.edit("~/.Renviron")`) contient la ligne `MLFLOW_TRACKING_URI=http://127.0.0.1:5001`, et les deux lignes `MLFLOW_BIN` et `MLFLOW_PYTHON_BIN` données par `check_setup.R`. N'ajoutez pas de `.Renviron` dans ce dépôt : il masquerait le vôtre.

## Entraînements de référence

Le bloc 4 du jour 2 utilise deux entraînements de VIAME déjà faits. Les fichiers `trained_model.zip` sont trop lourds pour git : leur téléchargement est décrit dans [runs_reference/README.md](runs_reference/README.md).

## Données

Les exercices utilisent un extrait de FishTrack23, fourni avec `seal` : Dawkins et al., WACV 2024, licence CC BY 4.0.

## Ressources associées

- [seal](https://github.com/pyranhia/seal) : package R de la formation
- Contact : [contact@pyranhia.eu](mailto:contact@pyranhia.eu)

## Licence

Le code de ce dépôt est distribué sous licence [MIT](LICENSE.md).

© 2026 Pyranhia, Thelma Panaïotis
