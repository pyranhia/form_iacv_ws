# =============================================================================
# check_setup.R : verifier un poste avant la formation IA et CV avancee
# =============================================================================
# Ce que fait ce script :
# - il verifie ce qui est installe sur ce poste et affiche le resultat ;
# - il interroge le serveur MLflow que vous avez lance sur ce poste
#   (127.0.0.1) et y enregistre un run de test : une experience
#   "verification", une valeur et un petit fichier texte, a chaque lancement.
# Ce qu'il ne fait pas :
# - il n'installe rien et ne modifie aucun fichier de configuration : si
#   besoin, il affiche la commande ou la ligne a ajouter, et c'est vous qui
#   la lancez ;
# - il n'envoie rien en dehors de ce poste ;
# - il ne lit aucun de vos fichiers de donnees.
# =============================================================================
# Mode d'emploi : demarrer le serveur MLflow (voir l'email), puis cliquer sur
# "Source". Quatre verifications : R, paquets, commande mlflow, serveur
# MLflow. Chacune affiche "OK" ou "A REGARDER" avec un "Que faire".
# Renvoyer toute la sortie.
# =============================================================================

# Affiche une ligne [OK] ou [A REGARDER], et le "Que faire" en cas d'echec.
report <- function(ok, detail, todo = NULL) {
  cat(sprintf("[%s] %s\n", if (ok) "OK" else "A REGARDER", detail))
  if (!ok && !is.null(todo)) {
    cat(sprintf("    Que faire : %s\n", todo))
  }
}

# Masque un long message de mlflow, sans rapport avec la verification.
Sys.setenv(MLFLOW_DISABLE_AGENT_HINT = "1")

# ---- 1. R --------------------------------------------------------------------
cat("\n== 1. R ==\n")
report(
  getRversion() >= "4.5.0",
  sprintf(
    "R %s (minimum : R 4.5.0, formation testee avec R 4.6.1)",
    getRversion()
  ),
  todo = "installer R 4.5.0 ou plus recent (https://cran.r-project.org), puis relancer le script"
)

# ---- 2. Paquets --------------------------------------------------------------
# Version minimale quand elle compte, NA sinon.
required <- c(
  tidyverse = NA,
  igraph = NA,
  withr = NA,
  mlflow = "3.10.1",
  testthat = "3.0.0",
  renv = NA
)
cat("\n== 2. Paquets ==\n")
to_install <- character(0) # paquets absents ou trop anciens
for (pkg in names(required)) {
  minimum <- required[[pkg]]
  installed <- requireNamespace(pkg, quietly = TRUE)
  version <- if (installed) format(utils::packageVersion(pkg)) else "absent"
  ok <- installed &&
    (is.na(minimum) || utils::packageVersion(pkg) >= minimum)
  if (!ok) {
    to_install <- c(to_install, pkg)
  }
  report(
    ok,
    sprintf(
      "%s %s%s",
      pkg,
      version,
      if (is.na(minimum)) "" else sprintf(" (minimum : %s)", minimum)
    )
  )
}
if (length(to_install) > 0) {
  cat(sprintf(
    "    Que faire : lancer cette commande, puis relancer le script :\n    install.packages(c(%s))\n",
    paste0('"', to_install, '"', collapse = ", ")
  ))
}

# ---- 3. Commande mlflow (Python) ---------------------------------------------
# Pour envoyer un fichier au serveur, le paquet R mlflow a besoin de la
# commande mlflow et d'un Python (variables MLFLOW_BIN et MLFLOW_PYTHON_BIN).
cat("\n== 3. Commande mlflow (Python) ==\n")
mlflow_bin <- Sys.getenv("MLFLOW_BIN")
if (mlflow_bin == "") {
  mlflow_bin <- unname(Sys.which("mlflow"))
}
python_bin <- Sys.getenv("MLFLOW_PYTHON_BIN")
if (python_bin == "") {
  python_bin <- unname(Sys.which("python"))
}
# Un python du dossier WindowsApps (Microsoft Store) n'est pas celui de MLflow.
python_store <- grepl("WindowsApps", python_bin, fixed = TRUE)
if (python_store) {
  python_bin <- ""
}

# Version de la commande mlflow, NA si elle ne repond pas.
mlflow_version <- if (mlflow_bin == "") {
  NA
} else {
  tryCatch(
    system2(mlflow_bin, "--version", stdout = TRUE, stderr = FALSE)[1],
    error = function(e) NA,
    warning = function(w) NA
  )
}

