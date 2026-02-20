# Project: ScenarioForge -- Open-Source Economic Scenario Generator

## Vision & Pitch

**ScenarioForge** is an open-source, web-based Economic Scenario Generator (ESG) that produces correlated stochastic economic scenarios -- interest rates, equity returns, inflation -- used by actuaries for insurance reserving and pension valuations. It democratizes a tool that currently costs $50,000+/year from proprietary vendors like Moody's and Conning, making it accessible to actuarial students, small firms, and anyone who needs production-quality scenario output without an enterprise license.

**The one-sentence pitch:**
"I built the open-source alternative to a $50,000/year enterprise actuarial tool -- from the stochastic mathematics to the production infrastructure."

**The story it tells:**
"I'm not just a developer who learned some actuarial math, or an actuary who learned to code. I understand both domains deeply enough to build a production tool that sits at their intersection -- and I made the engineering decisions to keep it maintainable, testable, and deployable."

---

## Why This Project Is Ambitious & Unique

### It Solves a Real, Expensive Problem

Economic Scenario Generators are among the most mathematically sophisticated tools in actuarial practice. Every insurance company uses them; almost none build them in-house. They buy from Moody's, Conning, or similar vendors at $50K+/year. Building one from scratch demonstrates understanding of both the stochastic mathematics and the engineering to run them at scale.

### The Mathematics Are Genuinely Hard

This is not a CRUD app with a financial label. The project requires implementing calibrated stochastic models (Hull-White for interest rates, correlated Geometric Brownian Motion for equities) with proper correlation structures via Cholesky decomposition. These are models that actuaries study for exams but rarely implement from first principles. A CS graduate would not know where to begin -- they lack the domain knowledge to even formulate the problem correctly.

### The Engineering Challenges Are Production-Grade

- **Async job processing:** Scenario generation runs take 30 seconds to 2+ minutes. The system must handle job submission, progress tracking, cancellation, and history -- the same patterns used in every production batch-processing system.
- **Large-data handling:** 10,000 scenarios x 360 monthly timesteps x multiple variables = millions of data points per run. This requires thoughtful data architecture (Parquet-first storage, not naive database rows).
- **Real-time visualization:** Progressive rendering of results via WebSocket as scenarios generate. The user watches their fan chart converge in real time -- a technically demanding UX that turns a batch process into something visually engaging.
- **API-first design:** Every operation available through documented REST endpoints with auto-generated OpenAPI spec. The frontend is one consumer; the system is designed for programmatic access.

### The Output Is Verifiable

Unlike many portfolio projects where "correctness" is subjective, ScenarioForge output can be validated against published benchmarks. The AAA (American Academy of Actuaries) publishes generator scenarios with known statistical properties. A test suite that compares your Hull-White output against these benchmarks proves mathematical rigor -- not just engineering competence.

### It Commands Respect in Both Worlds

- **Actuarial interviewers** immediately recognize ESGs as backbone tools for IFRS 17, Solvency II, and US PBR valuations. Building one from scratch is a statement of deep domain mastery.
- **Engineering interviewers** see a clean three-tier architecture with async processing, real-time data push, bulk storage design, and comprehensive API documentation. The domain is irrelevant -- the patterns are universal.

---

## Prerequisites & Skills You'll Build

### Prerequisites (What You Should Know Going In)

| Area | Requirement | Level |
|---|---|---|
| **Python** | FastAPI, async/await, type hints, NumPy/SciPy basics | Intermediate |
| **React/Next.js** | Components, hooks, state management, API integration | Intermediate |
| **SQL** | PostgreSQL schema design, queries, migrations | Intermediate |
| **Docker** | Dockerfiles, docker-compose, container networking | Working knowledge |
| **Probability/Statistics** | Stochastic processes, normal distribution, covariance matrices | Exam P level |
| **Financial Math** | Interest rate models, geometric Brownian motion, discounting | Exam FM level |
| **Git/GitHub** | Branching, PRs, CI/CD concepts | Working knowledge |

### Skills You Will Build

