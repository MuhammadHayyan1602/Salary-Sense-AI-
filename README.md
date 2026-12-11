# SalarySense AI

![Python](https://img.shields.io/badge/Python-3.10%2B-blue)
![FastAPI](https://img.shields.io/badge/FastAPI-backend-009688)
![scikit-learn](https://img.shields.io/badge/scikit--learn-Random%20Forest-orange)

A salary prediction and analytics dashboard built with Python. You enter age, years of experience, gender,
education and job title, and the app estimates a yearly salary. It also shows an **80% prediction range**,
a **K-Means salary band** (Low, Medium, High or Top pay), charts of the data, and how well the model performs.

This project was made for the Machine Learning course (AI-3202, Lab 14, Complex Computing Activity) at
Dawood University of Engineering and Technology, Karachi.

<!-- Add a screenshot of the dashboard here, for example:
![Dashboard](docs/screenshots/predict.png)
-->

## Features

- **Salary estimate** for a profile, with an 80% range (not just one number)
- **Salary band** from K-Means clustering
- **Data insights** page: salary spread, salary by experience, education and job title, and a table of the cleaning steps
- **Model page**: comparison of four models, feature importance, a check of the 80% range, and a fairness check by gender
- **History page**: every prediction is saved in a local SQLite file
- **Input checks**: impossible profiles (for example age 22 with 15 years of experience) are rejected
- Python only. The dashboard is a single HTML file, so Node.js is **not** needed

## How it works

```
Training (train.py, runs once)
  raw CSV -> clean data -> compare models -> tune Random Forest -> K-Means bands -> save model

Web app (FastAPI, runs for every prediction)
  browser form -> check inputs -> Random Forest -> 80% range + K-Means band -> save to SQLite -> show result
```

1. **Cleaning:** missing salaries, duplicate rows, impossible salaries and inconsistent labels are fixed. Rare job titles are grouped as "Other".
2. **Pipeline:** missing values are filled, numbers are scaled and text is one-hot encoded, all inside one scikit-learn pipeline.
3. **Models:** Linear Regression, Decision Tree and Random Forest are compared. The Random Forest is tuned with GridSearchCV.
4. **80% range:** the percentage error of the model is measured with cross-validation on the training data. Its 10th and 90th percentiles give the range around each prediction.
5. **Salary band:** K-Means groups people by experience and salary. A prediction gets the band whose centre is nearest.

## Results

Scores come from a 20% test set (357 people) that the model never saw during training.

| Model | Average error | Typical error | People within 10% | R² (test) | 5-fold CV R² |
|---|---|---|---|---|---|
| Linear Regression | 15.7% | 12.3% | 42% | 0.814 | 0.841 ± 0.014 |
| Decision Tree (depth 8) | 15.5% | 11.4% | 48% | 0.804 | 0.828 ± 0.023 |
| Random Forest (default) | 9.4% | 6.0% | 67% | 0.906 | 0.900 ± 0.017 |
| **Random Forest (tuned, deployed)** | **10.5%** | **7.4%** | **64%** | **0.898** | **0.899 ± 0.009** |

- **Average error** is the difference between prediction and real salary as a share of the real salary, averaged over all test people.
- **Typical error** is the same for the middle person.
- **People within 10%** is the share of people whose prediction was within 10% of their real salary.
- The tuned forest is not clearly better than the default one. The gap is smaller than the spread between cross-validation folds.
- The 80% range is about -18.6% to +15.3% around the prediction. On the test set the real salary fell inside it for 83.8% of people.
- Most important inputs (permutation importance): experience 56%, job title 21%, age 14%, education 8%, gender 1%.

Your own numbers may differ slightly if you use other library versions.

| | |
|---|---|
| ![Model comparison](outputs/figures/06_model_comparison.png) | ![Actual vs predicted](outputs/figures/07_actual_vs_predicted.png) |
| ![Feature importance](outputs/figures/09_feature_importance.png) | ![K-Means bands](outputs/figures/11_kmeans_clusters.png) |

## How to run

You need **Python 3.10 or newer** and an internet connection for the first install. Training takes about one minute and no GPU is needed.
Check Python first by typing `python --version` in a terminal.

### Step 1: Get the project

```bash
git clone https://github.com/MuhammadHayyan1602/Salary-Sense-AI-.git
cd Salary-Sense-AI-
```

Or download the ZIP from GitHub (Code button, then Download ZIP) and extract it.

### Step 2: Open a terminal inside the project folder

- **Windows:** open the project folder (`Salary-Sense-AI-`) in File Explorer, click the address bar at the top, type `cmd` and press Enter.
- **Mac / Linux:** open a terminal and use `cd Salary-Sense-AI-`.

The folder you are in must contain `train.py` and `requirements.txt`. If it does not, you are one folder too high or too low.

### Step 3: Start the app

**Windows, easiest way:** double-click **`run.bat`**. It runs every command below for you.

**Windows, manual way.** Type these commands one by one and wait for each to finish:

| # | Command | What it does | You should see |
|---|---|---|---|
| 1 | `python -m venv venv` | Creates a virtual environment | Nothing, it just returns to the prompt |
| 2 | `venv\Scripts\python.exe -m pip install -r requirements.txt` | Installs the packages (1 to 3 minutes) | `Successfully installed ...` |
| 3 | `venv\Scripts\python.exe train.py` | Cleans the data and trains the model (about 1 minute) | `DONE. Model: ...` at the end |
| 4 | `venv\Scripts\python.exe -m uvicorn app.main:app` | Starts the web server | `Application startup complete.` and `Uvicorn running on http://127.0.0.1:8000` |

**Mac / Linux:**

```bash
python3 -m venv venv
venv/bin/python -m pip install -r requirements.txt
venv/bin/python train.py
venv/bin/python -m uvicorn app.main:app
```

Always write `python -m pip` (not just `pip`), so the packages go into the virtual environment.

### Step 4: Open the dashboard

Open **http://localhost:8000** in your browser. Interactive API docs are at http://localhost:8000/docs.

**The page can take a few seconds to appear. This is normal.**

- The server needs a few seconds to load the model. Open the page only after the terminal shows `Application startup complete.`
- `run.bat` opens the browser by itself after about 4 seconds. If the browser says **"This site can't be reached"**, the server is still starting. Wait 5 to 10 seconds and press **F5** to refresh.
- On the **first run**, training happens before the server starts, so nothing opens for 2 to 5 minutes. Watch the terminal and wait for `Application startup complete.`
- The header first says "Connecting to the model..." and then changes to **"Model ready, R² 0.90"**. When you see this, the app is ready.
- The charts and the page work without internet. Only the font is loaded online, and a normal system font is used when you are offline.

Keep the terminal window **open** while you use the app. Press `Ctrl + C` in it to stop the server.

### Next time you run it

The packages are installed and the model is trained, so you only start the server:

- **Windows:** double-click `run.bat` (it starts in a few seconds), or open a terminal in the folder and run `venv\Scripts\python.exe -m uvicorn app.main:app`
- **Mac / Linux:** `venv/bin/python -m uvicorn app.main:app`

Training runs again only if the `models` folder is missing. The trained model is not stored in the repository, because `train.py` creates it.

## API

| Method | Endpoint | What it does |
|---|---|---|
| GET | `/api/health` | Shows whether the model is loaded |
| GET | `/api/options` | Values the model knows (genders, education levels, job titles, age and experience range) |
| POST | `/api/predict` | Returns salary, 80% range and salary band, and saves the prediction |
| GET | `/api/history` | Latest predictions |
| DELETE | `/api/history` | Clears the history |
| GET | `/api/analytics` | Data behind the Data insights charts |
| GET | `/api/model` | Model comparison, importance, range check and fairness table |

Example request:

```bash
curl -X POST http://localhost:8000/api/predict \
  -H "Content-Type: application/json" \
  -d '{"age": 30, "experience": 5, "gender": "Female", "education": "Bachelor'"'"'s", "job_title": "Software Engineer"}'
```

Example response (values can differ slightly):

```json
{
  "id": "a1b2c3d4e5",
  "predicted_salary": 104137,
  "lower": 84778,
  "upper": 120049,
  "band": "Medium pay",
  "interval_level": 0.8,
  "model_r2": 0.8984,
  "model_mae": 10914.0,
  "model_error_pct": 10.5,
  "currency": "USD"
}
```

Invalid inputs return HTTP 422 with a message, for example when experience is larger than age minus 14.

## Project structure

```
Salary-Sense-AI-/
├── run.bat                  one-click start for Windows
├── train.py                 data cleaning, model comparison, tuning, K-Means, saves model and figures
├── report_writer.py         fills docs/REPORT_DRAFT.md with the numbers from the latest training run
├── requirements.txt
├── app/
│   ├── main.py              FastAPI application and SQLite history
│   └── static/index.html    the dashboard (HTML, CSS and JavaScript in one file)
├── data/Salary_Data.csv     dataset
├── tests/test_app.py        15 API tests
├── outputs/                 figures and CSV tables created by train.py
├── docs/REPORT_DRAFT.md     project report draft
└── models/                  created by train.py (not in git)
```

## Machine learning concepts used

| Lab | Concept | Where |
|---|---|---|
| 1 | Data preprocessing: cleaning, imputation, encoding, scaling, 80/20 split | `train.py` |
| 2 | Linear Regression (baseline) | `train.py` |
| 4 | Decision Tree (regression version) | `train.py` |
| 5 | Random Forest (regression version, deployed model) | `train.py`, `app/main.py` |
| 10 | K-Means clustering (elbow and silhouette) | `train.py` |
| CLO-2 | GridSearchCV, 5-fold cross-validation, prediction range | `train.py` |

## Dataset

The file `data/Salary_Data.csv` has 6,704 rows and six columns: Age, Gender, Education Level, Job Title,
Years of Experience and Salary. It is of Kaggle origin and appears to be a copy of the first columns of the Kaggle dataset
*Salary by Job Title and Country*. Before you reuse or redistribute the data, open the original Kaggle page and check its
licence, how the data was collected and which currency it uses.

- The file has **no currency column**. This project treats salaries as US dollars, which is an assumption.
- The file has **no country or company column**.
- Cleaning reduces the data to **1,783 unique rows**: 5 rows without salary, 4,912 duplicates and 4 salaries below 10,000 were removed,
  the 7 spellings of education were merged into 4 levels, and 192 job titles were reduced to 59 (rare ones became "Other").

To train on your own data, replace `data/Salary_Data.csv` with a file that has the same six columns, delete the `models` folder and run
`train.py` again. Job titles, dropdown values and salary bands are built from the data automatically.

## Limitations and ethics

- Only 1,783 unique people are left after cleaning, and rare job titles are grouped.
- Because there is no country or company column, the model cannot tell markets apart. It is **not** a salary tool for a specific country such as Pakistan.
- Age and experience grow together, so their separate effects cannot be told apart.
- Even people with the same profile have different salaries in the data (on average about $10,900 apart), so some error cannot be removed.
- The 80% range assumes that future errors look like past errors.
- Gender is an input. The model gives it very little weight (about 1%), and the test error is about -1.3% for women and +1.0% for men, but a model
  trained on past salaries can repeat past unfairness. Do not use it as the only basis for a pay decision. The result is an estimate, not a job offer.

## Tests

```bash
venv\Scripts\python.exe -m pytest -q
```

The tests need a trained model, so run `train.py` first. They cover the API, input checks, saved history and the model results.

## Troubleshooting

- **`run.bat` closes at once:** open a command prompt in the project folder (type `cmd` in the address bar of the folder) and run `run.bat` there to see the error.
- **`No module named ...`:** the packages were installed outside the virtual environment. Always use `venv\Scripts\python.exe -m pip install -r requirements.txt`.
- **Browser says "This site can't be reached":** the server is still starting or the terminal was closed. Check that the terminal shows `Application startup complete.`, wait a few seconds and refresh.
- **Dashboard says "Model not ready":** run `train.py`, then restart the server.
- **Port 8000 is busy:** start the server with `--port 8001` and open that port instead.

## Group members

| Name | Roll number |
|---|---|
| Muhammad Hayyan | 24F-AI-048 |
| Zain Ali | 24F-AI-010 |
| Syed Umer Ahmed | 24F-AI-014 |
| Hassan Zahid | 24F-AI-045 |

Department of AI, Dawood University of Engineering and Technology, Karachi  
Instructor: Engr. Hamza Farooqui
