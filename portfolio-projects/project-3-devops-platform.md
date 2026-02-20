# Project: Kestrel -- Self-Healing Infrastructure Platform

> "Break it. Watch it. Heal it."

---

## Vision & Pitch

Kestrel is a lightweight chaos engineering and self-healing platform for Kubernetes. It injects controlled failures into your workloads and automatically remediates them using declarative recovery policies -- the same operator pattern that Kubernetes itself uses internally.

**The elevator pitch:**
Most portfolio projects prove you can deploy something to Kubernetes. Kestrel proves you can *break* it on purpose, *watch* the failure propagate through real-time observability, and *heal* it automatically without human intervention. It's the failure-recovery lifecycle that production SRE teams spend years building, distilled into a single platform you built from scratch.

**The portfolio signal:**
"I think about failure before it happens. I build the systems that keep production running at 3 AM so humans don't have to."

---

## Why This Project Is Ambitious & Unique

### What makes it stand out

1. **It goes beyond the happy path.** Every DevOps portfolio project shows deployment. Kestrel shows what happens *after* deployment, when things go wrong. This is the gap between junior and senior infrastructure thinking.

2. **You're building Kubernetes primitives, not using them.** Custom Resource Definitions, reconciliation loops, operator controllers -- these are the mechanisms Kubernetes itself is built from. Building them demonstrates understanding of the platform's core architecture, not just its CLI surface.

3. **Chaos engineering is rare in portfolios.** Tools like Chaos Monkey and LitmusChaos exist at enterprise scale, but building a cohesive platform that combines fault injection + observability + automated remediation in one opinionated tool is genuinely novel. Interviewers notice novelty.

4. **It's a statement about testing philosophy.** The entire project embodies "hope is not a strategy." It proves you think about resilience, blast radius, failure domains, and graceful degradation -- the vocabulary of production-grade infrastructure.

5. **It differentiates from the other portfolio projects.** While other projects demonstrate API design, dashboards, and full-stack development, Kestrel demonstrates pure infrastructure depth. There's no overlap -- it fills a completely different skill signal.

### What an interviewer sees

| Signal | What it communicates |
|---|---|
| Kubernetes operators from scratch | "Understands platform internals, not just kubectl" |
| CRDs and reconciliation loops | "Thinks in distributed systems patterns" |
| Chaos engineering | "Tests failure paths, not just happy paths" |
| Automated remediation | "Builds self-operating systems" |
| Prometheus/Grafana observability | "Instruments and monitors real infrastructure" |
| Cooldowns and backoff logic | "Handles the edge cases that break naive automation" |

---

## Prerequisites & Skills You'll Build

### What you should know before starting

| Prerequisite | Level needed | Where to learn |
|---|---|---|
| Python (intermediate) | Comfortable with classes, decorators, async | You already know this from other projects |
| Docker fundamentals | Build images, docker-compose, networking basics | Docker Getting Started docs |
| Kubernetes basics | Pods, Deployments, Services, namespaces, `kubectl` | Kubernetes docs, "Kubernetes in Action" Ch 1-6 |
| YAML | Comfortable reading/writing structured configs | Learned alongside Kubernetes |
| Git + GitHub Actions basics | Branching, PRs, basic workflow files | Already used in other projects |

### Skills you'll build during this project

| Skill | Why it matters | Where in the project |
|---|---|---|
| **Kubernetes Operator pattern** | How every major k8s extension works (Istio, Prometheus Operator, Cert-Manager) | Core of the entire project |
| **Custom Resource Definitions** | Extending Kubernetes with your own resource types | ChaosExperiment + RecoveryPolicy CRDs |
| **Reconciliation loops** | The fundamental distributed systems pattern behind Kubernetes | Injector and Healer controllers |
| **Prometheus metrics design** | Instrumenting applications, writing PromQL, alerting rules | Custom metrics exporter |
| **Grafana dashboard design** | Operational visibility, telling a story with data | Failure/recovery timeline dashboards |
| **Helm chart authoring** | Packaging Kubernetes applications for distribution | Kestrel deployment chart |
| **Distributed systems thinking** | Race conditions, eventual consistency, feedback loops | Healer controller timing and cooldowns |
| **Chaos engineering methodology** | Controlled failure injection, blast radius, experiment design | The entire Kestrel platform |
| **CI for infrastructure** | Running Kubernetes in CI, integration testing against real clusters | GitHub Actions pipeline with k3d |

