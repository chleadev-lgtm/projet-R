library(tidyverse)
library(janitor)

# 1. Import brut
cars_raw <- read_csv("data/used_cars.csv", na = c("", "NA", "N/A", "–", "-"),
                     show_col_types = FALSE) |>
  clean_names()

# Inspection
glimpse(cars_raw)
colSums(is.na(cars_raw))

# 2. Nettoyage de base
annee_ref <- max(cars_raw$model_year, na.rm = TRUE)

cars_clean <- cars_raw |>
  mutate(
    # Conversion texte -> numérique (retire $, virgules, "mi.", etc.)
    price      = parse_number(as.character(price)),
    milage     = parse_number(as.character(milage)),
    model_year = as.integer(model_year),
    # Âge relatif à la date du dataset (évite des âges négatifs)
    age        = annee_ref - model_year,
    # Extraction depuis la chaîne "engine"
    hp         = str_extract(engine, "\\d+(\\.\\d+)?(?=\\s*HP)") |> as.numeric(),
    liters     = str_extract(engine, "\\d+(\\.\\d+)?(?=\\s*L\\b)") |> as.numeric(),
    # Harmonisation des variables catégorielles
    accident    = replace_na(accident, "Non renseigné"),
    clean_title = replace_na(clean_title, "Non renseigné"),
    fuel_type   = replace_na(fuel_type, "Non renseigné")
  ) |>
  # Retrait des lignes sans prix valide (le cas échéant)
  filter(!is.na(price), price > 0)

# 3. Sauvegarde au format RDS (conserve les types de colonnes)
saveRDS(cars_clean, "data/cars_clean.rds")