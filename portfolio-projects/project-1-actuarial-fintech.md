# Project: RiskForge -- Open-Source Insurance Pricing API with Explainable ML

---

## Vision & Pitch

**Tagline:** Open-source insurance pricing engine with dual-model explainability.

**One-liner:** A production-grade REST API that prices insurance policies using both a classical actuarial GLM and a machine learning model, then explains exactly why each factor pushed the premium up or down.

Insurance pricing sits on a fault line. For 30+ years, actuaries have used Generalized Linear Models (GLMs) -- interpretable, regulatory-approved, mathematically elegant. Then machine learning arrived: gradient-boosted models outperform GLMs on predictive accuracy, but they're black boxes that regulators and policyholders can't audit.

The industry doesn't need to pick a side. It needs both -- and it needs to explain the difference.

RiskForge runs the same policyholder data through both a classical GLM and a modern ML model, returns premium quotes from each, and provides human-readable explanations of every pricing factor. At a glance a reviewer can see: the GLM charges this much because of these factors; the ML model charges that much because of those factors; here's where they agree, here's where they diverge, and here's why.

European regulators (Solvency II) and US state insurance departments increasingly demand model transparency. RiskForge demonstrates a concrete approach to delivering it.

**Open-source framing:** Position as a reference implementation for transparent insurance pricing. This gives it a life beyond the portfolio -- it becomes a community resource, not just a demo project.

---

## Why This Project Is Ambitious & Unique

### It's Not Another CRUD App

Most developer portfolios showcase CRUD applications with a framework du jour. RiskForge combines three things that almost never appear together in a single project:

1. **Deep actuarial domain expertise.** Frequency-severity modeling, GLMs with multiplicative tariff structures, rate relativities, pure and loaded premiums, loss ratio analysis, credibility theory. This is actual actuarial pricing, not "ML with insurance data."

2. **Modern ML engineering.** LightGBM, SHAP explainability, model versioning with DVC, CI/CD-triggered retraining pipelines. The tools that production data science teams actually use.

3. **Production-grade software engineering.** A deployed API with rate limiting, request validation, auto-generated documentation, Docker containerization, health checks, and prediction logging. Not a Jupyter notebook -- a system.

### It Addresses a Real Industry Debate

The GLM-vs-ML tension is THE defining conversation in actuarial pricing departments worldwide. Every insurer is grappling with it. By building both and bridging them with explainability, RiskForge demonstrates professional maturity -- it shows understanding of why actuaries use GLMs (not just "because that's what we learned"), why ML models outperform them, and why the industry needs a path that includes both.

### It Has a Genuine Audience

This isn't a toy. Framed as an open-source reference implementation, RiskForge has potential utility for:
- Actuarial students learning pricing
- InsurTech startups prototyping pricing engines
- Regulators evaluating model transparency approaches
- Companies comparing GLM and ML approaches on their own data

---

## Prerequisites & Skills You'll Build

### What You Should Know Going In

| Skill Area | Minimum Level | Where You Have It |
|-----------|---------------|-------------------|
| Python (intermediate) | Comfortable with classes, decorators, async | Dev-ops knowledge base, personal projects |
| Statistics fundamentals | Regression, distributions, hypothesis testing | Actuarial exam preparation |
| SQL basics | SELECT, JOIN, GROUP BY, INSERT | Database chapters of the knowledge base |
| Git & GitHub | Branching, PRs, basic CI concepts | Git foundations chapters |
| Docker basics | Dockerfile, docker-compose, volumes | Container chapters |
| REST API concepts | HTTP methods, status codes, JSON | Web development chapters |

### What You'll Build During This Project

| Skill | How RiskForge Develops It |
|-------|--------------------------|
| **GLM implementation** | Build Poisson + Gamma GLMs from statsmodels, interpret coefficients, validate against published benchmarks |
| **ML model training & tuning** | Train LightGBM, handle categorical features natively, evaluate with actuarial metrics |
| **Explainable AI** | Implement SHAP (TreeSHAP for LightGBM, coefficient decomposition for GLM), generate waterfall plots |
| **API design** | Design RESTful endpoints with versioning, request validation (Pydantic), auto-generated docs |
| **MLOps** | Version model artifacts with DVC, build CI/CD pipelines that retrain and deploy models |
| **Production engineering** | Rate limiting, health checks, prediction logging, Docker deployment, monitoring |
| **Frontend data visualization** | React components for SHAP waterfalls, premium comparison charts, live simulation views |
| **Actuarial pricing** | Frequency-severity split, pure premium, loaded premium, rate relativities, loss ratio analysis |
| **Technical writing** | Methodology documentation that explains actuarial pricing to a technical audience |