---

## Technology Stack (with justification)

| Layer | Technology | Why this choice |
|---|---|---|
| **Language** | Python 3.11+ | Kopf framework cuts operator boilerplate dramatically compared to Go/Kubebuilder. For a portfolio project, speed of delivery matters more than runtime performance. The patterns and architecture are what interviewers care about, not the language. |
| **Operator Framework** | Kopf (Python Kubernetes Operator Framework) | Handles CRD watching, reconciliation, and event handling out of the box. Active community, good documentation. Lets you focus on business logic rather than plumbing. |
| **Local Cluster** | k3d (k3s in Docker) | Lighter than Kind, faster startup, better Docker integration. Single command to create/destroy clusters. Zero cloud cost. |
| **Observability** | Prometheus + Grafana (deployed via Helm) | Industry standard. Prometheus provides the metrics pipeline and alerting that the Healer depends on. Grafana dashboards are the demo centerpiece -- visually compelling proof the system works. |
| **Fault Injection** | Python `kubernetes` client library | Direct Kubernetes API calls for pod deletion and resource limit manipulation. No extra frameworks needed -- keeps the dependency surface small and the implementation transparent. |
| **Target Workloads** | Simple Flask/FastAPI HTTP services | Trivially simple apps (`/health` and `/version` endpoints). The sophistication is in the platform, not the workload. Complex target apps would distract from Kestrel itself. |
| **Packaging** | Helm charts | Standard Kubernetes packaging for deploying Kestrel and its dependencies. Shows Helm proficiency and makes the project installable with a single command. |
| **CI/CD** | GitHub Actions | Build, lint, type-check, unit test, and run integration tests (spin up k3d in CI, deploy Kestrel, run a chaos experiment, verify recovery). |
| **Container Registry** | GitHub Container Registry (ghcr.io) | Free, integrated with GitHub Actions, no configuration overhead. |
| **Testing** | pytest + k3d-based integration tests | Unit tests for controller logic and decision-making. Integration tests run against a real local cluster to verify end-to-end behavior. |

---

## Architecture Overview

### High-Level System Diagram

