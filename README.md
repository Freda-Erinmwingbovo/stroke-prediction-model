# Stroke Prediction and Risk Modelling

**Role:** Health Data Analyst  
**Organisation:** Healthcare Organisation (Simulated Clinical Setting)  
**Tools:** R · tidymodels · Quarto · Vetiver · Shiny  
**Records Analysed:** 5,109 Patient Records  
**Date:** March 2026

---

## Project Overview

This project builds and deploys a validated stroke prediction model for a leading healthcare organisation experiencing an increasing trend in stroke diagnoses across its patient population. Working as a health data analyst, the full analytical pipeline is implemented — from raw data ingestion and preprocessing through to model training, evaluation, and clinical deployment.

According to the World Health Organization (WHO), stroke is the second leading cause of death globally, responsible for approximately 11% of all deaths. Early identification of at-risk patients offers a critical window for preventive intervention. This project leverages 5,109 patient records across 11 clinical and demographic features to build a model that supports frontline clinical decision-making.

---

## Project Objectives

1. Explore the dataset to identify the most important patient and clinical characteristics associated with stroke risk
2. Build a well-validated stroke prediction model for clinical use
3. Deploy the model to enhance the organisation's clinical decision-making

---

## Repository Structure

```
stroke-prediction-model/
│
├── stroke-prediction.qmd               # Quarto source document
├── stroke-prediction.html              # Rendered HTML report
├── healthcare-dataset-stroke-data.csv  # Patient dataset
├── stroke_logistic_model.rds           # Saved best model
├── plumber.R                           # Vetiver REST API
├── app.R                               # Shiny deployment app
├── shiny_empty.png                     # Shiny app screenshot — empty state
├── shiny_result.png                    # Shiny app screenshot — prediction result
└── README.md                           # Project documentation
```

---

## Methodology

### Data Preprocessing
- Loaded and inspected 5,110 patient records across 12 variables
- Corrected data types — `bmi` coerced from character to numeric, categorical variables converted to factors
- Removed non-predictive `id` column and single "Other" gender record
- Identified and imputed 201 missing `bmi` values (3.93%) using median imputation

### Feature Selection
- Correlation analysis conducted for numeric predictors against stroke outcome
- Chi-square tests conducted for all categorical predictors
- `gender` (p = 0.560) and `residence_type` (p = 0.300) excluded as non-significant
- Final feature set: `age`, `avg_glucose_level`, `bmi`, `hypertension`, `heart_disease`, `ever_married`, `work_type`, `smoking_status`

### Modelling
- Five classification models trained: Logistic Regression, Decision Tree, Random Forest, SVM, XGBoost
- 80/20 stratified train/test split
- SMOTE applied to training set to address 95/5 class imbalance
- 5-fold cross validation used during training
- Hyperparameter tuning conducted via grid search for all five models

### Model Evaluation
| Model | Accuracy | ROC AUC | Sensitivity | Specificity |
|---|---|---|---|---|
| **Logistic Regression** | **0.739** | **0.847** | **0.737** | **0.739** |
| Decision Tree | 0.781 | 0.802 | 0.789 | 0.780 |
| Random Forest | 0.892 | 0.818 | 0.386 | 0.922 |
| SVM | 0.717 | 0.836 | 0.772 | 0.714 |
| XGBoost | 0.779 | 0.832 | 0.719 | 0.782 |

### Model Selection
**Logistic Regression** was selected as the best model based on:
- Highest ROC AUC of 0.847, the most reliable metric for imbalanced classification
- Most clinically balanced sensitivity (0.737) and specificity (0.739)
- Full interpretability, clinicians can understand which factors drive each prediction

### Deployment

**Vetiver** — model packaged as a versioned REST API with `/predict`, `/ping`, `/metadata`, and `/prototype` endpoints.
**Shiny** — interactive clinical tool allowing clinicians to input patient characteristics and receive immediate stroke risk predictions.
![Shiny App — Input Interface](shiny_empty.png)
![Shiny App — Prediction Result](shiny_result.png)s

---

## Key Findings

- **Age** is the single strongest predictor of stroke risk, cases are virtually absent below age 40 and rise sharply from age 60 onwards
- **Average glucose level** and **hypertension** are the strongest secondary predictors
- **Heart disease** and **ever married** also carry significantly elevated stroke rates
- **Class imbalance** (95% / 4.87%) was the primary modelling challenge, addressed through SMOTE resampling

---

## How to Reproduce

1. Clone this repository
2. Open `stroke-prediction.qmd` in RStudio
3. Ensure all packages are installed (the setup chunk handles this automatically)
4. Place `healthcare-dataset-stroke-data.csv` in the project root
5. Click **Render** to reproduce the full report
6. Run `app.R` in RStudio to launch the Shiny prediction tool

---

## Dataset

The dataset is sourced from Kaggle:  
[Healthcare Dataset — Stroke Data](https://www.kaggle.com/datasets/fedesoriano/stroke-prediction-dataset)

---

## Author

**Freda Erinmwingbovo**  
Data Analyst and Data Scientist  
[LinkedIn](https://www.linkedin.com/in/freda-erinmwingbovo) · [Portfolio](https://freda-erinmwingbovo.github.io) · [Coursera](https://www.coursera.org/learner/freda-erinmwingbovo)