---

## Technology Stack (with justification)

| Layer | Technology | Why This Choice |
|-------|-----------|-----------------|
| **Classical Model** | statsmodels GLM | Poisson for claim frequency, Gamma for claim severity. statsmodels provides coefficient tables, deviance residuals, and diagnostic plots out of the box. This is the actuarial industry standard. |
| **ML Model** | LightGBM | Faster training than XGBoost. Native categorical feature support -- critical for insurance data (vehicle type, region, driver class are all categorical). Avoids the one-hot encoding explosion that plagues insurance datasets with XGBoost. |
| **Explainability** | SHAP (TreeSHAP) + GLM coefficient decomposition | TreeSHAP is fast and exact for tree-based models. GLM coefficients are inherently interpretable. Together they provide per-prediction waterfall explanations for both models. |
| **API Framework** | FastAPI + Pydantic v2 | Automatic request validation, auto-generated OpenAPI/Swagger documentation, versioned route support, native WebSocket support for the simulation mode. High performance with async. |
| **Model Versioning** | DVC | Git-native model artifact versioning. Far less operational overhead than running an MLflow tracking server. Model artifacts version alongside code -- no separate infrastructure to maintain. |
| **Database** | PostgreSQL | Prediction logs, policy data, model metadata. One database, no unnecessary dependencies. PostgreSQL handles everything at this scale. |
| **Frontend** | React (minimal) + Recharts | Simple input form, side-by-side premium comparison, SHAP waterfall charts, live simulation view. Supplementary to the API, not the main product. |
| **Rate Limiting** | slowapi (token-bucket) | Simple and effective. Demonstrates awareness of API operational concerns without over-engineering. |
| **Infrastructure** | Docker + GitHub Actions + Fly.io | CI pipeline: lint -> test -> train model -> build container -> deploy. Fly.io provides deploy-and-forget simplicity -- the engineering story is about the application, not cloud configuration. |
| **Documentation** | FastAPI auto-docs (Swagger) + MkDocs | Swagger for API reference. MkDocs for the actuarial methodology writeup -- this is where the domain expertise shines in written form. |
| **Testing** | pytest | Model validation against published actuarial benchmarks. API endpoint tests. Integration tests for the full prediction pipeline. |

### Key Stack Decisions Explained

**LightGBM over XGBoost:** Insurance data is heavily categorical. LightGBM handles categoricals natively, avoiding the one-hot encoding bloat that can turn 10 features into 200+ sparse columns. This is a practical decision, not a preference -- it directly impacts model quality and training speed.

**DVC over MLflow:** MLflow is powerful but heavy for a solo project. It requires a tracking server, a backend store, an artifact store. DVC is git-native: `dvc push` and `dvc pull` handle everything. Model artifacts version alongside code with zero additional infrastructure.

**PostgreSQL only (no Redis, no TimescaleDB):** Every additional dependency is operational overhead. PostgreSQL handles prediction logging, policy storage, and model metadata at this scale. Redis can be added later for caching if needed -- premature optimization is premature.

**Fly.io over AWS/GCP free tier:** AWS and GCP free tiers are configuration mazes. Fly.io takes a Dockerfile and deploys it. The project's engineering story is about the pricing engine, not YAML configuration for cloud services.

---

## Architecture Overview

### Design Philosophy

**API-first monolith with offline model pipeline.**

Two distinct phases, cleanly separated:
1. **Offline: Model Training Pipeline** -- Train models, version artifacts, validate performance. Triggered by CI or manually.
2. **Online: Serving API** -- Load serialized models, accept requests, return predictions + explanations. No real-time retraining.

This separation mirrors how real production ML systems work and is a strong signal to engineering-minded interviewers.

### System Architecture Diagram