```
                          +---------------------+
                          |   Git Repository    |
                          | (ChaosExperiment &  |
                          |  RecoveryPolicy     |
                          |  YAML manifests)    |
                          +----------+----------+
                                     |
                               kubectl apply
                               (or GitOps)
                                     |
                                     v
+========================================================================+
|                     Kubernetes Cluster (k3d)                           |
|                                                                        |
|  +---------------------------+    +---------------------------+        |
|  |   ChaosExperiment CRD    |    |   RecoveryPolicy CRD     |        |
|  |                           |    |                           |        |
|  |  - target (label selector)|    |  - trigger (PromQL query)|        |
|  |  - fault type (pod-kill,  |    |  - target (label selector)|       |
|  |    resource-stress)       |    |  - action (restart,      |        |
|  |  - schedule (once/cron)   |    |    scale-up, rollback)   |        |
|  |  - duration               |    |  - cooldown period       |        |
|  +------------+--------------+    +------------+--------------+        |
|               |                                |                       |
|               v                                v                       |
|  +------------+--------------+    +------------+--------------+        |
|  |  INJECTOR CONTROLLER     |    |  HEALER CONTROLLER        |        |
|  |  (Kopf Operator)         |    |  (Kopf Operator)          |        |
|  |                           |    |                           |        |
|  |  Watches ChaosExperiment  |    |  Polls Prometheus for     |        |
|  |  CRs. On create/schedule: |    |  alert conditions.        |        |
|  |                           |    |  Matches against          |        |
|  |  1. Resolve target pods   |    |  RecoveryPolicy CRs.      |        |
|  |  2. Apply fault (delete   |    |  Executes remediation:    |        |
|  |     pod, stress CPU/mem)  |    |                           |        |
|  |  3. Update CR status      |    |  1. Check cooldown        |        |
|  |  4. Export metrics        |    |  2. Execute action        |        |
|  +------------+--------------+    |  3. Update CR status      |        |
|               |                    |  4. Export metrics        |        |
|               v                    +------------+--------------+        |
|  +------------+--------------+                 ^                       |
|  |  TARGET WORKLOADS        |                  |                       |
|  |  (sample microservices)   |    Prometheus    |                       |
|  |                           |    alerts/query  |                       |
|  |  Flask/FastAPI services   |                  |                       |
|  |  - /health endpoint       +---metrics------->+                      |
|  |  - /version endpoint      |    (scrape)      |                      |
|  +---------------------------+    +-------------+-----------+          |
|                                   |  PROMETHEUS              |         |
|                                   |  + custom metrics        |         |
|                                   |    exporter              |         |
|                                   |                          |         |
|                                   |  Metrics collected:      |         |
|                                   |  - kestrel_experiments   |         |
|                                   |  - kestrel_pod_restarts  |         |
|                                   |  - kestrel_recoveries    |         |
|                                   +-------------+------------+         |
|                                                 |                      |
|                                                 v                      |
|                                   +-------------+------------+         |
|                                   |  GRAFANA                 |         |
|                                   |                          |         |
|                                   |  Dashboards:             |         |
|                                   |  - Experiment timeline   |         |
|                                   |  - Pod health heatmap    |         |
|                                   |  - Recovery action log   |         |
|                                   |  - Cluster health overview|        |
|                                   +--------------------------+         |
+========================================================================+
```

### Control Loop Detail

```
                    The Kestrel Control Loop
                    ========================

  USER DECLARES            INJECTOR ACTS           SYSTEM RESPONDS
  (desired chaos)          (applies fault)         (Kubernetes + Kestrel)

  ChaosExperiment    -->   Delete pod       -->   K8s restarts pod
  YAML applied             (via k8s API)          (if ReplicaSet)
       |                        |                       |
       |                        |                       v
       |                        |                 Metrics change:
       |                        |                 - restart count up
       |                        |                 - error rate spikes
       |                        |                       |
       |                        |                       v
       |                        |                 Prometheus detects
       |                        |                 threshold breach
       |                        |                       |
       |                        |                       v
       |                        |                 HEALER CONTROLLER
       |                        |                 matches RecoveryPolicy
       |                        |                       |
       |                        |                       v
       |                        |                 Execute recovery:
       |                        |                 restart / scale / rollback
       |                        |                       |
       |                        |                       v
       |                        |                 Update RecoveryPolicy
       |                        |                 status + start cooldown
       |                        |                       |
       v                        v                       v
  +---------------------------------------------------------+
  |              GRAFANA DASHBOARD                          |
  |  Shows the full timeline: injection --> degradation     |
  |  --> detection --> recovery --> stabilization            |
  +---------------------------------------------------------+
```

### Custom Resource Definitions

**ChaosExperiment** -- defines what to break:

```yaml
apiVersion: kestrel.io/v1alpha1
kind: ChaosExperiment
metadata:
  name: kill-payment-service
  namespace: default
spec:
  target:
    selector:
      matchLabels:
        app: payment-service
    kind: Pod
  fault:
    type: pod-kill          # pod-kill | resource-stress
    count: 1                # how many pods to affect
  schedule:
    type: once              # once | interval | cron
  duration: "30s"           # fault duration (for resource-stress)
  dryRun: false
status:
  phase: Running            # Pending | Running | Completed | Failed
  lastExecution: "2026-02-20T01:00:00Z"
  executionCount: 3
  history:
    - timestamp: "2026-02-20T01:00:00Z"
      result: Success
      affectedPods: ["payment-service-abc123"]
```

