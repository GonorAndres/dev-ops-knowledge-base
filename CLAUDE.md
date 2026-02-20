# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Dev & Ops: From Zero to Production** -- A comprehensive LaTeX knowledge base covering the full software development lifecycle, from terminal basics to production-scale infrastructure. Target audience: actuarial science graduate (Andres Tejada) learning software development and DevOps.

The project has two main deliverables:
1. **The Book** -- A ~100-page compiled PDF covering 20 chapters across 6 parts, built entirely in LaTeX.
2. **Portfolio Projects** -- Three ambitious project designs created through multi-agent collaborative brainstorming.

## How This Project Was Created

The knowledge base was built iteratively with Claude Code across multiple sessions. Each chapter was researched, written in LaTeX using custom environments, and compiled into a single book. The content progresses from fundamentals (terminal, git) through web development, DevOps, production systems, and software engineering practices.

The portfolio projects were designed using a 9-agent team organized into 3 sub-teams, each following a 4-phase workflow: Ideation -> Technical Evaluation -> Refinement -> Documentation. The brainstorm artifacts are preserved in `subagents_outputs/portfolio-brainstorm/`.

## Build System

```bash
# Build the complete book PDF (uses latexmk, handles cross-references)
make master
# Output: build/master.pdf

# Quick single-pass build (fast, no cross-references)
make quick

# Clean build artifacts (keep PDFs)
make clean

# Full clean including PDFs
make distclean
```

Requires: `texlive-latex-extra`, `texlive-pictures`, `latexmk`, `texlive-fonts-recommended` (all installed).

Compiler: `pdflatex` via `latexmk`. Build output goes to `build/`.

## Folder-by-Folder Guide

### Root Files

| File | Purpose |
|------|---------|
| `master.tex` | **The master book document.** Includes all chapters via `\input{}`. This is the file that gets compiled into the PDF. The book structure (parts, chapter order) is defined here. |
| `Makefile` | Build system. Wraps `latexmk` with convenient targets (`make master`, `make quick`, `make clean`). |
| `INDEX.md` | Master markdown index linking every topic to its source `.tex` file. Also tracks completion status and links portfolio projects. The single source of truth for "what's in the book." |
| `CLAUDE.md` | This file. Project documentation and guidance for Claude Code. |
| `.gitignore` | Ignores build artifacts, LaTeX temp files, editor files, and `subagents_outputs/`. |

### `00-overview/` -- Part I: The Big Picture

The opening chapter. Sets the stage for the entire knowledge base.

| File | Content |
|------|---------|
| `overview.tex` | The Development Landscape -- what software development and DevOps are, how the pieces fit together, and why this knowledge base exists. |

### `01-foundations/` -- Part II: Foundations

Core skills every developer needs before building anything. The "learn to walk before you run" section.

| File | Content |
|------|---------|
| `terminal-cli.tex` | The Terminal & Command Line -- navigating the filesystem, shell basics, common commands, pipes, redirection. |
| `git-version-control.tex` | Git & Version Control -- repositories, branching, merging, remotes, workflows, collaboration. |
| `programming-fundamentals.tex` | Programming Fundamentals -- variables, control flow, functions, data structures, OOP, paradigms. |
| `environments-package-managers.tex` | Environments & Package Managers -- virtual environments, pip, npm, dependency management, reproducibility. |

### `02-web-development/` -- Part III: Web Development

How the web works and how to build for it. Covers the full frontend-to-database stack.

| File | Content |
|------|---------|
| `how-the-web-works.tex` | How the Web Works -- HTTP, DNS, client-server model, request/response cycle. |
| `frontend.tex` | Frontend Development -- HTML, CSS, JavaScript, React, component architecture, state management. |
| `backend.tex` | Backend Development -- servers, frameworks (Flask, Express, FastAPI), request handling, middleware. |
| `apis.tex` | APIs -- REST, GraphQL, API design, versioning, documentation, authentication patterns. |
| `databases.tex` | Databases -- relational (SQL, PostgreSQL), NoSQL, schema design, queries, indexing, ORMs. |
| `authentication.tex` | Authentication & Authorization -- sessions, tokens, JWT, OAuth, RBAC, security best practices. |

### `03-devops/` -- Part IV: DevOps & Cloud

The operational side of software. How code gets from a laptop to production.

| File | Content |
|------|---------|
| `cicd.tex` | CI/CD -- continuous integration, continuous delivery, pipelines, GitHub Actions, automated testing. |
| `docker.tex` | Docker & Containers -- images, containers, Dockerfiles, docker-compose, multi-stage builds, registries. |
| `kubernetes.tex` | Kubernetes -- pods, deployments, services, ingress, config maps, helm, cluster architecture. |
| `cloud-providers.tex` | Cloud Providers -- AWS, GCP, Azure, core services, pricing models, the shared responsibility model. |
| `infrastructure-as-code.tex` | Infrastructure as Code -- Terraform, Ansible, declarative vs imperative, state management, modules. |
| `monitoring-observability.tex` | Monitoring & Observability -- metrics, logs, traces, Prometheus, Grafana, alerting, SLIs/SLOs. |