```
+=========================================================================+
|                     MODEL TRAINING PIPELINE (Offline)                    |
|                                                                         |
|   +-------------------+                                                 |
|   |  freMTPL2 Dataset |                                                 |
|   |  (French Motor    |                                                 |
|   |   TPL Insurance)  |                                                 |
|   +---------+---------+                                                 |
|             |                                                           |
|             v                                                           |
|   +---------+---------+                                                 |
|   | Feature Engineer  |  <-- Preprocessing, categorical encoding,       |
|   | Pipeline          |      exposure handling, train/test split        |
|   +---------+---------+                                                 |
|             |                                                           |
|        +----+----+                                                      |
|        |         |                                                      |
|        v         v                                                      |
|   +----+----+ +--+-------+                                              |
|   | Poisson | | LightGBM |                                              |
|   | + Gamma | | (freq +  |                                              |
|   | GLM     | |  sev)    |                                              |
|   +----+----+ +--+-------+                                              |
|        |         |                                                      |
|        v         v                                                      |
|   +----+---------+----+                                                 |
|   | Model Artifacts   |  <-- Serialized models, feature configs,        |
|   | (versioned: DVC)  |      SHAP background data, performance metrics  |
|   +---------+---------+                                                 |
|             |                                                           |
+=========================================================================+
              |
              | (artifacts loaded at API startup)
              v
+=========================================================================+
|                     SERVING APPLICATION (Online)                        |
|                                                                         |
|   +---------------------------------------------------------------+     |
|   |                      FastAPI Application                      |     |
|   |                                                               |     |
|   |   POST /v1/quote    --> Premium from both models              |     |
|   |   POST /v1/explain  --> SHAP + coefficient breakdown          |     |
|   |   POST /v1/compare  --> Side-by-side GLM vs ML analysis       |     |
|   |   GET  /v1/model-info --> Active model versions + metrics     |     |
|   |   GET  /health       --> Health check                         |     |
|   |   WS   /v1/simulate  --> Live pricing stream (demo mode)      |     |
|   |                                                               |     |
|   +-----+---------------------------+-----------------------------+     |
|         |                           |                                   |
|         v                           v                                   |
|   +-----+----------+    +----------+----------+                         |
|   | PostgreSQL     |    | React Dashboard     |                         |
|   | - Predictions  |    | - Quote form        |                         |
|   | - Analytics    |    | - Waterfall charts  |                         |
|   | - Model meta   |    | - Premium compare   |                         |
|   +----------------+    | - Simulation view   |                         |
|                         +---------------------+                         |
+=========================================================================+
```

### API Endpoint Detail

```
Endpoints:

  POST /v1/quote
    Input:  { driver_age, vehicle_power, vehicle_age, region, ... }
    Output: { glm_premium, ml_premium, pure_premium, loaded_premium,
              frequency_estimate, severity_estimate }

  POST /v1/explain
    Input:  { driver_age, vehicle_power, vehicle_age, region, ... }
    Output: { glm_explanation: { coefficients, rate_relativities },
              ml_explanation: { shap_values, feature_importance },
              waterfall_data: [...] }

  POST /v1/compare
    Input:  { driver_age, vehicle_power, vehicle_age, region, ... }
    Output: { glm: { premium, factors }, ml: { premium, factors },
              divergence_analysis: { where_models_agree, where_they_differ } }

  GET /v1/model-info
    Output: { glm_version, ml_version, training_date,
              performance_metrics: { deviance, gini, loss_ratio } }

  WS /v1/simulate
    Stream: Synthetic policies priced in real-time, pushing premium
            distributions and model divergence metrics to the dashboard
```

### Data Flow: How a Quote Request Works

```
  Client Request
       |
       v
  +----+----------+
  | Pydantic      |  Validate input, enforce types, reject bad requests
  | Validation    |
  +----+----------+
       |
       +----------+-----------+
       |                      |
       v                      v
  +----+-----+          +----+------+
  | GLM      |          | LightGBM  |
  | Predict  |          | Predict   |
  | freq+sev |          | freq+sev  |
  +----+-----+          +----+------+
       |                      |
       v                      v
  +----+-----+          +----+------+
  | Coeff    |          | TreeSHAP  |
  | Decomp   |          | Values    |
  +----+-----+          +----+------+
       |                      |
       +----------+-----------+
                  |
                  v
       +----------+----------+
       | Response Builder    |
       | - Combined premiums |
       | - Explanations      |
       | - Comparison data   |
       +----------+----------+
                  |
                  v
       +----------+----------+
       | PostgreSQL Logger   |  Log prediction for analytics
       +----------+----------+
                  |
                  v
          JSON Response
```

### Hybrid Enhancement: Live Simulation Mode

Borrowed from the CatPulse concept -- a real-time pricing simulation where synthetic policy applications stream through the system and live metrics push to the dashboard via WebSocket.

```
  +-------------------+       +------------------+       +------------------+
  | Synthetic Policy  | ----> | Pricing Engine   | ----> | WebSocket Push   |
  | Generator         |       | (GLM + LightGBM) |       | to Dashboard     |
  | (100 policies/s)  |       |                  |       |                  |
  +-------------------+       +------------------+       +------------------+
                                                                |
                                                                v
                                                   +------------+-----------+
                                                   | Dashboard Simulation   |
                                                   | - Premium distribution |
                                                   | - GLM vs ML divergence |
                                                   | - Risk profile heatmap |
                                                   +------------------------+
```