**RecoveryPolicy** -- defines how to heal:

```yaml
apiVersion: kestrel.io/v1alpha1
kind: RecoveryPolicy
metadata:
  name: auto-heal-payment
  namespace: default
spec:
  trigger:
    source: prometheus
    query: 'kestrel_pod_restarts_total{app="payment-service"} > 3'
    evaluationInterval: "15s"
  target:
    selector:
      matchLabels:
        app: payment-service
  action:
    type: restart            # restart | scale-up | rollback
  cooldown: "5m"             # minimum time between recovery actions
  maxRetries: 3
status:
  phase: Active              # Active | Triggered | Cooldown
  lastTriggered: "2026-02-20T01:05:00Z"
  recoveryCount: 2
```

---

## Implementation Roadmap

### Phase 1: Foundation (Weeks 1-2)

**Goal:** A working injector that kills pods on command.

**Deliverables:**

- [ ] **Cluster bootstrap** -- k3d cluster setup script (single command: `make cluster-up`)
  - k3d cluster with 1 server + 2 agent nodes
  - Local container registry for dev images
  - Kubeconfig configured automatically

- [ ] **Observability stack** -- Prometheus + Grafana deployed via Helm
  - `kube-prometheus-stack` Helm chart for Prometheus + Grafana
  - Default Kubernetes metrics dashboards working
  - Port-forward scripts for local access

- [ ] **Sample workload** -- 2-replica Flask/FastAPI service
  - `/health` endpoint (returns 200 or 503 based on configurable state)
  - `/version` endpoint (returns app version for canary testing)
  - Dockerfile + Kubernetes Deployment + Service manifests
  - Deploy to cluster via Helm chart or raw manifests

- [ ] **ChaosExperiment CRD** -- Registered with the cluster
  - CRD YAML definition with OpenAPI validation schema
  - Kopf operator scaffolding (project structure, dependencies, Docker image)
  - `kubectl apply` installs the CRD, `kubectl get chaosexperiments` works

- [ ] **Injector controller** -- Kopf operator watching ChaosExperiment CRs
  - On CR create: resolve target pods via label selector
  - Execute `pod-kill` fault type: delete targeted pod via Kubernetes API
  - Update CR status with execution result and affected pod names
  - Handle errors gracefully (target not found, insufficient permissions)

- [ ] **Demo milestone:** Create a ChaosExperiment CR, watch a pod die, see Kubernetes restart it via its ReplicaSet

**Key technical decisions in this phase:**
- Project structure: `src/kestrel/controllers/`, `src/kestrel/models/`, `charts/kestrel/`
- Use `kopf.on.create` and `kopf.on.update` handlers
- Python `kubernetes` client for all API interactions
- Makefile targets: `cluster-up`, `cluster-down`, `deploy`, `build`

---

### Phase 2: Core Features (Weeks 3-5)

**Goal:** Full observability into chaos experiments, plus the healing loop.

#### Weeks 3-4: Observability

**Deliverables:**

- [ ] **Custom Prometheus metrics exporter**
  - `kestrel_experiments_total` -- counter by experiment name and result (success/failure)
  - `kestrel_pod_restarts_total` -- counter by app label and namespace
  - `kestrel_experiment_duration_seconds` -- histogram of experiment execution time
  - `kestrel_recovery_actions_total` -- counter by action type and result
  - Expose metrics on `/metrics` endpoint, scraped by Prometheus

- [ ] **Grafana dashboards** (provisioned as code via ConfigMap)
  - Experiment timeline panel: when faults were injected, what happened
  - Pod health heatmap: which pods were affected, current status
  - Recovery action log: what actions were taken, success/failure
  - Cluster health overview: replica counts, pod restart rates, error rates

