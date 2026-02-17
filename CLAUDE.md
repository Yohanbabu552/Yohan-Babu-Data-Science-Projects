# CLAUDE.md

## Repository Overview

This is a **Data Science and Machine Learning portfolio** containing 32 Jupyter notebooks. The projects span classical ML algorithms, deep learning, unsupervised learning, exploratory data analysis, and AI-powered applications. All notebooks are designed for **Google Colab** and use inline `!pip install` commands for dependency management.

## Repository Structure

```
/ (flat — all notebooks at root level)
├── CLAUDE.md
└── *.ipynb (32 Jupyter notebooks)
```

There are no subdirectories, standalone Python scripts, configuration files, or formal test suites. All code lives inside notebooks.

## Key Dependencies

| Library | Version (where pinned) | Purpose |
|---|---|---|
| tensorflow | 2.17.1 | Deep learning (ANN, CNN, LSTM) |
| keras | (bundled with TF) | High-level neural network API |
| scikit-learn | latest | Classical ML algorithms, preprocessing, metrics |
| pandas | latest | Data manipulation |
| numpy | latest | Numerical computing |
| matplotlib | latest | Visualization |
| seaborn | latest | Statistical visualization |
| google-generativeai | 0.8.4 | Gemini API for AI-powered apps |
| streamlit | 1.42.0 | Interactive web app deployment |
| pyngrok | 7.2.3 | Tunneling for Colab-hosted Streamlit apps |
| h5py | latest | HDF5 model serialization |

There is **no `requirements.txt`** or `pyproject.toml`. Dependencies are installed per-notebook via `!pip install` cells.

## Notebook Categories

### Machine Learning Algorithms
- `LinearRegression.ipynb` — Linear regression
- `Logistics_Regression10.ipynb` — Logistic regression
- `DT.ipynb` — Decision Tree classifier
- `KNN.ipynb` — K-Nearest Neighbors classifier
- `NB.ipynb` — Naive Bayes classifier
- `SVM.ipynb` — Support Vector Machine classifier
- `Random_Forest.ipynb` — Random Forest ensemble

### Deep Learning & Neural Networks
- `ANN.ipynb` — Artificial Neural Network (customer churn prediction, ~10K samples, early stopping, model serialization to `ann_model.pkl`)
- `CNN.ipynb` — Convolutional Neural Network (CIFAR-10 image classification, ~71% test accuracy)
- `LSTM_model_h5.ipynb` — LSTM network (model saved as `.h5`)

### Unsupervised Learning & Clustering
- `K_means.ipynb` — K-Means clustering
- `DBSCAN.ipynb` — DBSCAN density-based clustering

### Dimensionality Reduction
- `PCA_WINE.ipynb` — Principal Component Analysis on the Wine dataset

### Association Rule Mining
- `Association_Apriori.ipynb` — Apriori algorithm for market basket analysis

### Exploratory Data Analysis (EDA)
- `DataScienceEDA.ipynb` — General EDA techniques
- `EDA3.ipynb` — EDA example
- `Online_RetailEDA.ipynb` — Online retail dataset EDA
- `Data_Analysis.ipynb` — General data analysis
- `Task_2_Advanced_EDA.ipynb` — Advanced EDA techniques
- `Task_3_Advanced_EDA.ipynb` — Advanced EDA techniques

### Data Analysis Projects & Case Studies
- `Task_1_Analysis_on_ML_Test_Scores.ipynb` — ML test score analysis
- `Task_2_Diminos_Case_Study.ipynb` — Business case study

### AI-Powered Applications
- `Simple_Chatbot.ipynb` — Basic chatbot
- `AI_Code_Reviewer.ipynb` — Streamlit app using Google Gemini for code review (generates `app3.py` via `%%writefile`)
- `AI_Conversational_Data_Science_Tutor.ipynb` — Interactive data science tutor
- `AI_Powered_Travel_Planner.ipynb` — Travel planning with generative AI
- `AI_Powered_Movie_Subtitles_Search.ipynb` — Movie subtitle search
- `Text_to_image.ipynb` — Text-to-image generation