This turns a static API demo into a living, breathing system. "Here are 100 policies being priced per second. Watch the premium distribution shift. Watch how the GLM and ML models diverge for different risk profiles."

---

## Implementation Roadmap

### Phase 1: Foundation (Weeks 1-2)

**Goal:** Working actuarial models trained on real data, validated against published benchmarks.

#### Week 1: Data & Exploration

| Deliverable | Details |
|-------------|---------|
| Project scaffold | Repository structure, pyproject.toml, Makefile, Docker scaffold, .github/workflows stub |
| Dataset loader | Script to download and preprocess freMTPL2 (French motor third-party liability). Handle exposure normalization, categorical encoding, train/test split |
| Exploratory analysis | Exposure distributions, claim frequency and severity by risk factor (age, region, vehicle power). Jupyter notebook for exploration only -- all production code goes in `src/` |
| Data pipeline | Reproducible feature engineering pipeline in `src/riskforge/data/` |

#### Week 2: Classical Actuarial Model

| Deliverable | Details |
|-------------|---------|
| Poisson GLM (frequency) | Train on freMTPL2. Log-link, offset by exposure. Extract coefficients and rate relativities |
| Gamma GLM (severity) | Train on claims data. Log-link. Extract coefficients |
| Pure premium calculation | Frequency x Severity = pure premium. Verify against published freMTPL2 benchmarks |
| Model diagnostics | Deviance residuals, QQ plots, lift charts. Actuarial model validation, not just generic ML metrics |
| Validation report | Compare results against published actuarial papers using freMTPL2. Document any deviations |

**Phase 1 Exit Criteria:**
- GLM produces reasonable rate relativities (e.g., young drivers have higher frequency multiplier)
- Pure premium calculation matches expected ranges from published benchmarks
- All code in `src/riskforge/models/glm.py` with tests in `tests/test_glm.py`

### Phase 2: Core Features (Weeks 3-5)

**Goal:** Dual-model system with explainability, wrapped in a production API.

#### Week 3: ML Model & Explainability

| Deliverable | Details |
|-------------|---------|
| LightGBM frequency model | Train on same features as GLM. Use native categorical support -- no one-hot encoding |
| LightGBM severity model | Train on claims data. Compare performance vs Gamma GLM |
| SHAP integration | TreeSHAP for per-prediction explanations. Global feature importance. Generate waterfall plot data as JSON |
| GLM coefficient decomposition | Break down GLM premium into factor contributions for any given input. Mirror the SHAP waterfall format |
| Comparison engine | Side-by-side GLM vs ML for any policyholder: where models agree, where they diverge, and by how much |
| DVC setup | Initialize DVC, track model artifacts. Create at least 2 model versions (e.g., with/without a feature) |

#### Week 4: API Development

| Deliverable | Details |
|-------------|---------|
| FastAPI application | Application factory pattern. CORS, exception handlers, lifespan events for model loading |
| `POST /v1/quote` | Accept policyholder attributes, return GLM premium, ML premium, pure premium, loaded premium |
| `POST /v1/explain` | Return SHAP values + GLM coefficients for a given policyholder. Waterfall chart data in JSON |
| `POST /v1/compare` | Side-by-side analysis with divergence metrics |
| `GET /v1/model-info` | Active model versions, training date, performance metrics |
| `GET /health` | Health check with dependency status |
| Pydantic schemas | Request/response validation with clear error messages. All policyholder attributes typed and documented |
| Rate limiting | slowapi with token-bucket. Configurable limits per API key |
| Prediction logging | Every quote request logged to PostgreSQL: input, output, model version, timestamp |

#### Week 5: Infrastructure & CI/CD

| Deliverable | Details |
|-------------|---------|
| Dockerfile | Multi-stage build. Production image with only runtime dependencies |
| docker-compose.yml | App + PostgreSQL. Environment variable configuration |
| GitHub Actions CI | Pipeline: lint (ruff) -> test (pytest) -> train models -> build container -> deploy |
| Fly.io deployment | Deploy containerized application. Configure PostgreSQL addon |
| Environment config | Settings management via pydantic-settings. Secrets via environment variables |
| Integration tests | End-to-end tests: send request -> verify response shape and values -> check prediction log |