- [ ] **RecoveryPolicy CRD** registered with the cluster
  - CRD YAML definition with OpenAPI validation
  - Trigger specification (Prometheus query + evaluation interval)
  - Action specification (restart, scale-up, rollback)
  - Cooldown and maxRetries fields

- [ ] **Prometheus alerting rules**
  - Alert on high pod restart count
  - Alert on error rate threshold breach
  - Alert on experiment failure
  - Rules deployed as PrometheusRule CRs

- [ ] **Demo milestone:** Run a chaos experiment, watch the failure appear in Grafana in real-time, see Prometheus alerts fire

#### Week 5: Self-Healing

**Deliverables:**

- [ ] **Healer controller** -- Kopf operator watching Prometheus alerts
  - Poll Prometheus API for active alerts matching RecoveryPolicy triggers
  - Alternative: use Prometheus query endpoint to evaluate PromQL expressions directly
  - Match fired alerts/query results against RecoveryPolicy CRs by label selector

- [ ] **Three recovery actions implemented:**
  - `restart` -- Delete the unhealthy pod, let ReplicaSet recreate it. Exponential backoff between retries.
  - `scale-up` -- Increase Deployment replica count temporarily (configurable target replica count). Scale back down after cooldown expires.
  - `rollback` -- Roll back Deployment to previous revision using the Kubernetes rollout API.

- [ ] **Cooldown enforcement**
  - Track last triggered time per RecoveryPolicy
  - Skip recovery if within cooldown window
  - Update RecoveryPolicy status with phase transitions: Active --> Triggered --> Cooldown --> Active

- [ ] **Status updates on RecoveryPolicy CRs**
  - `lastTriggered` timestamp
  - `recoveryCount` counter
  - `history` array with action taken, result, and target pod

- [ ] **Demo milestone:** End-to-end loop -- inject fault --> observe degradation in Grafana --> healer automatically detects and recovers --> see recovery in Grafana. The full "break it, watch it, heal it" cycle.

---

### Phase 3: Production & Polish (Weeks 6-8)

**Goal:** CI pipeline, clean packaging, compelling documentation. Make it portfolio-ready.

**Deliverables:**

- [ ] **GitHub Actions CI pipeline**
  - Lint: `ruff` for code style
  - Type check: `mypy` for static analysis
  - Unit tests: `pytest` for controller logic, decision functions, metrics
  - Integration test: spin up k3d in CI --> deploy Kestrel --> run a ChaosExperiment --> verify RecoveryPolicy triggers --> assert pod recovery
  - Build and push Docker image to ghcr.io on main branch pushes

- [ ] **Helm chart for one-command deployment**
  - `helm install kestrel charts/kestrel/` deploys the full stack
  - Configurable values: namespace, image tag, Prometheus endpoint, log level
  - Dependencies: kube-prometheus-stack sub-chart or documented prerequisite
  - Chart tested with `helm lint` and `helm template`

- [ ] **Comprehensive README**
  - Project overview and motivation (why chaos engineering matters)
  - Architecture diagram (the ASCII diagrams from this document, cleaned up)
  - Quick-start guide: 3 commands from clone to working demo
    1. `make cluster-up` (creates k3d cluster with monitoring)
    2. `make deploy` (installs Kestrel + sample workloads)
    3. `make demo` (runs a chaos experiment and shows recovery)
  - CRD reference documentation (all fields explained with examples)
  - Screenshots of Grafana dashboards showing the failure/recovery timeline
  - Demo recording (GIF or video of the end-to-end cycle)

- [ ] **Code quality pass**
  - Docstrings on public APIs and controller handlers
  - Type annotations on all function signatures
  - Clean separation of concerns: controllers / models / metrics / utils
  - Error handling: graceful failures, meaningful log messages