### Computer Vision
- `License Plate Recognition.ipynb` — License plate detection and recognition

### Recommendation Systems
- `Recommendation_System.ipynb` — Recommendation engine

### Python Fundamentals
- `Basic_Python_Programs.ipynb` — Introductory Python
- `Advanced_python_programs.ipynb` — Advanced Python programming

## Common Data Pipeline Pattern

Most ML notebooks follow this workflow:

```
1. Import libraries & install dependencies (!pip install)
2. Load data (CSV, sklearn built-in datasets, or image datasets)
3. Explore & preprocess (EDA, handle missing values, encode categoricals)
4. Feature scaling (StandardScaler) and encoding (LabelEncoder)
5. Train/test split (typically 80/20)
6. Model training
7. Evaluation (accuracy_score, confusion_matrix, classification_report)
8. Visualization (matplotlib/seaborn plots)
```

## Development Environment

- **Primary environment:** Google Colab (notebooks reference `/content/` paths and use `!pip install`)
- **Python versions:** 3.10 and 3.11
- **No local setup files:** No Makefile, Dockerfile, or virtualenv configuration

### Running Locally

To run a notebook locally instead of Colab:
1. Install Python 3.10+
2. Install dependencies listed in the notebook's `!pip install` cells
3. Replace any `/content/` file paths with local equivalents
4. Replace `google.colab` imports (e.g., `files.upload()`) with local file I/O

## Testing

There is **no formal testing framework** (no pytest, unittest, or test files). Model evaluation happens inline within notebooks using scikit-learn metrics and visual inspection of plots.

## CI/CD

There is **no CI/CD pipeline** configured. No GitHub Actions, GitLab CI, or other automation.

## Data

Datasets are **not stored in the repository**. They are either:
- Downloaded at runtime from external URLs (e.g., CIFAR-10)
- Loaded from scikit-learn built-in datasets (Iris, Wine)
- Uploaded interactively in Colab (CSV files like `Churn_Modelling.csv`, `Online_Retail.csv`)

## Conventions for AI Assistants

### When modifying notebooks
- Preserve the sequential cell execution order — each cell may depend on prior cells.
- Keep `!pip install` cells at the top of the notebook.
- Maintain markdown documentation cells that explain each step.
- Use the same library versions already present in the notebook to avoid compatibility issues.

### When adding new notebooks
- Follow the flat directory structure (place at root level).
- Include a markdown cell at the top describing the notebook's purpose.
- Include `!pip install` cells for any dependencies not in the standard Colab environment.
- Follow the established data pipeline pattern (load, explore, preprocess, train, evaluate, visualize).

### When adding scripts or configuration
- If extracting reusable code from notebooks, place `.py` files at the root level (consistent with existing structure).
- If creating a `requirements.txt`, consolidate all `!pip install` commands from across notebooks.

### Code style
- No linter or formatter is configured. Notebooks use standard Python conventions.
- Variable naming is descriptive (e.g., `X_train`, `y_test`, `classifier`, `accuracy`).
- Inline comments are used sparingly; markdown cells provide explanations.

### Sensitive data
- Some AI-powered notebooks reference **API keys** (e.g., Google Generative AI). Never commit API keys. Use environment variables or Colab secrets.

## Notable Implementation Details

- **ANN.ipynb** uses `EarlyStopping` callback and serializes the trained model with `pickle` to `ann_model.pkl`.
- **CNN.ipynb** uses `tensorflow.keras` with Conv2D + MaxPooling2D layers on CIFAR-10 (32x32 RGB images, 10 classes).
- **AI_Code_Reviewer.ipynb** generates a standalone `app3.py` Streamlit app using `%%writefile` magic, then runs it with `streamlit run` and exposes it via `localtunnel`.
- **License Plate Recognition.ipynb** is a large (~2.1 MB) computer vision project.
- **Large notebooks** (>1 MB): `License Plate Recognition.ipynb`, `AI_Powered_Movie_Subtitles_Search.ipynb`, `Text_to_image.ipynb`, `Online_RetailEDA.ipynb`.
