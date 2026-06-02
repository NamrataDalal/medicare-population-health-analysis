# ============================================================
# Project: Behavioral Risk Factors & Preventable
#          Hospitalizations in Medicare Beneficiaries
# Script:  02 - Analysis & Visualization
# Author:  Namrata Dalal
# Date:    June 2026
# ============================================================

# ---- 1. Load Libraries ----
library(tidyverse)
library(janitor)

# ---- 2. Load Clean Data ----
medicare <- read_csv("data/medicare_clean.csv", show_col_types = FALSE)

# ---- 3. Remove Territories (keep 50 states + DC) ----
medicare_states <- medicare %>%
  filter(!bene_geo_desc %in% c("PR", "VI", "ZZ", "Territory"))

cat("States in analysis:", nrow(medicare_states), "\n")

# ---- 4. Create Composite Preventable Hospitalization Score ----
medicare_states <- medicare_states %>%
  mutate(
    pqi_composite = rowMeans(
      select(., pqi03_dbts_age_65_74,
             pqi05_copd_asthma_age_65_74,
             pqi07_hyprtnsn_age_65_74,
             pqi08_chf_age_65_74,
             pqi11_bctrl_pna_age_65_74,
             pqi12_uti_age_65_74,
             pqi16_lwrxtrmty_amputn_age_65_74),
      na.rm = TRUE)
  )

# ---- 5. VISUALIZATION 1: Top & Bottom 10 States by Composite Score ----
top_bottom <- medicare_states %>%
  arrange(desc(pqi_composite)) %>%
  mutate(rank_group = case_when(
    row_number() <= 10 ~ "Highest Preventable Hospitalizations",
    row_number() > n() - 10 ~ "Lowest Preventable Hospitalizations",
    TRUE ~ NA_character_
  )) %>%
  filter(!is.na(rank_group))

plot1 <- ggplot(top_bottom,
                aes(x = reorder(bene_geo_desc, pqi_composite),
                    y = pqi_composite,
                    fill = rank_group)) +
  geom_col() +
  coord_flip() +
  scale_fill_manual(values = c("Highest Preventable Hospitalizations" = "#d73027",
                               "Lowest Preventable Hospitalizations" = "#4575b4")) +
  labs(
    title = "States with Highest and Lowest Preventable Hospitalization Rates",
    subtitle = "Medicare Beneficiaries Ages 65-74, 2024",
    x = "State",
    y = "Composite Preventable Hospitalization Score",
    fill = "",
    caption = "Source: CMS Medicare Geographic Variation Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top")

ggsave("outputs/plot1_top_bottom_states.png", plot1,
       width = 10, height = 7, dpi = 300)
cat("Plot 1 saved\n")

# ---- 6. VISUALIZATION 2: Dual Eligibility vs Preventable Hospitalizations ----
plot2 <- ggplot(medicare_states,
                aes(x = bene_dual_pct, y = pqi_composite)) +
  geom_point(aes(size = benes_total_cnt), alpha = 0.6, color = "#d73027") +
  geom_smooth(method = "lm", se = TRUE, color = "#333333") +
  geom_text(aes(label = bene_geo_desc),
            hjust = -0.2, size = 3, check_overlap = TRUE) +
  labs(
    title = "Low-Income Medicare Beneficiaries and Preventable Hospitalizations",
    subtitle = "Dual eligibility rate as a proxy for low income, by state (2024)",
    x = "Dual Eligible Beneficiaries (%)",
    y = "Composite Preventable Hospitalization Score",
    size = "Total Beneficiaries",
    caption = "Source: CMS Medicare Geographic Variation Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "bottom")

ggsave("outputs/plot2_dualeligibility_pqi.png", plot2,
       width = 10, height = 7, dpi = 300)
cat("Plot 2 saved\n")

# ---- 7. VISUALIZATION 3: Race & Preventable Hospitalizations ----
plot3 <- ggplot(medicare_states,
                aes(x = bene_race_black_pct, y = pqi_composite)) +
  geom_point(alpha = 0.6, color = "#4575b4", size = 3) +
  geom_smooth(method = "lm", se = TRUE, color = "#333333") +
  geom_text(aes(label = bene_geo_desc),
            hjust = -0.2, size = 3, check_overlap = TRUE) +
  labs(
    title = "Black Medicare Beneficiary Proportion and Preventable Hospitalizations",
    subtitle = "By state, Medicare beneficiaries ages 65-74 (2024)",
    x = "Black Beneficiaries (%)",
    y = "Composite Preventable Hospitalization Score",
    caption = "Source: CMS Medicare Geographic Variation Dataset"
  ) +
  theme_minimal(base_size = 13)

ggsave("outputs/plot3_race_pqi.png", plot3,
       width = 10, height = 7, dpi = 300)
cat("Plot 3 saved\n")

# ---- 8. REGRESSION: What predicts preventable hospitalizations? ----
model <- lm(pqi_composite ~
              bene_dual_pct +
              bene_race_black_pct +
              bene_race_hspnc_pct +
              bene_avg_age +
              er_visits_per_1000_benes,
            data = medicare_states)

cat("\n--- Regression Results ---\n")
summary(model)