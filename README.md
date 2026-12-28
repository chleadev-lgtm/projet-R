# projet-R — Analyse des prix de véhicules d'occasion

Projet de statistique appliquée basé sur le jeu de données Kaggle *Used Car Price Prediction Dataset* (4 009 observations et 15 variables après nettoyage).

---

## 1. Structure du dépôt

```text
projet-R/
├── projet-R.Rproj                     # À ouvrir systématiquement dans RStudio
├── rapport.Rmd                        # Fichier maître (assemble les sections)
├── data/
│   ├── used_cars.csv                  # Données brutes (ne pas modifier)
│   └── cars_clean.rds                 # Données nettoyées partagées (binaire)
├── R/
│   ├──clean_data.R                   # Script unique de nettoyage des données
│   └── app.R                         # Application R Shiny
├── sections/                          # Une section par membre (anti-conflits)
│   ├── 01_donnees_univarie.Rmd        # Membre 1 : [Prénom]
│   ├── 02_bivarie_tests.Rmd           # Membre 2 : [Prénom]
│   ├── 03_modelisation.Rmd            # Membre 3 : [Prénom]
│   └── 04_conclusion_limites.Rmd      # Membre 4 : [Prénom]
├── .gitignore
└── README.md
```

---
### Étape 1 — Installer les prérequis système (Pour Linux)
Cloner le dépôt 
Pour linux il peut être nécessaire d'installer ce qui suit : 
```bash
sudo apt update && sudo apt install -y \
  libcurl4-openssl-dev libxml2-dev \
  libfontconfig1-dev libfreetype6-dev \
  libharfbuzz-dev libfribidi-dev \
  libpng-dev libtiff-dev libjpeg-dev
```


### Étape 2 — Installer les paquets R
À exécuter **une seule fois dans la Console R** (jamais à l'intérieur d'un fichier `.Rmd`) :

```r
install.packages(c(
  "tidyverse", "janitor", "scales",
  "shiny", "bslib", "plotly", "DT",
  "knitr", "rmarkdown", "kableExtra",
  "naniar", "broom", "here"
))
```



## 3. Répartition des fichiers

| Membre | Fichier principal | Contenu |
| --- | --- | --- |
| Membre 1 — `[Prénom]` | `sections/01_donnees_univarie.Rmd` | Présentation, valeurs manquantes, stats descriptives et univarié |
| Membre 2 — `[Prénom]` | `sections/02_bivarie_tests.Rmd` | Analyse bivariée, corrélations et tests d'hypothèses |
| Membre 3 — `[Prénom]` | `sections/03_modelisation.Rmd` | Régression linéaire multiple sur `log(price)` et diagnostic |
| Membre 4 — `[Prénom]` | `sections/04_conclusion_limites.Rmd` | Limites, présentation de l'app Shiny et conclusions potentielles |

*Les fichiers dans `sections/` ne doivent **pas** contenir d'en-tête YAML (`---`) : ils héritent directement du thème, des librairies et du jeu de données `cars` chargés dans `rapport.Rmd`.*

---


## 4. Routine Git de groupe (éviter les conflits)

### Règle d'or
**Ne code jamais directement sur `main`**, travaille uniquement sur **tes fichiers assignés**, et préviens le groupe avant de toucher à `rapport.Rmd`, `R/clean_data.R` ou `data/cars_clean.rds` (un fichier binaire `.rds` ne peut pas être fusionné par Git).

### Cycle de travail (Terminal)

```bash
# 1. Récupérer la dernière version validée de main
git checkout main
git pull origin main

# 2. Créer ta branche pour la tâche en cours
git checkout -b feat/section-01-univarie

# 3. Travailler, tester (voir checklist ci-dessous), puis commiter
git status
git add sections/01_donnees_univarie.Rmd
git commit -m "feat: complète l'analyse univariée des prix"
git push -u origin feat/section-01-univarie
```

*(Les envois suivants sur la même branche se font avec un simple `git push`.)*

Avant de fusionner sur GitHub, récupère ce qui a avancé sur `main` :

```bash
git fetch origin
git merge origin/main
```

Puis sur GitHub : clique sur **Compare & pull request**, vérifie dans **Files changed** qu'aucun fichier parasite ne s'est glissé, fusionne (**Merge pull request**) et supprime la branche. Enfin, repasse sur `main` :

```bash
git checkout main
git pull
git branch -d feat/section-01-univarie
git fetch --prune
```
---

## 5. Checklist avant chaque Push / Pull Request

- [ ] **Session vierge :** `Session > Restart R` (`Ctrl + Shift + F10`), puis **Knit** `rapport.Rmd` (ou **Run App** `app.R`) sans erreur.
- [ ] **Pas de fichiers générés :** ne force jamais l'ajout de `rapport.html`, `rapport.pdf` ou des dossiers `*_cache/` / `*_files/` (ils sont dans `.gitignore`).
- [ ] **Pas d'`install.packages()`** dans `rapport.Rmd`, `sections/*.Rmd` ou `app.R`.
- [ ] **Graphiques complets :** titre, sous-titre si utile, labels d'axes avec unités, légende lisible et source (`caption`).
- [ ] **Nouveau paquet ajouté ?** Ajoute-le dans la section 2.3 de ce `README.md` et préviens le groupe.
- [ ] **Nom des objets :** utilise des préfixes propres à ta section (`p_m1_...`, `res_m2_...`) pour éviter d'écraser les variables d'un autre membre lors de la compilation.

---

## 6. Dépannage rapide

| Erreur rencontrée | Solution |
| --- | --- |
| `libcurl / fontconfig / libxml-2.0 was not found` (Linux) | Installer les paquets `-dev` de l'étape 2.2 puis relancer `install.packages()`. |
| `l'espace de noms 'knitr' est importé par 'rmarkdown' et ne peut pas être déchargé` | Faire `Session > Restart R` (répondre **Non** à la sauvegarde de `.RData`), retirer tout `install.packages()` du `.Rmd`, puis relancer **Knit**. |
| `impossible d'ouvrir la connexion` sur `cars_clean.rds` | Vérifier que le projet est bien ouvert via `projet-R.Rproj` et que `data/cars_clean.rds` existe (sinon lancer `source("R/clean_data.R")`). |
| `objet 'price' introuvable` (et 50 obs / 2 variables affichées) | `cars` n'a pas été chargé et R utilise son jeu intégré `datasets::cars` : vérifier le bloc `setup` de `rapport.Rmd` et relancer `source("R/clean_data.R")` si besoin. |
| `impossible de trouver la fonction "gg_miss_var"` | Vérifier que `library(naniar)` est bien chargé dans le bloc `setup` de `rapport.Rmd`. |
| Conflit Git lors d'un `merge` | Pour annuler sans risque : `git merge --abort`. Sinon supprimer les marqueurs `<<<<<<<`, `=======`, `>>>>>>>`, vérifier que le code tourne, puis `git add`, `git commit` et `git push`. |