- [ ] **Second fault type: `resource-stress`**
  - Apply CPU/memory resource limit pressure to target pods
  - Demonstrates a more nuanced fault type beyond simple pod deletion
  - Recovery via scale-up or restart based on RecoveryPolicy

---

## Key Technical Challenges & How to Solve Them

### 1. Building a Kubernetes Operator with Kopf

**The challenge:** The operator pattern (watch resources, reconcile state, take action) is the core of the project. Getting it right means understanding how Kubernetes controllers work at a fundamental level.

**How to solve it:**
- Start with the Kopf tutorial: a minimal operator that prints when a CR is created/updated/deleted.
- Add one capability at a time: first watch, then act (delete pod), then update status.
- Use `kopf.on.create`, `kopf.on.update`, and `kopf.on.timer` handlers for different trigger types.
- Test with `kopf run` locally against your k3d cluster -- fast feedback loop.
- Read the Kubernetes `client-go` or `kubernetes` Python client docs for API interactions.

**Key insight:** An operator is just a long-running process that watches the Kubernetes API for changes and reacts. Strip away the jargon and it's an event-driven state machine.

### 2. CRD Design and Validation

**The challenge:** Designing CRDs that are expressive enough to be useful but simple enough to implement in the MVP timeframe. OpenAPI validation schemas enforce field types and required fields.

**How to solve it:**
- Start with the minimal CRD fields shown in this document. Resist the urge to add fields speculatively.
- Use the OpenAPI v3 schema in the CRD definition to validate user input at admission time.
- Version the CRD API (`v1alpha1`) to signal that the schema will evolve.
- Test CRDs by applying invalid YAML and confirming Kubernetes rejects it.

### 3. Prometheus Integration for the Healer

**The challenge:** The healer controller needs to evaluate PromQL queries against Prometheus to decide when to trigger recovery. This requires polling, threshold evaluation, and mapping alerts to RecoveryPolicy CRs.

**How to solve it:**
- Use the Prometheus HTTP API (`/api/v1/query`) to evaluate PromQL expressions.
- Poll on the `evaluationInterval` specified in the RecoveryPolicy CR (default 15s).
- When a query returns a value above the threshold, trigger the corresponding recovery action.
- Alternative approach: use Prometheus Alertmanager webhook to push alerts to the healer (more event-driven but adds complexity).
- Start with the polling approach -- it's simpler, easier to debug, and sufficient for the portfolio.

### 4. Preventing Recovery Action Thrashing

**The challenge:** Without safeguards, the healer will detect the same issue repeatedly and trigger recovery actions in a tight loop (kill pod, pod restarts, still unhealthy, kill pod again...).

**How to solve it:**
- **Cooldown period:** After a recovery action, the healer ignores that RecoveryPolicy for the cooldown duration (stored in CR status).
- **Max retries:** After N recovery attempts, mark the RecoveryPolicy as `Failed` and stop trying. Surface this in metrics and dashboard.
- **Exponential backoff:** For the `restart` action, increase the delay between retries: 30s, 1m, 2m, 5m.
- Store all timing state in the RecoveryPolicy CR status so it survives healer restarts.

### 5. Testing Non-Deterministic Infrastructure

**The challenge:** Chaos experiments and recovery actions involve timing, eventual consistency, and state that converges over time. Traditional assertions (`assertEqual`) don't work well.

**How to solve it:**
- Use **polling assertions** with timeouts: "within 60 seconds, the pod count should return to 2."
- Python `tenacity` library for retry-with-timeout patterns in tests.
- Separate unit tests (pure logic, fast, deterministic) from integration tests (real cluster, slower, eventually-consistent).
- Integration tests run in CI against a fresh k3d cluster created per test run.
- Accept that some tests will be flaky and document the retry strategy.

### 6. Local k3d Cluster Resource Management

**The challenge:** Running Kubernetes + Prometheus + Grafana + sample workloads + Kestrel operators on a local machine can be resource-hungry.