# Si MLflow a ete installe avec uv : donner les deux lignes pour .Renviron.
uv_tool_dir <- tryCatch(
  system2(
    "uv",
    c("--color", "never", "tool", "dir"),
    stdout = TRUE,
    stderr = FALSE
  )[1],
  error = function(e) NA,
  warning = function(w) NA
)
if (!is.na(uv_tool_dir) && dir.exists(file.path(uv_tool_dir, "mlflow"))) {
  windows <- .Platform$OS.type == "windows"
  tool_bin <- gsub(
    "\\\\",
    "/",
    file.path(uv_tool_dir, "mlflow", if (windows) "Scripts" else "bin")
  )
  exe <- if (windows) ".exe" else ""
  mlflow_todo <- sprintf(
    paste0(
      "ajouter ces deux lignes au fichier .Renviron, qui s'ouvre avec ",
      "file.edit(\"~/.Renviron\"), enregistrer, redemarrer R, puis relancer ",
      "le script :\n      MLFLOW_BIN=%s/mlflow%s\n      ",
      "MLFLOW_PYTHON_BIN=%s/python%s"
    ),
    tool_bin,
    exe,
    tool_bin,
    exe
  )
} else if (Sys.which("uv") == "") {
  # R ne voit pas uv : souvent, RStudio etait ouvert pendant l'installation.
  mlflow_todo <- paste(
    "uv est introuvable depuis R. Si uv et MLflow viennent d'etre installes,",
    "fermer completement RStudio (Session > Restart R ne suffit pas), le",
    "rouvrir, puis relancer le script. Sinon, installer uv (voir les",
    "prerequis), puis MLflow dans un terminal avec la commande",
    "uv tool install --python 3.14 \"mlflow==3.17.1\""
  )
} else {
  mlflow_todo <- paste(
    "installer MLflow dans un terminal avec la commande",
    "uv tool install --python 3.14 \"mlflow==3.17.1\".",
    "Fermer ensuite completement RStudio (Session > Restart R ne suffit pas),",
    "le rouvrir et relancer le script : il donnera les deux lignes a ajouter",
    "au fichier .Renviron"
  )
}

report(
  !is.na(mlflow_version) && python_bin != "",
  sprintf(
    "commande mlflow : %s ; Python : %s",
    if (!is.na(mlflow_version)) {
      sprintf("%s (%s)", mlflow_version, mlflow_bin)
    } else if (mlflow_bin == "") {
      "introuvable (ni dans MLFLOW_BIN, ni dans le PATH)"
    } else {
      sprintf("pas de reponse de %s", mlflow_bin)
    },
    if (python_bin != "") {
      python_bin
    } else if (python_store) {
      "alias du Microsoft Store (dossier WindowsApps), pas le Python de MLflow"
    } else {
      "introuvable (ni dans MLFLOW_PYTHON_BIN, ni dans le PATH)"
    }
  ),
  todo = mlflow_todo
)

# ---- 4. Serveur MLflow local -------------------------------------------------
cat("\n== 4. Serveur MLflow local ==\n")
uri <- Sys.getenv("MLFLOW_TRACKING_URI")
start_command <- "mlflow server --port 5001 --workers 1"
if (uri == "") {
  report(
    FALSE,
    "variable MLFLOW_TRACKING_URI non definie",
    todo = paste(
      "ouvrir le fichier .Renviron avec file.edit(\"~/.Renviron\"), y ajouter",
      "la ligne MLFLOW_TRACKING_URI=http://127.0.0.1:5001, enregistrer,",
      "redemarrer R, puis relancer le script"
    )
  )
} else if (!requireNamespace("mlflow", quietly = TRUE)) {
  report(FALSE, "paquet mlflow absent (etape 2) : verification impossible")
} else {
  # Le serveur repond-il ?
  server_version <- tryCatch(
    readLines(paste0(uri, "/version"), warn = FALSE)[1],
    error = function(e) NA,
    warning = function(w) NA
  )
  report(
    !is.na(server_version),
    if (is.na(server_version)) {
      sprintf("aucun serveur MLflow ne repond a %s", uri)
    } else {
      sprintf("serveur MLflow %s a %s", server_version, uri)
    },
    todo = paste0(
      "dans un terminal a part, se placer dans un dossier dedie ",
      "(par exemple mlflow_iacv, a cote du depot : cd ../mlflow_iacv ",
      "depuis le Terminal du projet), lancer ",
      start_command,
      " et laisser ce terminal ouvert, puis relancer le script. ",
      "Toujours relancer le serveur depuis ce dossier : il y enregistre ",
      "les runs. ",
      "Verifier aussi l'adresse dans MLFLOW_TRACKING_URI"
    )
  )

  # Un run de test avec un petit fichier, puis relecture sur le serveur.
  if (!is.na(server_version)) {
    tryCatch(
      {
        mlflow::mlflow_set_tracking_uri(uri)
        mlflow::mlflow_set_experiment(experiment_name = "verification")
        run <- mlflow::mlflow_start_run()
        mlflow::mlflow_log_metric("check", 1)
        artifact <- tempfile("check_artifact_", fileext = ".txt")
        writeLines("verification", artifact)
        # En cas d'erreur, le run est quand meme ferme.
        artifact_error <- tryCatch(
          {
            mlflow::mlflow_log_artifact(artifact)
            NULL
          },
          error = function(e) conditionMessage(e)
        )
        mlflow::mlflow_end_run()
        status <- mlflow::mlflow_get_run(run_id = run$run_uuid)$status
        listed <- mlflow::mlflow_list_artifacts(run_id = run$run_uuid)
        artifact_ok <- basename(artifact) %in% listed$path
        report(
          status == "FINISHED" && artifact_ok,
          sprintf(
            "run enregistre (statut : %s), artefact %s",
            status,
            if (artifact_ok) {
              "enregistre"
            } else {
              sprintf("absent (message : %s)", artifact_error)
            }
          ),
          todo = paste(
            "si l'etape 3 est A REGARDER, la corriger d'abord ;",
            "sinon renvoyer cette sortie telle quelle"
          )
        )
      },
      error = function(e) {
        report(
          FALSE,
          sprintf("echec du run. Message d'origine : %s", conditionMessage(e)),
          todo = "renvoyer cette sortie telle quelle"
        )
      }
    )
  }
}

# ---- Poste -------------------------------------------------------------------
cat("\n== Poste ==\n")
cat(
  R.version.string,
  "|",
  Sys.info()[["sysname"]],
  Sys.info()[["release"]],
  "\n"
)