| Skill | How This Project Develops It |
|---|---|
| **Stochastic model implementation** | Translate mathematical models (Hull-White, GBM) from textbook notation into vectorized NumPy code. Validate against analytical solutions. |
| **Async job architecture** | Design and implement Celery worker pipelines with Redis as broker. Handle job lifecycle: submission, progress, completion, failure, retry. |
| **Data engineering** | Architect a storage layer that handles millions of data points efficiently using Parquet columnar format and MinIO object storage. |
| **Real-time systems** | Implement WebSocket channels for progressive result delivery. Design pub/sub patterns with Redis for decoupled communication between workers and API. |
| **API design** | Build a RESTful API with FastAPI that auto-generates OpenAPI documentation. Design endpoints for both human (frontend) and programmatic (scripting) consumers. |
| **Scientific visualization** | Render statistical fan charts with 10K paths using Plotly WebGL. Build convergence diagnostic charts that update in real time. |
| **Testing mathematical software** | Write property-based tests for stochastic models: mean-reversion properties, volatility scaling, moment matching against known analytical values. |
| **Production containerization** | Orchestrate a 5-service stack (API, worker, Redis, PostgreSQL, MinIO) with Docker Compose. Build CI/CD pipelines with GitHub Actions. |

---

## Technology Stack (with justification)

| Layer | Technology | Why This Choice |
|---|---|---|
| **Frontend Framework** | Next.js 14+ (App Router) | React ecosystem with SSR for initial load performance. API routes enable BFF (Backend-for-Frontend) pattern. Industry standard with massive community support. |
| **Fan Chart Visualization** | Plotly.js (WebGL mode) | Handles rendering 10K-path fan charts without the performance collapse that SVG-based charting libraries suffer. WebGL mode is critical -- SVG cannot handle this data volume. |
| **Summary Charts** | Recharts | Lightweight and composable for simpler visualizations: convergence diagnostics, histograms, summary statistics. No need for WebGL overhead on small charts. |
| **Backend API** | Python / FastAPI | Non-negotiable. The entire actuarial and quantitative finance ecosystem is Python. FastAPI provides native async support, automatic OpenAPI documentation, and type validation via Pydantic. No other language gives you NumPy + SciPy + production web framework in one ecosystem. |
| **WebSocket** | FastAPI native WebSocket | Built-in support, no additional dependency. Handles the unidirectional progress updates needed for progressive rendering. |
| **Simulation Engine** | NumPy / SciPy | Vectorized array operations make scenario generation fast without dropping into Rust or C. NumPy generates all paths simultaneously as matrix operations rather than looping. SciPy provides statistical distributions and optimization. Skip Rust/WASM for MVP -- it is premature optimization. |
| **Job Queue** | Celery + Redis | Industry-standard Python task queue. Handles async job submission, progress tracking, and retry logic. Redis as broker keeps the stack simple (reuses the same Redis instance for pub/sub). |
| **Metadata Database** | PostgreSQL | Stores run configurations, calibration parameter sets, job history, and user data. Relational model fits the structured metadata perfectly. Well-understood, battle-tested. |
| **Scenario Storage** | Parquet files on MinIO | **Critical architectural decision.** Scenario output (millions of floats) must NOT live in database rows. Parquet is a columnar format designed for exactly this: large numerical arrays with efficient compression and fast reads. MinIO provides S3-compatible object storage that runs locally. |
| **Cache / Pub-Sub** | Redis | Triple duty: Celery broker, pub/sub for real-time progress events from workers to API, and cache for intermediate computation results. One dependency, three uses. |
| **Authentication** | JWT (simple flow) | Single-user for MVP. The token structure supports multi-tenancy later (add org claims) without re-architecting. |
| **Containerization** | Docker Compose | Entire 5-service stack runs with `docker compose up`. Reproducible, portable, demo-ready. No Kubernetes for MVP -- it adds operational complexity with zero portfolio value at this scale. |
| **CI/CD** | GitHub Actions | Lint (ruff), type check (mypy), unit tests (pytest), Docker image build on every push. Standard, free for public repos. |

---

## Architecture Overview (ASCII diagrams)

### System Architecture

