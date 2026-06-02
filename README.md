# Behavioral Risk Factors and Preventable Hospitalizations in Medicare Beneficiaries

## Overview
This project analyzes state-level variation in preventable hospitalization rates among Medicare beneficiaries ages 65-74 across the United States, using 2024 CMS Medicare Geographic Variation data.

## Research Question
Which demographic and utilization factors are associated with higher rates of preventable hospitalizations among Medicare beneficiaries at the state level?

## Key Findings
- The model explains 56% of variation in preventable hospitalization rates across states
- Proportion of Black beneficiaries was the strongest predictor (p < 0.001), reflecting well-documented racial disparities in access to preventive primary care
- ER visit rates were significantly associated with preventable hospitalizations (p < 0.001), suggesting high ER utilization signals gaps in primary care access
- States with the highest preventable hospitalization rates were concentrated in the South and Southeast

## Data Source
CMS Medicare Geographic Variation by National, State and County 2024
https://data.cms.gov

## Methods
- Data cleaning and variable selection in R using tidyverse and janitor
- Composite Prevention Quality Indicator score across 7 conditions including diabetes, COPD, hypertension, heart failure, pneumonia, UTI, and lower extremity amputation
- Multivariate linear regression controlling for demographics and utilization
- Data visualization using ggplot2

## Repository Structure
- data/ contains the cleaned analysis dataset
- scripts/01_data_exploration.R handles data loading and cleaning
- scripts/02_analysis.R handles visualizations and regression
- outputs/plot1_top_bottom_states.png shows state rankings
- outputs/plot2_dualeligibility_pqi.png shows income vs hospitalizations
- outputs/plot3_race_pqi.png shows race vs hospitalizations
- outputs/regression_results.txt contains the full regression output

## Tools and Skills Demonstrated
- R with tidyverse, ggplot2, and janitor
- Real-world CMS Medicare data analysis
- Multivariate regression analysis
- Data visualization
- Reproducible research workflow with GitHub

## Author
Namrata Dalal
MS Pharmaceutical Economics and Policy
