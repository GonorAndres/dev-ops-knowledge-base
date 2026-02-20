# Portfolio Projects

Three ambitious portfolio projects designed for an actuarial science graduate transitioning into software engineering. Each project demonstrates a different dimension of engineering capability, and together they tell a complete story: **build it, ship it, keep it running.**

---

## The Three Projects

### 1. RiskForge -- Open-Source Insurance Pricing API with Explainable ML
**Domain:** Actuarial + FinTech | **Type:** API + ML Engineering

A production-grade REST API that prices insurance policies using both a classical actuarial GLM (Poisson frequency + Gamma severity) and a machine learning model (LightGBM), then explains every pricing factor via SHAP and coefficient decomposition.

- **Stack:** FastAPI, statsmodels, LightGBM, SHAP, DVC, PostgreSQL, React, Docker, Fly.io
- **Actuarial depth:** Frequency-severity split, rate relativities, pure/loaded premium, regulatory explainability
- **Engineering signal:** Dual-model API, model versioning, CI/CD, real-time pricing simulation mode
- **Details:** [`project-1-actuarial-fintech.md`](project-1-actuarial-fintech.md)

### 2. ScenarioForge -- Open-Source Economic Scenario Generator
**Domain:** Actuarial + Full-Stack | **Type:** Platform Engineering

A web-based Economic Scenario Generator that produces correlated stochastic scenarios (interest rates, equity returns) for insurance reserving -- democratizing a tool that costs $50K+/year from proprietary vendors.

- **Stack:** FastAPI, Celery, NumPy/SciPy, PostgreSQL, MinIO/Parquet, Redis, Next.js, Plotly WebGL
- **Actuarial depth:** Hull-White model, correlated GBM, Cholesky decomposition, AAA benchmark validation
- **Engineering signal:** Async job processing, progressive WebSocket rendering, columnar data storage, 5-service Docker stack
- **Details:** [`project-2-fullstack-platform.md`](project-2-fullstack-platform.md)

### 3. Kestrel -- Self-Healing Infrastructure Platform
**Domain:** Pure DevOps/Infrastructure | **Type:** Platform Engineering

A chaos engineering and automated remediation platform for Kubernetes. Injects controlled failures via custom operators, observes propagation through Prometheus, and auto-heals using declarative recovery policies.

- **Stack:** Python, Kopf, k3d, Prometheus, Grafana, Helm, GitHub Actions
- **Technical depth:** Kubernetes operators, CRDs, reconciliation loops, chaos engineering, self-healing automation
- **Engineering signal:** Building K8s primitives from scratch, not configuring existing tools
- **Details:** [`project-3-devops-platform.md`](project-3-devops-platform.md)

---

## Portfolio Narrative

| Project | What it proves |
|---------|---------------|
| **RiskForge** | "I solve domain-specific problems with data and software." |
| **ScenarioForge** | "I build production-quality applications end to end." |
| **Kestrel** | "I keep those applications running." |

Together, they cover: actuarial domain expertise, API design, ML engineering, full-stack development, async processing, data engineering, infrastructure automation, observability, and chaos engineering.

No two projects overlap in their primary signal. A hiring manager sees range, depth, and domain knowledge that no purely-CS candidate can replicate.

---

## How These Were Designed

Each project was developed through a structured brainstorm process:
1. **Ideation** -- 2-3 bold proposals per domain
2. **Technical evaluation** -- Feasibility ratings, risk analysis, architecture review
3. **Refinement** -- Converged on final scope incorporating technical feedback
4. **Documentation** -- Comprehensive project documents with roadmaps and architecture diagrams

Brainstorm artifacts are preserved in `subagents_outputs/portfolio-brainstorm/`.