**Phase 2 Exit Criteria:**
- API is deployed and accepting requests at a public URL
- All five endpoints return correct responses
- CI/CD pipeline runs green on push to main
- At least 2 versioned model artifacts tracked by DVC
- Rate limiting functional
- Prediction logging writing to PostgreSQL

### Phase 3: Production & Polish (Weeks 6-8)

**Goal:** Frontend dashboard, simulation mode, documentation, and final hardening.

#### Week 6: Frontend Dashboard

| Deliverable | Details |
|-------------|---------|
| React project scaffold | Create-react-app or Vite. Configure API proxy for development |
| Quote form component | Input fields for all policyholder attributes: driver age, vehicle power, vehicle age, region, bonus-malus, density |
| Premium comparison view | Side-by-side display: GLM premium vs ML premium with percentage difference |
| SHAP waterfall chart | Recharts-based waterfall visualization showing factor contributions for both models |
| Responsive layout | Clean, professional design. This is a portfolio piece -- it needs to look good |

#### Week 7: Simulation Mode & Documentation

| Deliverable | Details |
|-------------|---------|
| Synthetic policy generator | Configurable generator that produces realistic policyholder profiles sampling from the freMTPL2 distribution |
| WebSocket `/v1/simulate` | Stream pricing results to connected clients. Configurable throughput (policies per second) |
| Simulation dashboard view | Live premium distribution histogram, GLM vs ML divergence over time, risk profile heatmap |
| MkDocs methodology docs | Actuarial pricing methodology writeup: explain the frequency-severity split, GLM structure, rate relativities, SHAP interpretation. This is where domain expertise shines |
| API usage guide | Written examples beyond auto-generated Swagger: "How to price a policy," "How to interpret the explanation," "How to compare models" |

#### Week 8: Hardening & Launch

| Deliverable | Details |
|-------------|---------|
| Error handling audit | Graceful error responses for all edge cases. No stack traces in production |
| Performance check | Verify response times are acceptable (<500ms for quote, <1s for explain). Optimize if needed |
| README | Clear, professional README with badges, quick-start instructions, screenshots/GIFs of the dashboard |
| Contributing guide | For the open-source framing: how to add a new model, how to use a different dataset |
| Open-source license | MIT or Apache 2.0 |
| Final deployment verification | End-to-end smoke test on production. Verify all endpoints, dashboard, and simulation mode |
| Demo recording | Short GIF or video showing: enter attributes -> get quote -> see explanation -> watch simulation |

**Phase 3 Exit Criteria:**
- Dashboard is functional and visually polished
- Simulation mode demonstrates live pricing with visible model divergence
- Methodology documentation is thorough and well-written
- README includes screenshots and quick-start instructions
- All tests pass, CI/CD pipeline green, production deployment stable

---

## Key Technical Challenges & How to Solve Them

### 1. Getting the Actuarial Modeling Right

**Challenge:** The frequency-severity split, exposure offsets, and GLM link functions must be implemented correctly -- an actuarial reviewer will spot errors immediately.

**Solution:**
- Use the freMTPL2 dataset, which has published benchmark results from multiple actuarial papers. Compare your rate relativities against these publications.
- Poisson GLM must use log-link with log(exposure) as an offset -- this is non-negotiable for frequency modeling.
- Gamma GLM for severity uses log-link on claim amounts, fitted only to records with claims > 0.
- Validate pure premium = E[frequency] x E[severity] aggregated across the portfolio.
- Use statsmodels' built-in diagnostics: deviance residuals should be roughly standard normal.

### 2. SHAP Computation at Request Time

**Challenge:** Computing SHAP values for every API request could introduce latency.