```
+================================================================+
|                        SCENARIOFORGE                            |
+================================================================+

                    +-------------------------+
                    |     Next.js Frontend     |
                    |  +-------------------+   |
                    |  | Plotly WebGL       |   |
                    |  | (Fan Charts)       |   |
                    |  +-------------------+   |
                    |  | Recharts           |   |
                    |  | (Diagnostics)      |   |
                    |  +-------------------+   |
                    |  | Job Dashboard      |   |
                    |  | (Submit/Track/     |   |
                    |  |  History)          |   |
                    |  +-------------------+   |
                    +----------+-+-------------+
                               | |
                     REST API  | | WebSocket
                               | | (progress)
                    +----------v-v-------------+
                    |     FastAPI Backend       |
                    |  +-------------------+   |
                    |  | REST Endpoints    |   |
                    |  | POST /runs        |   |
                    |  | GET  /runs/{id}   |   |
                    |  | GET  /runs        |   |
                    |  | GET  /download/{id}|   |
                    |  +-------------------+   |
                    |  | WebSocket Hub     |   |
                    |  | /ws/progress/{id} |   |
                    |  +-------------------+   |
                    +----+-------------+-------+
                         |             |
              +----------v---+   +-----v--------+
              |  PostgreSQL  |   | Celery Worker |
              |  +--------+  |   | +----------+  |
              |  | runs   |  |   | | Hull-    |  |
              |  | configs |  |   | | White()  |  |
              |  | params  |  |   | +----------+  |
              |  | jobs    |  |   | | GBM()    |  |
              |  +--------+  |   | +----------+  |
              +--------------+   | | Cholesky |  |
                                 | | Corr()   |  |
              +--------------+   | +----------+  |
              |    Redis     |   +-------+-------+
              | +----------+ |           |
              | | Job Queue| |   +-------v-------+
              | | (Celery  | |   |     MinIO     |
              | |  broker) | |   | +-----------+ |
              | +----------+ |   | | /output/  | |
              | | Pub/Sub  | |   | | {run_id}/ | |
              | | (progress| |   | | scenarios | |
              | |  events) | |   | | .parquet  | |
              | +----------+ |   | +-----------+ |
              +--------------+   +---------------+
```

### Data Flow: Scenario Generation Request

```
User clicks "Generate"
         |
         v
[Frontend] --POST /runs--> [FastAPI]
                              |
                              +---> Save run config to PostgreSQL
                              |
                              +---> Submit Celery task
                              |       |
                              |       v
                              |   [Celery Worker]
                              |       |
                              |       +---> Generate batch 1 (1000 paths)
                              |       |       |
                              |       |       +---> Compute percentiles (5/25/50/75/95)
                              |       |       |
                              |       |       +---> Publish progress to Redis pub/sub
                              |       |                    |
                              |       |            [FastAPI WS Hub]
                              |       |                    |
                              |       |            [Frontend updates fan chart]
                              |       |
                              |       +---> Generate batch 2 (1000 paths)
                              |       |       |
                              |       |       +---> (repeat: percentiles -> pub/sub -> WS -> chart)
                              |       |
                              |       +---> ... (repeat until all batches complete)
                              |       |
                              |       +---> Write final Parquet to MinIO
                              |       |
                              |       +---> Update job status in PostgreSQL
                              |
                              +---> [Frontend shows "Complete" + download button]
```

### Simulation Engine: Mathematical Core

```
+----------------------------------------------------------+
|                   SIMULATION ENGINE                       |
|                                                           |
|  Input:                                                   |
|    model_type   = "hull_white" | "gbm"                    |
|    params       = {a, sigma, theta, ...}                  |
|    num_paths    = 10000                                    |
|    num_steps    = 360 (30yr x 12mo)                       |
|    seed         = 42                                      |
|    correlation  = [[1.0, 0.3], [0.3, 1.0]]                |
|                                                           |
|  Pipeline:                                                |
|    1. Generate Z ~ N(0,1) matrix [num_paths x num_steps]  |
|    2. Apply Cholesky: L = cholesky(correlation)            |
|       Z_correlated = L @ Z                                |
|    3. Apply model dynamics:                                |
|       Hull-White: dr = a(theta - r)dt + sigma*dW          |
|       GBM: dS/S = mu*dt + sigma*dW                        |
|    4. Return: ndarray [num_paths x num_steps x num_vars]  |
|                                                           |
|  Output:                                                  |
|    scenarios.parquet  (columnar, compressed)               |
|    summary_stats.json (moments, percentiles)               |
+----------------------------------------------------------+

  Properties:
  - Pure function: same (params + seed) = identical output
  - Stateless: no side effects, no database calls
  - Vectorized: NumPy matrix ops, no Python loops over paths
  - Testable: analytical moments known for both models
```

### Deployment Architecture

```
docker compose up
       |
       +---> api        (FastAPI, port 8000)
       |
       +---> worker     (Celery, no port exposed)
       |
       +---> redis      (Redis 7, port 6379)
       |
       +---> db         (PostgreSQL 16, port 5432)
       |
       +---> minio      (MinIO, port 9000/9001)
       |
       +---> frontend   (Next.js, port 3000)

All services on shared Docker network.
Volumes: db_data, minio_data (persistent)
```

