# Entraînements de référence

Les deux entraînements du jour 2, bloc 4, faits avec `viame train` sur l'extrait de FishTrack23 fourni avec `seal` :

- `station/` : split par station ;
- `nested/` : split emboîté (bateau, puis station).

Chaque dossier contient :

- `lists/` : les listes données à `viame train` ;
- `trained_model.zip` : la sortie de `viame train`. Trop lourd pour git (environ 140 Mo) : à télécharger depuis la release `runs-reference` du dépôt.

```r
options(timeout = 600)
url <- "https://github.com/pyranhia/form_iacv_ws/releases/download/runs-reference"
for (split_name in c("station", "nested")) {
  download.file(
    file.path(url, paste0(split_name, "_trained_model.zip")),
    file.path("runs_reference", split_name, "trained_model.zip"),
    mode = "wb"
  )
}
```

## Données

FishTrack23 : Dawkins et al., WACV 2024, licence CC BY 4.0.
