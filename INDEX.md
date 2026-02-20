# Dev & Ops: From Zero to Production

**Master Index** -- All topics, all files.
Compiled PDF: [`build/master.pdf`](build/master.pdf)

---

## Part I: The Big Picture
| Topic | Source | Status |
|-------|--------|--------|
| The Development Landscape | [`00-overview/overview.tex`](00-overview/overview.tex) | Complete |

## Part II: Foundations
| Topic | Source | Status |
|-------|--------|--------|
| The Terminal & Command Line | [`01-foundations/terminal-cli.tex`](01-foundations/terminal-cli.tex) | Complete |
| Git & Version Control | [`01-foundations/git-version-control.tex`](01-foundations/git-version-control.tex) | Complete |
| Programming Fundamentals | [`01-foundations/programming-fundamentals.tex`](01-foundations/programming-fundamentals.tex) | Complete |
| Environments & Package Managers | [`01-foundations/environments-package-managers.tex`](01-foundations/environments-package-managers.tex) | Complete |

## Part III: Web Development
| Topic | Source | Status |
|-------|--------|--------|
| How the Web Works | [`02-web-development/how-the-web-works.tex`](02-web-development/how-the-web-works.tex) | Complete |
| Frontend Development | [`02-web-development/frontend.tex`](02-web-development/frontend.tex) | Complete |
| Backend Development | [`02-web-development/backend.tex`](02-web-development/backend.tex) | Complete |
| APIs | [`02-web-development/apis.tex`](02-web-development/apis.tex) | Complete |
| Databases | [`02-web-development/databases.tex`](02-web-development/databases.tex) | Complete |
| Authentication & Authorization | [`02-web-development/authentication.tex`](02-web-development/authentication.tex) | Complete |

## Part IV: DevOps & Cloud
| Topic | Source | Status |
|-------|--------|--------|
| CI/CD | [`03-devops/cicd.tex`](03-devops/cicd.tex) | Complete |
| Docker & Containers | [`03-devops/docker.tex`](03-devops/docker.tex) | Complete |
| Kubernetes | [`03-devops/kubernetes.tex`](03-devops/kubernetes.tex) | Complete |
| Cloud Providers | [`03-devops/cloud-providers.tex`](03-devops/cloud-providers.tex) | Complete |
| Infrastructure as Code | [`03-devops/infrastructure-as-code.tex`](03-devops/infrastructure-as-code.tex) | Complete |
| Monitoring & Observability | [`03-devops/monitoring-observability.tex`](03-devops/monitoring-observability.tex) | Complete |

## Part V: Production & Scale
| Topic | Source | Status |
|-------|--------|--------|
| Security | [`04-production/security.tex`](04-production/security.tex) | Complete |
| Performance | [`04-production/performance.tex`](04-production/performance.tex) | Complete |
| Reliability & SRE | [`04-production/reliability-sre.tex`](04-production/reliability-sre.tex) | Complete |
| Networking Fundamentals | [`04-production/networking.tex`](04-production/networking.tex) | Complete |

## Part VI: Software Engineering Practice
| Topic | Source | Status |
|-------|--------|--------|
| Design Patterns | [`05-software-engineering/design-patterns.tex`](05-software-engineering/design-patterns.tex) | Complete |
| Software Architecture | [`05-software-engineering/architecture.tex`](05-software-engineering/architecture.tex) | Complete |
| Testing | [`05-software-engineering/testing.tex`](05-software-engineering/testing.tex) | Complete |
| Agile Workflows & Team Practices | [`05-software-engineering/agile-workflows.tex`](05-software-engineering/agile-workflows.tex) | Complete |

---

## Portfolio Projects

Ambitious project designs applying the knowledge base to real-world engineering challenges.

| Project | Source | Domain |
|---------|--------|--------|
| RiskForge -- Insurance Pricing API | [`portfolio-projects/project-1-actuarial-fintech.md`](portfolio-projects/project-1-actuarial-fintech.md) | Actuarial + ML |
| ScenarioForge -- Economic Scenario Generator | [`portfolio-projects/project-2-fullstack-platform.md`](portfolio-projects/project-2-fullstack-platform.md) | Actuarial + Full-Stack |
| Kestrel -- Self-Healing Infrastructure | [`portfolio-projects/project-3-devops-platform.md`](portfolio-projects/project-3-devops-platform.md) | DevOps/Infrastructure |
| Portfolio Overview | [`portfolio-projects/README.md`](portfolio-projects/README.md) | Summary |

---

## Building the PDF

```bash
# Full book (with cross-references)
make master

# Quick single-pass build
make quick

# Clean build artifacts
make clean
```