---

## Implementation Roadmap

### Phase 1: Foundation (Weeks 1-2)

**Goal:** Establish the full development environment, project scaffolding, CI/CD pipeline, and basic API surface. By end of Phase 1, the entire stack runs with `docker compose up` and the API accepts/returns basic run configurations.

**Deliverables:**

- [ ] **Project scaffolding**
  - FastAPI backend with project structure: `app/api/`, `app/models/`, `app/services/`, `app/simulation/`
  - Next.js frontend with App Router: `app/`, `components/`, `lib/`
  - Shared Docker Compose file orchestrating all 5 services (API, worker, Redis, PostgreSQL, MinIO)
  - `.env.example` with all configuration variables

- [ ] **Database layer**
  - PostgreSQL schema for core entities:
    - `runs` table: id, name, status, model_type, parameters (JSONB), created_at, completed_at
    - `calibration_sets` table: id, name, model_type, parameters (JSONB), source, description
  - Alembic migration setup for schema versioning
  - Pre-seeded calibration parameter sets from AAA/Academy publications

- [ ] **Storage layer**
  - MinIO client utility: `upload_parquet(run_id, data)`, `download_parquet(run_id)`, `list_runs()`
  - PyArrow integration for Parquet read/write
  - Directory convention: `output/{run_id}/scenarios.parquet`

- [ ] **API endpoints (basic)**
  - `POST /api/runs` -- create a new scenario generation run (validates parameters, saves to DB, returns run ID)
  - `GET /api/runs` -- list all runs with status and metadata
  - `GET /api/runs/{id}` -- get detailed run info including parameters and status
  - `GET /api/calibrations` -- list available pre-loaded calibration sets
  - Auto-generated OpenAPI documentation at `/docs`

- [ ] **CI/CD pipeline**
  - GitHub Actions workflow: lint (ruff), type check (mypy), unit tests (pytest), Docker build
  - Pre-commit hooks: ruff format + ruff check
  - Basic test structure with pytest fixtures for database and MinIO

- [ ] **Frontend skeleton**
  - Next.js app with layout, navigation shell
  - "New Run" form page (model selection, parameter inputs) -- UI only, no backend connection yet
  - "Run History" list page -- UI only

**Key decisions made in this phase:**
- Parquet file naming convention established
- API versioning strategy chosen (URL prefix `/api/v1/`)
- Error response format standardized (RFC 7807 Problem Details)

---

### Phase 2: Core Features (Weeks 3-5)

**Goal:** Implement the simulation engine, wire up async job processing, and connect the frontend to live data. By end of Phase 2, a user can submit a scenario generation request and watch results appear.

**Deliverables:**

- [ ] **Simulation engine -- Hull-White model**
  - Implement the Hull-White one-factor short-rate model:
    - `dr(t) = a(theta - r(t))dt + sigma * dW(t)`
    - Exact discretization (not Euler-Maruyama) for accuracy
  - Pure function signature: `hull_white(params, num_paths, num_steps, seed) -> ndarray`
  - Vectorized NumPy implementation: all paths generated simultaneously via matrix operations
  - Unit tests validating:
    - Mean-reversion property: E[r(t)] converges to theta
    - Volatility scaling: Var[r(t)] matches analytical formula
    - Seed reproducibility: identical inputs produce identical outputs

- [ ] **Simulation engine -- Correlated GBM**
  - Implement Geometric Brownian Motion for equity returns:
    - `dS(t)/S(t) = mu*dt + sigma*dW(t)`
    - Log-normal exact solution for accuracy
  - Pure function signature: `correlated_gbm(params, num_paths, num_steps, correlation_matrix, seed) -> ndarray`
  - Unit tests validating:
    - Log-normal distribution of terminal values
    - Expected return matches mu parameter
    - Correlation between asset paths matches input matrix

- [ ] **Cholesky correlation module**
  - `apply_correlation(independent_normals, correlation_matrix) -> correlated_normals`
  - Validates correlation matrix (symmetric, positive definite)
  - Unit tests: output correlation matrix matches input within statistical tolerance

