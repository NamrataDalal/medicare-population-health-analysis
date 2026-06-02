# ============================================================
# Project: Behavioral Risk Factors & Preventable 
#          Hospitalizations in Medicare Beneficiaries
# Script:  01 - Data Cleaning & Exploration
# Author:  Namrata Dalal
# Date:    June 2026
# ============================================================

# ---- 1. Load Libraries ----
library(tidyverse)
library(janitor)
library(skimr)

# ---- 2. Load Data ----
medicare <- read_csv("data/medicare_geographic_variation.csv",
                     show_col_types = FALSE)

# ---- 3. Filter to State Level, Most Recent Year, All Ages ----
medicare_state <- medicare %>%
  filter(BENE_GEO_LVL == "State",
         BENE_AGE_LVL == "All",
         YEAR == 2024)

cat("Rows after filtering:", nrow(medicare_state), "\n")
cat("States included:", unique(medicare_state$BENE_GEO_DESC), "\n")

# ---- 4. Select & Clean Key Variables ----
medicare_clean <- medicare_state %>%
  select(
    # Geography
    YEAR, BENE_GEO_DESC,
    
    # Demographics
    BENES_TOTAL_CNT, BENE_AVG_AGE,
    BENE_FEML_PCT,
    BENE_RACE_WHT_PCT, BENE_RACE_BLACK_PCT,
    BENE_RACE_HSPNC_PCT,
    BENE_DUAL_PCT,        # dual eligible = low income proxy
    
    # Utilization & Cost
    TOT_MDCR_STDZD_PYMT_PC,
    IP_CVRD_STAYS_PER_1000_BENES,
    ER_VISITS_PER_1000_BENES,
    ACUTE_HOSP_READMSN_PCT,
    
    # Preventable Hospitalizations (our outcome variables)
    PQI03_DBTS_AGE_65_74,
    PQI05_COPD_ASTHMA_AGE_65_74,
    PQI07_HYPRTNSN_AGE_65_74,
    PQI08_CHF_AGE_65_74,
    PQI11_BCTRL_PNA_AGE_65_74,
    PQI12_UTI_AGE_65_74,
    PQI16_LWRXTRMTY_AMPUTN_AGE_65_74
  ) %>%
  clean_names() %>%
  # Convert PQI columns from character to numeric
  mutate(across(starts_with("pqi"), as.numeric))

cat("\nRows in clean dataset:", nrow(medicare_clean), "\n")
cat("Missing values per column:\n")
print(colSums(is.na(medicare_clean)))

# ---- 5. Quick Summary of Key Outcomes ----
cat("\n--- Summary of Preventable Hospitalization Rates ---\n")
medicare_clean %>%
  select(starts_with("pqi")) %>%
  summary() %>%
  print()

# ---- 6. Save Clean Dataset ----
write_csv(medicare_clean, "data/medicare_clean.csv")
cat("\nClean data saved to data/medicare_clean.csv\n")