**How to solve it:**
- Use k3d over Kind -- significantly lighter resource footprint.
- Limit Prometheus retention to 1 hour for local dev (no need for historical data during development).
- Use resource requests/limits on all workloads to prevent OOM kills.
- Document minimum system requirements (8GB RAM recommended, 4 CPU cores).
- Provide a `make cluster-down` target for clean teardown.

---

## Alternative Paths & Variations

### If Kestrel stalls: Pivot to Conduit (GitOps Progressive Delivery)

**Trigger:** If by end of week 3, the Kopf operator is not reliably watching CRDs and executing pod kills.

**Why it works:** The k3d cluster setup, Prometheus/Grafana deployment, and Helm chart work from Kestrel Phases 1-2 transfer directly. The pivot adds Argo CD + Argo Rollouts + Linkerd on top of the existing infrastructure. No work is wasted.

**Conduit MVP:** GitOps deployment (Argo CD) + canary rollouts (Argo Rollouts + Linkerd traffic splitting) + custom deployment health dashboard (React). The custom dashboard and multi-signal canary analysis (error rate + latency percentiles + saturation scoring) are the differentiators that prevent "I just installed Argo CD" perception.

### Variation: Go instead of Python

If you want to maximize alignment with the Kubernetes ecosystem (where Go is dominant), use Go + Kubebuilder instead of Python + Kopf. This increases the learning curve and development time significantly but produces a project that is more idiomatic for the CNCF ecosystem. Only choose this if you're comfortable with Go or willing to invest 2+ extra weeks.

### Variation: Network-level chaos (stretch goal)

After the MVP, add network fault injection: introduce latency, packet loss, or partition between services using Kubernetes NetworkPolicy manipulation or a sidecar proxy. This dramatically increases the project's depth and demonstrates understanding of network-level failure modes. Only pursue if the core MVP is complete and stable.

### Variation: Web dashboard instead of Grafana-only

Replace or supplement Grafana with a custom web dashboard (React) that shows Kestrel-specific views: active experiments, recovery policy status, experiment history timeline. This adds frontend work but produces a more polished, self-contained demo. Consider this if you want to demonstrate full-stack capability within the DevOps project.

### Variation: Multi-cluster chaos

Extend Kestrel to manage chaos experiments across multiple k3d clusters, simulating multi-region or multi-environment chaos. This demonstrates federation and cross-cluster coordination. Very ambitious -- only for after the core MVP.

---

## Recommendations (tools, resources, learning order)

### Learning Order

Follow this sequence to build knowledge incrementally. Each step builds on the previous.

1. **Kubernetes fundamentals** (1-2 days if not already comfortable)
   - Create a k3d cluster, deploy a simple app, expose with a Service
   - Understand Pods, Deployments, ReplicaSets, Services, namespaces
   - Practice `kubectl` commands until they're second nature

2. **Helm basics** (half day)
   - Install a Helm chart (e.g., `kube-prometheus-stack`)
   - Create a minimal chart for your sample app
   - Understand values.yaml, templates, dependencies

3. **Prometheus + Grafana** (1 day)
   - Understand the scrape-store-query model
   - Write basic PromQL queries
   - Build a simple Grafana dashboard from Prometheus data
   - Create a Prometheus alerting rule

4. **Kopf framework** (1-2 days)
   - Follow the Kopf getting-started tutorial
   - Build a toy operator that watches a custom resource and prints events
   - Understand handlers: `on.create`, `on.update`, `on.delete`, `on.timer`
   - Deploy the operator to your k3d cluster

5. **Build Kestrel** (follow the Implementation Roadmap)

### Essential Resources