- [ ] **Celery worker integration**
  - Task definition: `generate_scenarios(run_id, model_type, params, num_paths, num_steps, seed)`
  - Batch processing: generate in chunks of 1,000 paths
  - After each batch:
    - Compute running percentile statistics (5th/25th/50th/75th/95th)
    - Publish partial results to Redis pub/sub channel `progress:{run_id}`
    - Update job progress percentage in PostgreSQL
  - On completion: write final Parquet file to MinIO, update run status to "completed"
  - Error handling: catch exceptions, update run status to "failed" with error message

- [ ] **API -- job submission and tracking**
  - `POST /api/runs` now actually submits a Celery task
  - `GET /api/runs/{id}` returns real-time status and progress percentage
  - `GET /api/runs/{id}/download?format=parquet|csv` -- download completed scenario output

- [ ] **WebSocket progress channel**
  - `WS /ws/progress/{run_id}` -- server pushes percentile updates as JSON
  - Message format: `{ "progress": 0.3, "percentiles": { "p5": [...], "p25": [...], ... }, "paths_completed": 3000 }`
  - Redis pub/sub subscriber in FastAPI that relays to connected WebSocket clients

- [ ] **Frontend -- connected**
  - "New Run" form submits to API, navigates to run detail page
  - Run detail page connects to WebSocket, displays progress bar
  - Basic table showing partial percentile values as they arrive
  - Run history page pulls from API, shows status badges (pending/running/completed/failed)

- [ ] **Validation test suite**
  - Benchmark tests comparing Hull-White output moments against AAA generator published statistics
  - Seed reproducibility integration test: submit same run twice, compare Parquet output byte-for-byte
  - Statistical convergence test: verify percentile estimates stabilize as path count increases

**Key decisions made in this phase:**
- Batch size for progressive rendering (1,000 paths per batch)
- WebSocket message schema finalized
- Error taxonomy established (validation errors vs. computation errors vs. infrastructure errors)

---

### Phase 3: Production & Polish (Weeks 6-8)

**Goal:** Add the visualization layer that makes the project demo-ready, polish the UX, harden edge cases, and ensure the entire stack is production-grade. By end of Phase 3, the project is portfolio-ready with a compelling visual demo.

**Deliverables:**

- [ ] **Fan chart visualization (the signature feature)**
  - Plotly.js WebGL fan chart showing percentile bands:
    - 5th-95th percentile: light shaded region
    - 25th-75th percentile: medium shaded region
    - 50th percentile: solid median line
  - Live-updating during generation: chart "fills in" as batches complete, bands narrow as more paths contribute
  - Separate charts for each variable: interest rates, equity returns
  - Time axis: monthly from 0 to horizon (configurable)
  - Tooltip showing exact percentile values at each timestep

- [ ] **Convergence diagnostics chart**
  - Recharts line chart showing running mean and variance as scenario count increases
  - Visual indicator of when the estimates "stabilize" (convergence)
  - Helps users understand how many scenarios are needed for reliable output

- [ ] **Summary statistics panel**
  - Terminal distribution histogram (distribution of values at the final timestep)
  - Summary moments table: mean, std, skewness, kurtosis for each variable at key timesteps
  - Path statistics: min/max/range across all scenarios

- [ ] **Job management dashboard (polished)**
  - Clean table of all runs: name, model, status, created date, duration, scenario count
  - Status badges with color coding: pending (gray), running (blue), completed (green), failed (red)
  - Click-through to visualize any completed run
  - Re-run button that clones parameters into a new run
  - Delete run (removes Parquet file + database record)

- [ ] **Download & export**
  - Parquet download: raw scenario output, compressed
  - CSV download: long-format CSV for users who need spreadsheet compatibility
  - Summary JSON: percentiles + moments as structured data for programmatic consumption

- [ ] **Parameter validation & error handling**
  - Frontend: inline validation on parameter inputs (ranges, types, dependencies)
  - Backend: Pydantic validation with clear error messages
  - Edge cases: what happens with 0 scenarios? Singular correlation matrix? Negative volatility?
  - Job failure recovery: failed jobs show error details, "retry" button re-submits with same parameters

- [ ] **Documentation & demo readiness**
  - OpenAPI spec review: clear descriptions, example requests/responses for every endpoint
  - README with:
    - What ScenarioForge is and why it matters
    - One-command setup: `docker compose up`
    - Screenshot gallery of key screens
    - Architecture overview with diagram
  - Landing page in the app explaining the tool for first-time visitors

