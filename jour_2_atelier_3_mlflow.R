# =============================================================================
# jour_2_atelier_3_mlflow.R : MLflow, principes
# =============================================================================
# Script fourni, à lancer ligne par ligne : vérifier que R trouve le serveur,
# créer un run factice, le retrouver.
# =============================================================================

library(tidyverse)
library(here)
library(mlflow)

# ---- 1. Le serveur -----------------------------------------------------------
# Serveur lancé dans un terminal, depuis un dossier dédié :
#   mlflow server --port 5001 --workers 1
Sys.getenv("MLFLOW_TRACKING_URI")

# ---- 2. Un run factice -------------------------------------------------------
mlflow_set_experiment(experiment_name = "iacv_bloc_3")

run <- mlflow_start_run()
mlflow_set_tag("mlflow.runName", "essai_factice")

# Paramètres : choisis avant l'entraînement
mlflow_log_param("split_unit", "station")
mlflow_log_param("seed", 1)

# Métrique : mesurée après (valeur inventée)
mlflow_log_metric("ap50", 0.42)

# Tag : une étiquette
mlflow_set_tag("statut", "demonstration")

# Artefact : un fichier gardé avec le run
notes <- here("data", "notes.txt")
write_lines("Run factice du bloc 3 : rien n'a été entraîné.", notes)
mlflow_log_artifact(notes)

mlflow_end_run()

# L'adresse du run dans l'interface
str_c(
  Sys.getenv("MLFLOW_TRACKING_URI"),
  "/#/experiments/",
  run$experiment_id,
  "/runs/",
  run$run_uuid
)

# ---- 3. Retrouver le run -----------------------------------------------------
runs <- mlflow_search_runs(
  experiment_ids = mlflow_get_experiment(name = "iacv_bloc_3")$experiment_id
)
runs |>
  select(run_name, status, start_time)

# Puis dans l'interface, à l'adresse de MLFLOW_TRACKING_URI.