**Solution:**
- TreeSHAP (used by LightGBM's SHAP integration) is fast -- O(TLD) where T=trees, L=leaves, D=depth. Single-prediction SHAP typically runs in <50ms.
- Pre-compute and cache the SHAP background dataset (a sample of 100-500 training records) at model load time.
- For the GLM, coefficient decomposition is trivial arithmetic -- no SHAP library needed. Multiply coefficients by feature values and subtract the base rate.
- Pre-compute global SHAP plots (feature importance, summary plots) offline during training. Serve them as static assets.

### 3. Model Versioning Workflow

**Challenge:** DVC model versioning needs to feel natural and demonstrable in a portfolio context.

**Solution:**
- Start with a baseline model (v1) using all features with default hyperparameters.
- Create v2 by removing a feature or tuning hyperparameters. Show how DVC tracks the change.
- Document the version history: what changed, why, performance comparison.
- CI pipeline should reference a specific DVC model version via `dvc pull` -- this demonstrates reproducibility.

### 4. The "Production-Grade" Bar

**Challenge:** Claiming "production-grade" requires actually delivering on production concerns, not just having an API.

**Solution:** Define "production" concretely and deliver each item:
- Rate limiting: slowapi with configurable limits
- Health check: `/health` endpoint with dependency status (DB connection, model loaded)
- API documentation: auto-generated Swagger + written usage examples
- Request validation: Pydantic schemas with clear error messages for invalid input
- Prediction logging: every request logged with input, output, model version, timestamp
- Docker containerization: single command to run locally or deploy
- CI/CD: automated lint -> test -> build -> deploy pipeline

Do NOT build: Kubernetes autoscaling, blue-green deployment, A/B testing, or real-time drift detection. Mention these as "future work" in the docs.

### 5. Frontend Visualization Quality

**Challenge:** The dashboard is a portfolio piece -- it needs to look professional, not like a homework assignment.

**Solution:**
- Keep the scope minimal: one form, one comparison view, one waterfall chart, one simulation view.
- Use Recharts for charts -- it produces clean, professional output with minimal configuration.
- Use a component library (e.g., shadcn/ui or Ant Design) for form elements and layout. Don't hand-roll CSS for basic components.
- Focus on data clarity over visual flair. The data (premiums, SHAP values, model comparisons) IS the visual -- present it cleanly.

---

## Alternative Paths & Variations

### If You Want More Actuarial Depth

- **Add a GAM (Generalized Additive Model)** as a third model. GAMs sit between GLMs and ML: they capture non-linear effects while remaining partially interpretable. Show the spectrum: GLM (fully interpretable) -> GAM (partially interpretable) -> LightGBM (black box + SHAP).
- **Implement credibility blending** between GLM and ML predictions. Use Buhlmann credibility or a simple weighted average with cross-validated optimal weights. This demonstrates credibility theory -- a core actuarial concept.
- **Add loss ratio analysis** by segment. Show predicted vs actual loss ratios by driver age bucket, region, vehicle class. This is how actuaries actually evaluate models.

### If You Want More Engineering Depth

- **Batch pricing endpoint** for portfolio-level analysis. Accept a CSV of 10K+ policies, return aggregate pricing statistics, risk distribution, and portfolio-level SHAP.
- **Model drift detection** with Evidently AI. Monitor input distribution changes and prediction drift over time. Alert when the model may need retraining.
- **A/B testing framework** for model versions. Route a percentage of traffic to the new model, compare prediction quality in production.

### If You Want to Reduce Scope

- **Skip the frontend entirely.** The API + Swagger docs + methodology documentation is already a strong portfolio piece. Add a simple static HTML page with screenshots instead.
- **Skip the simulation mode.** The WebSocket live pricing is impressive but not essential. The core value is the dual-model API with explainability.
- **Use only one model type for severity.** Training separate frequency and severity models for both GLM and LightGBM means 4 models total. You could simplify to GLM (freq+sev) vs LightGBM (pure premium directly), reducing to 3 models.

### If You Want a Different Dataset

The architecture works with any tabular insurance dataset:
- **US auto insurance:** Various Kaggle datasets available. Less standard than freMTPL2 but more familiar to US employers.
- **Health insurance:** Medical cost prediction datasets. Same frequency-severity structure applies.
- **Home insurance:** If freMTPL2 doesn't excite you, home insurance pricing uses the same GLM framework.

The freMTPL2 is recommended because it's the most published-against dataset in actuarial pricing research, giving you benchmarks to validate your models.

---

## Recommendations (Tools, Resources, Learning Order)

### Learning Order (Before You Start Coding)

1. **Read the freMTPL2 dataset documentation** and one published paper using it (e.g., Noll, Salzmann, Wuthrich 2020 -- "Case Study: French Motor Third-Party Liability Claims"). Understand the data before touching code.
2. **Review GLM theory for insurance pricing.** Key resource: "Generalized Linear Models for Insurance Ratemaking" by the Casualty Actuarial Society. Focus on Poisson frequency + Gamma severity.
3. **Run through a SHAP tutorial** with a simple dataset. Understand waterfall plots, force plots, and summary plots before integrating into the project.
4. **Read the FastAPI tutorial** (official docs). Build a trivial API first. Get comfortable with Pydantic schemas, dependency injection, and the OpenAPI auto-docs.
5. **Work through a DVC quickstart.** Understand `dvc init`, `dvc add`, `dvc push/pull`. Try versioning a dummy model file.

### Key Resources

| Resource | Purpose |
|----------|---------|
| [freMTPL2 Dataset](https://cran.r-project.org/web/packages/CASdatasets/) | The gold-standard dataset for insurance pricing research. Available from the R `CASdatasets` package. Download via the R package or find CSV exports. |
| "Case Study: French Motor TPL Claims" (Wuthrich, 2020) | Published actuarial analysis of freMTPL2. Use as a benchmark for your GLM results. |
| statsmodels GLM documentation | Reference for Poisson and Gamma GLM implementation in Python. |
| LightGBM documentation | Native categorical support, training API, parameter tuning. |
| SHAP documentation + TreeSHAP paper | Understanding SHAP values, TreeSHAP algorithm, and visualization options. |
| FastAPI official tutorial | Complete guide to building APIs with FastAPI and Pydantic. |
| DVC documentation | Model versioning, pipeline management, remote storage configuration. |

### Tool Recommendations

| Category | Tool | Why |
|----------|------|-----|
| IDE | VS Code + Python/Pylance extension | Best Python development experience. Use the REST Client extension for API testing during development. |
| Python env | uv or Poetry | Modern dependency management. uv is faster, Poetry is more established. Either works. |
| Linting | Ruff | Replaces flake8, isort, black in a single tool. Fast, opinionated, CI-friendly. |
| API testing | httpie or curl | httpie is more readable for development. curl for CI scripts. |
| Database GUI | pgAdmin or DBeaver | Inspect prediction logs during development. DBeaver supports multiple databases if you ever add more. |
| Deployment | Fly.io | Docker-native deployment. Free tier is sufficient for a portfolio project. `fly deploy` and done. |

---

## Repository Structure

```
riskforge/
  README.md
  LICENSE                       # MIT or Apache 2.0
  pyproject.toml                # Project metadata, dependencies (uv/Poetry)
  Makefile                      # Common commands: train, serve, test, lint
  Dockerfile                    # Multi-stage production build
  docker-compose.yml            # App + PostgreSQL for local development
  .github/
    workflows/
      ci.yml                    # lint -> test -> train -> build -> deploy
  docs/
    methodology.md              # Actuarial pricing methodology writeup
    api-guide.md                # Usage examples beyond auto-generated docs
  src/
    riskforge/
      __init__.py
      config.py                 # Settings via pydantic-settings, env vars
      models/
        __init__.py
        glm.py                  # Poisson + Gamma GLM training & inference
        lgbm.py                 # LightGBM training & inference
        explainer.py            # SHAP + coefficient decomposition
        artifacts.py            # Model loading, versioning interface
      api/
        __init__.py
        app.py                  # FastAPI application factory
        routes/
          quote.py              # POST /v1/quote
          explain.py            # POST /v1/explain
          compare.py            # POST /v1/compare
          simulate.py           # WS /v1/simulate
          health.py             # GET /health, GET /v1/model-info
        schemas.py              # Pydantic request/response models
        middleware.py           # Rate limiting, logging, CORS
      data/
        __init__.py
        loader.py               # freMTPL2 dataset loading & preprocessing
        features.py             # Feature engineering pipeline
      db/
        __init__.py
        models.py               # SQLAlchemy models (prediction logs)
        session.py              # Database session management
  frontend/
    package.json
    src/
      App.tsx
      components/
        QuoteForm.tsx           # Policyholder attribute input form
        PremiumComparison.tsx   # Side-by-side GLM vs ML display
        WaterfallChart.tsx      # SHAP waterfall visualization
        SimulationView.tsx      # Live pricing stream dashboard
  tests/
    test_glm.py                 # GLM correctness vs published benchmarks
    test_lgbm.py                # LightGBM training and prediction tests
    test_explainer.py           # SHAP and coefficient decomposition tests
    test_api.py                 # Endpoint integration tests
    test_schemas.py             # Request/response validation tests
  data/
    raw/                        # freMTPL2 raw data (gitignored, downloaded via script)
    processed/                  # Preprocessed features (gitignored)
  models/                       # Serialized model artifacts (DVC-tracked)
    v1/
    v2/
  .dvc/                         # DVC configuration
  dvc.yaml                      # DVC pipeline definition
  dvc.lock                      # DVC pipeline lock file
```

---

## Actuarial Concepts Embedded in the Project

This is not "ML with insurance data." These are the actuarial concepts that a reviewer will recognize:

| Concept | How It Appears in RiskForge |
|---------|----------------------------|
| **Frequency-Severity Split** | Separate Poisson (how many claims?) and Gamma (how large?) models. This is how actuaries actually price risk -- not a single regression on total loss. |
| **GLM Multiplicative Structure** | Log-link Poisson and log-link Gamma create a multiplicative tariff structure. Rate relativities are directly readable from exponentiated coefficients. |
| **Pure Premium** | Frequency x Severity = pure premium. Displayed and explained for every quote. |
| **Loaded Premium** | Pure premium + expense loading + profit margin. Configurable loading factors demonstrate understanding of the full pricing chain. |
| **Rate Relativities** | Each risk factor's multiplier relative to a base level. E.g., "Young drivers: 1.8x base rate." This is how actuaries communicate pricing to underwriters. |
| **Exposure Handling** | Log(exposure) as an offset in the Poisson GLM. Policies with different exposure periods are correctly weighted. |
| **Loss Ratio Analysis** | Predicted loss / actual loss by segment. More meaningful to actuaries than AUC or RMSE. |
| **Credibility Blending** | (Stretch goal) Blend GLM and ML predictions using credibility weights. Demonstrates Buhlmann credibility theory. |
| **Regulatory Explainability** | SHAP values + coefficient breakdown = audit-ready pricing explanation. Addresses Solvency II and US state regulatory demands. |
| **Model Diagnostics** | Deviance residuals, QQ plots, lift charts. Actuarial model validation, not just "accuracy = 0.92." |

---

## Why This Matters for Your Portfolio

### The Interview Story

RiskForge tells a story in five beats:

1. **"I understand actuarial pricing."** Frequency-severity split, GLMs, rate relativities, pure premium, loaded premium -- not buzzwords, implemented and explained in working code.

2. **"I understand modern ML."** LightGBM, SHAP, model versioning, CI/CD-triggered retraining pipelines -- the tools production data science teams actually use.

3. **"I understand the tension between them."** GLMs are interpretable and regulatory-approved. ML is more accurate but opaque. The industry needs both. I built both and bridged them with explainability.

4. **"I can ship production software."** This isn't a notebook. It's a deployed API with CI/CD, model versioning, rate limiting, monitoring, and documentation. It runs on a public URL.

5. **"I can explain complex things simply."** The methodology docs, the SHAP waterfalls, the side-by-side comparison -- all designed to make pricing transparent to non-technical stakeholders.

### Who This Resonates With

| Audience | What They See |
|----------|---------------|
| **Insurers / Reinsurers** | "This person can join our pricing team AND talk to engineering. They understand both the GLM world we live in and the ML world we're moving toward." |
| **InsurTech Startups** | "This person understands the actuarial domain AND can build the product. They could be our first actuarial engineer." |
| **Consultancies (Deloitte, WTW, Milliman)** | "This person can build models AND deliver client-facing tools. They're not just an analyst -- they ship software." |
| **General Tech Companies** | "This person ships production ML systems with real-world domain knowledge. They understand production engineering, not just notebooks." |

### What Sets It Apart

- **Most portfolio ML projects** are Jupyter notebooks with a Kaggle dataset. RiskForge is a deployed API with CI/CD.
- **Most insurance projects** use either GLMs or ML. RiskForge uses both and explains the difference.
- **Most "production-grade" claims** are aspirational. RiskForge delivers concrete evidence: rate limiting, health checks, model versioning, prediction logging, automated deployment.
- **Most projects stop at prediction.** RiskForge explains every prediction -- factor by factor, model by model.
- **The open-source framing** gives it life beyond the portfolio. It's not just a demo -- it's a reference implementation that others can learn from and contribute to.

### Confidence Assessment

| Dimension | Rating | Notes |
|-----------|--------|-------|
| **Feasibility** | 4/5 | Well-trodden modeling territory. MLOps tooling (DVC setup) is the only friction risk. |
| **Actuarial Depth** | 5/5 | Frequency-severity, GLMs, rate relativities, explainability, loss ratios -- this IS actuarial pricing. |
| **Engineering Showcase** | 5/5 | API design, CI/CD, model versioning, Docker, documentation -- full production stack. |
| **Interview Impact** | 5/5 | Story works at insurers, InsurTech, consultancies, and tech companies. Universally relevant. |
| **Differentiation** | 4/5 | GLM+ML comparison with explainability is uncommon in portfolios. Open-source framing adds uniqueness. |
| **Completability (6-8 weeks)** | 4/5 | Core MVP in 4 weeks. Remaining 4 weeks for frontend, simulation mode, docs, and polish. Realistic. |

**Verdict: Build it.**

---

*Compiled by alpha-writer from ideation (alpha-creative), technical evaluation (alpha-technical), and refinement outputs. 2026-02-20.*