- [ ] **Performance validation**
  - Profile and optimize: 10,000 scenarios x 360 timesteps should complete in under 2 minutes
  - Frontend rendering benchmark: fan chart with full data should render in under 1 second
  - Parquet write/read benchmarks: ensure I/O is not the bottleneck

- [ ] **Final CI/CD hardening**
  - All tests passing in CI (unit, integration, benchmark)
  - Docker images build cleanly
  - Structured logging throughout (JSON format, request IDs, correlation to run IDs)
  - Health check endpoints for all services

---

## Key Technical Challenges & How to Solve Them

### Challenge 1: Mathematical Correctness of Stochastic Models

**The Problem:** A single sign error in the Hull-White discretization produces statistically invalid scenarios. If the output moments don't match analytical expectations, the entire project loses credibility.

**The Solution:**
- Use exact discretization formulas, not Euler-Maruyama approximation. Hull-White has a known exact transition distribution -- use it.
- Write property-based unit tests that verify:
  - Mean-reversion: `E[r(t)]` converges to `theta` as `t -> infinity`
  - Volatility scaling: `Var[r(t)]` matches the analytical formula `sigma^2 / (2a) * (1 - e^{-2at})`
  - Distribution shape: Kolmogorov-Smirnov test against known theoretical distribution
- Benchmark against published AAA generator output: compute the same summary statistics and compare. Include this comparison in the test suite and in the project documentation.
- All models are pure functions -- easy to test in isolation with fixed seeds.

### Challenge 2: Storing and Retrieving Millions of Data Points

**The Problem:** 10,000 scenarios x 360 timesteps x 2+ variables = 7.2M+ floats per run. Storing this in PostgreSQL rows would be absurdly slow and wasteful.

**The Solution:**
- **Parquet-first storage.** Use Apache Parquet (via PyArrow) for all scenario output. Parquet is a columnar format with built-in compression -- it was designed for exactly this use case.
- **Simple directory structure:** `output/{run_id}/scenarios.parquet`. No partitioning needed at MVP scale.
- **MinIO for object storage:** S3-compatible, runs locally in Docker, provides a clean API for upload/download. Avoids filesystem coupling.
- **PostgreSQL for metadata only:** Run configurations, job status, calibration parameters, user data. The database never touches scenario data.
- **Lazy loading on the frontend:** Don't send 7M floats to the browser. The API computes percentile bands server-side and sends only the 5 summary lines (5th/25th/50th/75th/95th x timesteps). Raw data is only transmitted via file download.

### Challenge 3: Progressive Rendering via WebSocket

**The Problem:** Scenario generation takes 30-120 seconds. A loading spinner for 2 minutes is terrible UX. You need the chart to update in real time as results come in.

**The Solution:**
- **Batch processing in the worker:** Generate paths in chunks of 1,000. After each chunk, compute running percentile statistics across all completed paths so far.
- **Redis pub/sub:** The worker publishes partial percentile data to a Redis channel keyed by run ID. This decouples the worker from the API server -- they don't need direct connections.
- **FastAPI WebSocket hub:** The API subscribes to the Redis channel and relays messages to connected frontend clients. Multiple browser tabs can watch the same run.
- **Frontend incremental rendering:** On each WebSocket message, update the Plotly chart data in place. The fan chart bands narrow and stabilize as more paths contribute. This is the "wow factor" -- the user watches convergence happen live.

### Challenge 4: Fan Chart Rendering Performance

**The Problem:** Rendering 10,000 individual scenario paths in SVG would crash the browser. Even percentile bands with 360 timesteps can be slow with SVG rendering.

**The Solution:**
- **Plotly WebGL mode.** Plotly.js supports a WebGL renderer that handles large datasets orders of magnitude faster than SVG. Switch to WebGL mode for all fan charts.
- **Render percentile bands, not individual paths.** The chart shows 5 lines (percentile boundaries) with shaded fill areas between them. This is 5 x 360 = 1,800 data points, not 10K x 360 = 3.6M.
- **Debounce WebSocket updates.** Don't re-render the chart on every single progress message. Batch incoming updates and render at most once per 200ms.

### Challenge 5: Correlation Structure Implementation

**The Problem:** Generating scenarios for multiple correlated economic variables (rates + equities) requires mathematically correct correlation injection. Incorrect correlation produces nonsensical cross-variable relationships.

