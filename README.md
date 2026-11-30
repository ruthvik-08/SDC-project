# KrishiJal: All-India Crop Stress & Irrigation Priority Decision Support System

[![Python](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688.svg)](https://fastapi.tiangolo.com/)
[![Scikit-Learn](https://img.shields.io/badge/Scikit--Learn-ML%20Models-F7931E.svg)](https://scikit-learn.org/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0%20CRUD-4479A1.svg)](https://www.mysql.com/)
[![Kaggle](https://img.shields.io/badge/Kaggle-Notebook%20v5%20Synced-20BEFF.svg)](https://www.kaggle.com/code/ruthvikpasupunuri/crop-stress-and-irrigation-priority-decision-suppo)

**KrishiJal** is an end-to-end **Agricultural Intelligence and Decision Support System** prepared for KMIT SDC-I faculty evaluation. Designed primarily for **Irrigation Officers**, it unifies satellite/meteorological agro-climatic data, trained Scikit-Learn ML models, a MySQL 8.0 relational database, and a 6-module Leaflet + FastAPI portal covering **732 districts across India**.

---

## Primary Stakeholder & Decision-Support Workflow

**Primary Stakeholder:** **Irrigation Officer** (supported by district field farmer records as agricultural ecosystem context)

KrishiJal supports an Irrigation Officer across six practical operational tasks:
1. **Monitor District Agricultural Conditions:** Explore state and district choropleth layers across 732 districts (`36` Indian States & Union Territories, represented across `37` state boundary features).
2. **Identify Crop Stress Hotspots:** Detect districts and simulated field scenarios in `High` or `Severe` water stress using `Crop Stress` map overlays, risk pulse alerts, and Random Forest probabilities.
3. **Review Irrigation Priority Rankings:** Inspect the sortable, state-filterable 732-district urgency queue ordered from highest to lowest `Irrigation Priority Index (0–100)` with recommended irrigation depth (`mm`).
4. **Compare Districts Side-by-Side:** Compare multiple districts within any state or enter comma-separated district names (e.g., `Bikaner, Khammam`) in the Priority module, or inspect relative positions in the 2D PCA cluster plot.
5. **Examine Environmental Indicators:** Inspect 14 agro-climatic features including air temperature, humidity, rainfall, effective soil wetness, soil pH, organic carbon, solar radiation, NDVI, `ET0`, `ETc`, and Crop Water Stress Index (`CWSI`).
6. **Support Water-Allocation & Field Records:** Translate model outputs into actionable canal/micro-irrigation release depths and persist field assessments linked to registered farmers in MySQL (`crop_stress_db`).

---

## Live Demo, GitHub & Kaggle Reference

- **GitHub Repository:** https://github.com/ruthvik-08/SDC-project
- **Deployed Application (Render):** https://crop-stress-and-irrigation-priority.onrender.com/app/
- **Kaggle Training Notebook (Version 5):** https://www.kaggle.com/code/ruthvikpasupunuri/crop-stress-and-irrigation-priority-decision-suppo

Website ML metrics in [backend/model_evaluation_metrics.json](backend/model_evaluation_metrics.json) and saved `.pkl` weights in [models/saved_models/](models/saved_models/) are synchronized with [notebooks/krishijal_complete_pipeline.ipynb](notebooks/krishijal_complete_pipeline.ipynb) (Kaggle Version 5).

---

## Six Integrated Dashboard Modules

Every view in [frontend/index.html](frontend/index.html) shares a sticky navigation bar (with light/dark mode toggle) and quick-switch module dock across all 6 portals:

| # | Module | Route | Irrigation Officer Capability |
| :-: | :--- | :--- | :--- |
| 1 | **Geospatial Map** | `#/map` | Interactive Leaflet map with Satellite, Dark, and Light basemaps, toggleable State boundaries, 732-district risk layers (`Crop Stress`, `Irrigation Priority`, `Soil Wetness`), and live Random Forest drilldowns |
| 2 | **Predictor** | `#/predictor` | 14-feature control station with rotary dials, verified district baselines, preset scenarios, stress probabilities, water-deficit estimate, and MySQL logging |
| 3 | **Irrigation Priority** | `#/ranking` | Ranked 732-district urgency table sorted by priority index with Top 10 high-priority chart, state filter, category filter, pagination, and comma-separated district comparison |
| 4 | **ML Benchmarks** | `#/benchmarks` | Verified Kaggle Version 5 comparison across 3 classifiers and 3 regressors plus the 4×4 Random Forest confusion matrix |
| 5 | **Agro-Climatic Clusters** | `#/clusters` | K-Means (`k=4`) and interactive 2D PCA projection grouping all 732 districts into homogeneous irrigation strategy zones |
| 6 | **Farmer Records** | `#/farmers` | Normalized MySQL CRUD registry (`Create`, `Read`, `Update`, `Delete`) for field farmer profiles, inspection history, and one-click Predictor prefill |

---

## Technology Stack & Architecture

- **Frontend:** HTML5, CSS3, ES6 Vanilla JavaScript (`frontend/index.html`, `frontend/portal.css`, `frontend/portal.js`), Leaflet.js (`1.9.4`)
- **Backend API:** Python `3.11+`, FastAPI, Uvicorn (`backend/main.py`, `main.py` symlink, `run_local.py`), Pydantic
- **Machine Learning:** Scikit-Learn (`RandomForestClassifier`, `RandomForestRegressor`, `DecisionTreeClassifier`, `DecisionTreeRegressor`, `LogisticRegression`, `LinearRegression`, `PolynomialFeatures`, `KNeighborsClassifier`, `StandardScaler`, `KMeans`, `PCA`), Pandas, NumPy, Joblib
- **Database:** MySQL `8.0` via `mysql-connector-python` and `python-dotenv` (`database/crop_stress_db.sql` with 6 foreign-key-linked tables)
- **Verification & Deployment:** Python test suite (`tests/test_project.py`), Postman collection (`postman/KrishiJal_Postman_Collection.json`), Render config (`render.yaml`)

```text
Browser UI (6 Modules + Leaflet)  --[REST JSON]-->  FastAPI Backend (backend/main.py)
                                                       |-- Loads 7 .pkl models + Scaler
                                                       |-- Precomputes 732-district K-Means & PCA
                                                       |-- Reads krishijal_master_dataset.csv & GeoJSON
                                                       +-- Connects via .env --> MySQL 8.0 (crop_stress_db)
```

---

## Kaggle Version 5 Machine Learning Evaluation

Dataset pipeline in [notebooks/krishijal_complete_pipeline.ipynb](notebooks/krishijal_complete_pipeline.ipynb):
- Master dataset ([data/processed/krishijal_master_dataset.csv](data/processed/krishijal_master_dataset.csv)): **7,386 total rows × 72 columns** (`4,758` daily + `1,896` monthly + `732` district baselines) covering **10 crops** (`Barley`, `Cotton`, `Groundnut`, `Maize`, `Mustard`, `Pulses`, `Rice`, `Soybean`, `Sugarcane`, `Wheat`) and **4 growth stages**.
- Modeling subset: **6,654 daily/monthly observations**, stratified 80/20 split (**5,323 train / 1,331 test**) scaled with `StandardScaler` (`14` agronomic features).

### 1. Crop Stress Classification (4 Classes: Low, Moderate, High, Severe)

| Algorithm | Hyperparameters | Accuracy | Precision | Recall | F1-Score | Role |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **Random Forest Classifier** | `n_estimators=100, max_depth=12` (GridSearchCV cv=3) | **99.55%** | **99.56%** | **99.55%** | **99.55%** | **Primary Classifier** (`.pkl`) |
| **Decision Tree Classifier** | `max_depth=8` | 99.47% | 99.48% | 99.47% | 99.47% | Saved Comparison (`.pkl`) |
| **Logistic Regression** | `max_iter=1000` | 96.02% | 96.06% | 96.02% | 96.03% | Linear Baseline (`.pkl`) |

### 2. Irrigation Priority Index Regression (Continuous Score `0–100`)

| Algorithm | Hyperparameters | MAE | MSE | RMSE | R² Score | Role |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **Random Forest Regressor** | `n_estimators=100, max_depth=12` | **0.4538** | **0.9127** | **0.9554** | **0.9952** | **Primary Regressor** (`.pkl`) |
| **Decision Tree Regressor** | `max_depth=8` | 1.1975 | 4.0257 | 2.0064 | 0.9789 | Saved Comparison (`.pkl`) |
| **Linear Regression** | Default OLS | 4.8669 | 37.1909 | 6.0984 | 0.8055 | Linear Baseline (`.pkl`) |

At runtime, `backend/main.py` also fits `KNeighborsClassifier` (selectable in `/api/predict/crop-stress`), `PolynomialFeatures(degree=2)` regressors for deficit estimation, and `KMeans(k=4)` + `PCA(n_components=2)` across all **732 districts** (`86.86%` variance explained on 732 districts; `70.82%` in Kaggle v5's 160-district notebook evaluation).

### Verified Output Plots (Extracted from Kaggle Version 5)

| Confusion Matrix (RF) | Actual vs Predicted (RF Regressor) |
| :---: | :---: |
| ![Confusion Matrix](docs/figures/05_confusion_matrix_random_forest.png) | ![Regression Fit](docs/figures/06_actual_vs_predicted_priority.png) |

| Feature Correlation Heatmap | PCA 2D Agro-Climatic Clusters |
| :---: | :---: |
| ![Correlation Heatmap](docs/figures/03_feature_correlation_heatmap.png) | ![PCA Clusters](docs/figures/08_agro_climatic_pca_clusters.png) |

---

## Clean Project Structure

```text
SDC-project/
├── backend/
│   ├── main.py                           # FastAPI API server, ML inference & MySQL CRUD routes
│   ├── model_evaluation_metrics.json     # Kaggle Version 5 evaluation metrics & confusion matrix
│   ├── data -> ../data                   # Symlink for Uvicorn working directory safety
│   ├── frontend -> ../frontend
│   └── models -> ../models
├── data/
│   ├── build_portal_data.py              # Aggregates dataset into frontend/data/portal_data.json
│   └── processed/
│       └── krishijal_master_dataset.csv  # Unified 7,386-row × 72-col dataset
├── database/
│   └── crop_stress_db.sql                # Normalized 6-table MySQL schema
├── docs/
│   ├── KrishiJal_Complete_Project_Explanation.md  # Detailed academic walkthrough (13 sections + Viva Q&A)
│   └── figures/                          # 8 authentic PNG visualizations from Kaggle Version 5
├── frontend/
│   ├── index.html                        # 6-module Single Page Application
│   ├── portal.css                        # Responsive portal design system
│   ├── portal.js                         # Map, Predictor, Priority, Benchmarks, Clusters & CRUD logic
│   └── data/
│       ├── india_districts_simplified.geojson
│       ├── india_states_simplified.geojson
│       └── portal_data.json
├── models/
│   └── saved_models/
│       ├── crop_stress_classifier.pkl    # Tuned Random Forest Classifier
│       ├── irrigation_priority_regressor.pkl # Random Forest Regressor
│       ├── feature_scaler.pkl            # StandardScaler fitted on 5,323 train rows
│       ├── crop_stress_decision_tree.pkl
│       ├── crop_stress_logistic_regression.pkl
│       ├── irrigation_decision_tree.pkl
│       ├── irrigation_linear_regression.pkl
│       └── model_metadata.json
├── notebooks/
│   └── krishijal_complete_pipeline.ipynb # Synced Kaggle Version 5 notebook (35 cells + outputs)
├── postman/
│   └── KrishiJal_Postman_Collection.json # Updated Postman suite (ML + Analytics + MySQL CRUD)
├── tests/
│   └── test_project.py                   # 8-stage automated verification suite
├── main.py -> backend/main.py            # Root entry symlink for Render / Uvicorn
├── run_local.py                          # Local server launcher
├── render.yaml                           # Render deployment configuration
├── requirements.txt                      # Runtime backend & MySQL dependencies
├── requirements-notebook.txt             # Optional offline Jupyter plotting dependencies
├── .env.example                          # Template MySQL environment configuration
└── .gitignore                            # Protects .env, OS & Python/Jupyter caches
```

---

## MySQL Database Design & REST API Overview

`database/crop_stress_db.sql` defines **6 normalized tables** in `crop_stress_db` with foreign keys (`ON DELETE CASCADE`):
- `farmers`, `districts`, `crops`, `soil_info`, `irrigation_predictions`, `prediction_history`
- Database credentials are loaded from local `.env` via `python-dotenv` (never committed). ML, map, ranking, and clustering routes remain operational even when MySQL is detached (such as on free-tier cloud deployment without managed MySQL).

Key REST endpoints served by FastAPI (`backend/main.py`):
- **Health & Metadata:** `GET /`, `GET /health`, `GET /api/db/health`, `GET /docs`
- **ML Inference:** `POST /predict`, `POST /api/predict/crop-stress`, `POST /api/predict/irrigation-priority`
- **District Analytics & Benchmarks:** `GET /api/dataset/info`, `GET /api/district-profile`, `GET /api/districts`, `GET /api/districts/all`, `GET /api/coverage-report`, `GET /api/irrigation/priority`, `GET /api/clusters/regions`, `GET /api/models/evaluation`
- **MySQL CRUD:** `GET/POST /api/farmers`, `PUT/DELETE /api/farmers/{farmer_id}`, `GET /api/predictions/history`, `DELETE /api/predictions/{prediction_id}`

---

## KMIT SDC-I 40-Mark Evaluation Alignment

| Evaluation Component | Marks | Project Evidence |
| :--- | :---: | :--- |
| **Presentation** | 5 | Problem, objectives, architecture, Kaggle v5 figures, and beginner walkthrough ([Explanation Guide](docs/KrishiJal_Complete_Project_Explanation.md)) |
| **Code Execution** | 20 | Working FastAPI + 6-module SPA, sequential beginner-readable Python/JS, 7 loaded `.pkl` models, validated APIs & 8-stage test suite |
| **Database Design** | 5 | Normalized 6-table MySQL 8.0 schema with foreign keys and full CRUD operations (`/api/farmers`, `/api/predictions/history`) |
| **Stakeholder Usage** | 5 | End-to-end **Irrigation Officer** workflow: map stress monitoring, priority ranking, district comparison, indicator simulation, field records |
| **Project Innovation** | 5 | 732-district interactive geospatial Choropleth, 14-feature rotary predictor, runtime K-Means + 2D PCA zonation, dark/light theme |

---

## Quickstart (Local Mac / Linux / Windows)

```bash
# 1. Install dependencies
pip install -r requirements.txt

# 2. Initialize MySQL schema & create .env from .env.example
mysql -u root -p < database/crop_stress_db.sql
cp .env.example .env   # Fill in your MYSQL_PASSWORD locally

# 3. Start backend & portal
python3 run_local.py
```

Open **http://127.0.0.1:8000/app/** in your browser, or explore **http://127.0.0.1:8000/docs** for interactive Swagger API documentation.

Run all 8 automated verification stages:
```bash
python3 tests/test_project.py
```

---

## Documentation Index

- **[Complete Academic Explanation (14 Sections + Viva Q&A)](docs/KrishiJal_Complete_Project_Explanation.md)** — Beginner-friendly explanation written for KMIT SDC-I faculty evaluation.
- **[Deployment & Operations Guide](DEPLOYMENT.md)** — Local MySQL setup, Ngrok demo workflow, and Render cloud deployment.
- **[Postman Collection](postman/KrishiJal_Postman_Collection.json)** — Ready-to-import test collection for every REST API route.