### `04-production/` -- Part V: Production & Scale

What it takes to keep systems running reliably at scale.

| File | Content |
|------|---------|
| `security.tex` | Security -- OWASP top 10, TLS, secrets management, vulnerability scanning, supply chain security. |
| `performance.tex` | Performance -- profiling, caching, CDNs, database optimization, load testing, benchmarking. |
| `reliability-sre.tex` | Reliability & SRE -- SLOs/SLAs, error budgets, incident management, postmortems, chaos engineering. |
| `networking.tex` | Networking Fundamentals -- TCP/IP, DNS deep dive, load balancers, firewalls, VPNs, service mesh. |

### `05-software-engineering/` -- Part VI: Software Engineering Practice

How professionals write and organize code in teams.

| File | Content |
|------|---------|
| `design-patterns.tex` | Design Patterns -- creational, structural, behavioral patterns, when to use them, real-world examples. |
| `architecture.tex` | Software Architecture -- monoliths, microservices, event-driven, layered, hexagonal, trade-offs. |
| `testing.tex` | Testing -- unit, integration, e2e, TDD, mocking, coverage, testing pyramid, property-based testing. |
| `agile-workflows.tex` | Agile Workflows & Team Practices -- Scrum, Kanban, sprints, code review, estimation, retrospectives. |

### `shared/` -- Shared Resources

| File | Purpose |
|------|---------|
| `devops-notes.sty` | **The custom LaTeX style package.** All visual design lives here: color palette (deep blue primary), tcolorbox environments (`concept`, `practical`, `deepdive`, `warning`, `tip`), code listing styles, chapter headers, the `versus` comparison table, `\keyterm{}` macro. Every `.tex` file uses this. Change design here, not in individual chapters. |

### `build/` -- Build Output

| File | Purpose |
|------|---------|
| `master.pdf` | The compiled book. Generated by `make master`. This is the final deliverable -- the 100-page PDF knowledge base. |
| `*.aux`, `*.log`, etc. | LaTeX intermediate files. Cleaned with `make clean`. |

### `portfolio-projects/` -- Portfolio Project Designs

Three ambitious project blueprints designed for building after completing the knowledge base. Each has a comprehensive document with architecture diagrams, phased roadmaps, tech stack justification, and interview narratives.

| File | Project | Domain |
|------|---------|--------|
| `project-1-actuarial-fintech.md` | **RiskForge** -- Open-source insurance pricing API with dual-model explainability (GLM + LightGBM + SHAP). | Actuarial + ML Engineering |
| `project-2-fullstack-platform.md` | **ScenarioForge** -- Open-source economic scenario generator (Hull-White, GBM, Cholesky correlation, progressive WebSocket rendering). | Actuarial + Full-Stack |
| `project-3-devops-platform.md` | **Kestrel** -- Self-healing Kubernetes platform (chaos engineering + automated remediation via custom operators). | Pure DevOps/Infrastructure |
| `README.md` | Summary of all three projects and how they complement each other as a portfolio. |

**Portfolio narrative:** RiskForge proves "I can build it," ScenarioForge proves "I can ship it end-to-end," Kestrel proves "I can keep it running." Two projects leverage actuarial domain knowledge; one is purely technical.

### `subagents_outputs/` -- Agent Working Files (gitignored)

Intermediate outputs from Claude Code subagent workflows. Not source material -- these are working artifacts.

| Subfolder | Content |
|-----------|---------|
| `portfolio-brainstorm/` | 9 files from the 3-sub-team brainstorm process: `{alpha,beta,gamma}-{ideation,technical,refined}.md`. Each captures one phase of one sub-team's work. |
| `tutor_build/` | Deep-dive reports from the actuarial tutor skill (if used). |

These are gitignored because they're generated, not curated. The final curated output lives in `portfolio-projects/`.

## Content Conventions

Each chapter uses three custom tcolorbox environments for layered depth:

- `\begin{concept}` (blue) -- Mental models, the "why" and "what"
- `\begin{practical}` (orange) -- Hands-on commands and examples
- `\begin{deepdive}` (gray) -- Technical internals, advanced content

Additional boxes: `\begin{warning}`, `\begin{tip}`.

Inline key terms: `\keyterm{word}` renders bold + primary color.

Code listings use `\lstlisting` with predefined languages: `bash`, `yaml`, `dockerfile`, `Python`, `SQL`.

Comparison tables use the `versus` environment: `\begin{versus}{Left Title}{Right Title}`.

## Adding New Content

1. Create a `.tex` file in the appropriate folder
2. Add `\input{folder/filename}` to `master.tex` in the correct Part
3. Update `INDEX.md` with the new entry
4. Use the existing box environments (`concept`, `practical`, `deepdive`) for consistent styling
5. Run `make master` to verify compilation

## LaTeX Style Modifications

All styling is centralized in `shared/devops-notes.sty`. Color palette, box designs, chapter headers, code listing styles -- change them there, not in individual `.tex` files.

## Subagent Outputs

Per user preference, subagent research/outputs go to `subagents_outputs/` (gitignored).