| Resource | What it gives you |
|---|---|
| [Kopf documentation](https://kopf.readthedocs.io/) | Official operator framework docs. Start here for all operator questions. |
| [Kubernetes Python client](https://github.com/kubernetes-client/python) | API for pod deletion, deployment scaling, all k8s operations from Python. |
| [k3d documentation](https://k3d.io/) | Local cluster setup. The "Quick Start" page is all you need. |
| [Prometheus documentation](https://prometheus.io/docs/) | PromQL reference, HTTP API for querying metrics programmatically. |
| [Programming Kubernetes (O'Reilly)](https://www.oreilly.com/library/view/programming-kubernetes/) | Deep dive into operators, CRDs, and the controller pattern. The conceptual foundation. |
| [Chaos Engineering (O'Reilly)](https://www.oreilly.com/library/view/chaos-engineering/) | The philosophy and methodology. Understand *why* before building *what*. |

### Development Environment

| Tool | Purpose |
|---|---|
| k3d | Local Kubernetes cluster |
| Docker | Container runtime for k3d and image builds |
| kubectl | Kubernetes CLI |
| Helm | Chart installation and management |
| Python 3.11+ | Operator development |
| pytest | Testing framework |
| ruff | Linting |
| mypy | Type checking |
| Make | Build automation (cluster-up, deploy, test, demo) |

### Makefile Targets (recommended)

```makefile
cluster-up:       # Create k3d cluster + deploy Prometheus/Grafana
cluster-down:     # Destroy k3d cluster
build:            # Build Kestrel Docker image
deploy:           # Deploy Kestrel + sample workloads to cluster
undeploy:         # Remove Kestrel from cluster
test-unit:        # Run pytest unit tests
test-integration: # Run integration tests against live cluster
demo:             # Run the end-to-end chaos/recovery demo
lint:             # Run ruff + mypy
```

---

## Why This Matters for Your Portfolio

### The narrative arc across three projects

Your portfolio tells a complete story:

1. **Project 1 (Actuarial/Fintech):** "I solve domain-specific problems with data and software." -- demonstrates analytical thinking, domain expertise, and application development.

2. **Project 2 (Full-Stack Platform):** "I build production-quality applications end to end." -- demonstrates system design, API architecture, frontend/backend integration, and user-facing product thinking.

3. **Project 3 (Kestrel):** "I keep those applications running." -- demonstrates infrastructure depth, operational maturity, and the production mindset that separates deployment from operation.

Together, they answer every dimension an interviewer evaluates: Can you build it? Can you ship it? Can you keep it running?

### What Kestrel specifically proves

| Interviewer question | What Kestrel demonstrates |
|---|---|
| "How do you handle production failures?" | You don't just handle them -- you engineer systems to detect and recover automatically. |
| "Tell me about a complex system you built" | A multi-controller platform with custom Kubernetes resources, metrics pipelines, and automated remediation loops. |
| "How do you test infrastructure?" | Chaos experiments as code, CI pipelines that spin up real clusters, eventually-consistent assertion patterns. |
| "What's your approach to observability?" | Prometheus metrics design, Grafana dashboards that tell a story, alerting rules that drive automated action. |
| "How do you think about reliability?" | Cooldowns, backoff, blast radius, failure domains, dry-run mode -- the vocabulary of SRE. |

### The interview story

> "I built Kestrel because I wanted to understand the pattern at the heart of Kubernetes -- the reconciliation loop. Every controller in the Kubernetes ecosystem, from the Deployment controller to Istio to Cert-Manager, is built on the same idea: watch desired state, compare to actual state, take action to converge. By building my own operator that declares failure scenarios and recovery policies as custom resources, I learned that pattern from the inside out.
>
> The most interesting challenge was the healer controller -- it needs to query Prometheus for anomaly signals, match them against recovery policies, and execute remediation, all while respecting cooldown periods to prevent thrashing. It's essentially a distributed control system with feedback loops, and getting the timing right taught me more about distributed systems than any textbook."

---

*This document was compiled from the Gamma sub-team brainstorm (ideation, technical evaluation, and refinement phases) as part of the portfolio design process.*