**The Solution:**
- **Cholesky decomposition** of the correlation matrix. Generate independent standard normal variates, then multiply by the lower-triangular Cholesky factor to produce correlated normals.
- Implementation: `L = np.linalg.cholesky(corr_matrix); Z_correlated = L @ Z_independent`
- Validate the correlation matrix on input: must be symmetric and positive definite. Reject invalid matrices with a clear error message.
- Test: generate 100K correlated pairs, compute sample correlation, assert it matches input within statistical tolerance (e.g., 0.01 for 100K samples).

---

## Alternative Paths & Variations

### If You Want More Actuarial Depth (Post-MVP)

- **Add CIR (Cox-Ingersoll-Ross) model** for credit spreads -- adds a third correlated process and demonstrates knowledge of credit risk modeling
- **Implement market-consistent calibration** from FRED yield curve data using optimization (scipy.optimize) -- moves from pre-loaded parameters to automated fitting
- **Add regime-switching models** for equity returns (Hamilton model) -- demonstrates awareness of fat tails and non-normal dynamics
- **Implement Nelson-Siegel yield curve fitting** for multi-tenor rate scenarios instead of just short-rate modeling
- **Add risk-neutral vs. real-world scenario distinction** -- this is a core actuarial concept (Q-measure vs. P-measure) that shows deep understanding

### If You Want More Engineering Depth (Post-MVP)

- **Multi-tenancy:** Add organization-scoped data isolation. JWT claims include org_id, all queries scoped by organization. Separate MinIO buckets per org.
- **Horizontal worker scaling:** Run multiple Celery workers. Implement scenario generation sharding: each worker generates a subset of paths, results are merged. Demonstrates distributed computing.
- **Python client SDK:** Publish a `pip install scenarioforge-client` package that wraps the API. Auto-generated from OpenAPI spec using `openapi-generator`.
- **Kubernetes deployment:** Helm chart for production deployment with autoscaling workers, managed PostgreSQL (RDS), and S3 instead of MinIO.
- **Streaming Parquet writes:** Write Parquet in chunks during generation instead of buffering everything in memory. Enables runs with 100K+ paths.

### If You Want More Visual Impact

- **FRED regional map** (borrowed from CatPricer concept): Simple map showing which Federal Reserve district the calibration data comes from. Adds geographic context to the economic data without the complexity of real-time data ingestion.
- **3D surface plot:** Interest rate term structure evolving over time as a 3D surface. High visual impact for demos.
- **Side-by-side model comparison:** Run Hull-White and an alternative model simultaneously, overlay fan charts to show how model choice affects scenario distribution.
- **Animated scenario paths:** Show a small number of individual paths (e.g., 20) animating across the chart, demonstrating the random walk nature of the process.

### Lighter Alternative: If 8 Weeks Is Too Tight

Strip to absolute minimum viable demonstration:
- Single model only (Hull-White, no GBM)
- No correlation (single variable)
- No progressive rendering (generate all, then display)
- Simpler visualization (static Recharts instead of Plotly WebGL)
- No MinIO (Parquet files on local disk)
- This reduces to approximately 4 weeks but sacrifices the "wow factor" significantly

---

## Recommendations (tools, resources, learning order)

### Learning Path (Suggested Order)

1. **Week 0 (Preparation):**
   - Read: Hull-White model derivation in any fixed-income textbook (or Brigo & Mercurio "Interest Rate Models")
   - Read: AAA Economic Scenario Generator documentation (free, published by American Academy of Actuaries)
   - Tutorial: FastAPI official tutorial (https://fastapi.tiangolo.com/tutorial/)
   - Tutorial: Celery "First Steps" guide
   - Hands-on: Write a standalone Python script that generates 1,000 Hull-White paths with NumPy. Plot with matplotlib. This proves you understand the math before any architecture.

2. **Week 0.5 (Stack Familiarization):**
   - Tutorial: Docker Compose multi-service setup
   - Tutorial: Plotly.js getting started (focus on WebGL mode scatter/line charts)
   - Tutorial: MinIO Python client (upload/download objects)
   - Hands-on: Set up Docker Compose with FastAPI + PostgreSQL + Redis. Create one endpoint that reads/writes to the database.

### Recommended Tools

| Tool | Purpose | Notes |
|---|---|---|
| **ruff** | Python linting + formatting | Replaces black + flake8 + isort. Single tool, extremely fast. |
| **mypy** | Python type checking | Catch type errors before runtime. Configure with `--strict` for maximum safety. |
| **pytest** | Python testing | Use fixtures for database and MinIO setup/teardown. |
| **Alembic** | Database migrations | Auto-generate migrations from SQLAlchemy models. |
| **httpx** | Python HTTP client | Async-capable, use for API integration tests. |
| **pyarrow** | Parquet I/O | The standard library for reading/writing Parquet in Python. |
| **Pydantic** | Data validation | Already built into FastAPI. Use for all request/response models. |
| **Docker Desktop** or **Colima** | Container runtime | Colima is lighter-weight on macOS. |
| **Bruno** or **Insomnia** | API testing | Visual tool for testing your endpoints during development. |
| **pgAdmin** or **DBeaver** | Database GUI | Inspect PostgreSQL data during development. |

### Key Resources

- **AAA Economic Scenario Generator:** Free documentation and published scenario sets from the American Academy of Actuaries. Your primary validation benchmark.
- **FRED (Federal Reserve Economic Data):** Free yield curve and economic data for calibration parameter research (not used in MVP directly, but important for understanding what realistic parameters look like).
- **Brigo & Mercurio, "Interest Rate Models":** The reference for Hull-White and related models. Heavy but authoritative.
- **FastAPI documentation:** Excellent, example-driven. The WebSocket and background tasks sections are directly relevant.
- **Plotly.js documentation:** Focus on the `scattergl` trace type (WebGL) and `fill` property for fan chart bands.
- **Apache Parquet format specification:** Understanding columnar storage helps you appreciate why this design choice matters.

---

## Why This Matters for Your Portfolio

### It Demonstrates a Rare Skill Combination

The market is full of developers who can build web apps. It has plenty of actuaries who can run vendor software. The intersection -- someone who can implement actuarial mathematics AND build the production infrastructure to serve it -- is vanishingly small. ScenarioForge is proof that you occupy this intersection.

### It Solves a Real Problem

"I built an open-source alternative to a $50K/year tool" is not a toy project narrative. It is a product narrative. Interviewers recognize the difference between "I built a to-do app with React" and "I identified an underserved market, understood the domain deeply enough to build a solution, and engineered it to production standards."

### It Showcases Every Layer of the Stack

| Layer | What ScenarioForge Demonstrates |
|---|---|
| **Mathematics** | Stochastic differential equations, Monte Carlo simulation, correlation structures, statistical validation |
| **Backend** | API design (REST + WebSocket), async job processing, data pipeline architecture, structured logging |
| **Frontend** | Real-time data visualization (WebGL), progressive rendering, responsive dashboard design |
| **Data Engineering** | Columnar storage (Parquet), object storage (MinIO), efficient data serialization, large-dataset handling |
| **DevOps** | Docker Compose orchestration, CI/CD pipeline, reproducible builds, health monitoring |
| **Testing** | Property-based tests for mathematical correctness, integration tests, benchmark validation |
| **Product Thinking** | Clear value proposition, open-source positioning, API-first design for multiple consumers |

### The Interview Conversation It Enables

- **"Walk me through the architecture."** Clean three-tier with async processing. You can diagram it on a whiteboard in 2 minutes and explain every design decision.
- **"Why Parquet instead of PostgreSQL rows?"** Because 10K scenarios x 360 timesteps is 3.6M floats per variable. Columnar storage with compression is the right tool. You can explain the tradeoff and cite the performance numbers.
- **"How do you know the math is correct?"** Benchmark tests against the AAA generator. Statistical property tests in CI. You can show the test output.
- **"How would you scale this?"** Horizontal Celery workers, each generating a subset of paths. S3 instead of MinIO. Kubernetes with autoscaling. You can sketch the production architecture because the MVP was designed with these extension points in mind.
- **"What would you do differently?"** Honest reflection on trade-offs: Euler-Maruyama vs. exact discretization, single-worker bottleneck, pre-calibrated vs. market-fitted parameters.

### It Ages Well

Unlike projects tied to trendy frameworks or APIs that break, ScenarioForge is built on durable fundamentals: stochastic mathematics (unchanged for decades), REST APIs, async job processing, columnar data storage. The specific technologies may evolve, but the patterns and domain knowledge remain valuable indefinitely.

---

*ScenarioForge is the project where actuarial depth, engineering rigor, and portfolio impact converge. It is hard enough to be impressive, bounded enough to be complete, and useful enough to be credible. Build it well, and it becomes the centerpiece of a portfolio that no purely-CS candidate can replicate.*
