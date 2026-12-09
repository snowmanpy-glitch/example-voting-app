# Example Voting App — DevOps practice

[![CI](https://github.com/snowmanpy-glitch/example-voting-app/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/snowmanpy-glitch/example-voting-app/actions/workflows/ci.yml)

Based on [dockersamples/example-voting-app](https://github.com/dockersamples/example-voting-app),
used as a training ground for learning DevOps.

The application code is kept as-is. All upstream infrastructure (Dockerfiles, compose files,
Swarm stack, Kubernetes manifests, CI workflows, healthcheck scripts) was removed on purpose
and is being rebuilt from scratch, stage by stage.

## Architecture

```
browser ──> vote (Python, :8080) ──> redis ──> worker (.NET) ──> db (Postgres)
browser ──> result (Node.js, :8081) ───────────────────────────────┘
```

| Service | Language | Path      | Image                                         |
|---------|----------|-----------|-----------------------------------------------|
| vote    | Python   | `vote/`   | `ghcr.io/snowmanpy-glitch/voting-vote`        |
| result  | Node.js  | `result/` | `ghcr.io/snowmanpy-glitch/voting-result`      |
| worker  | .NET     | `worker/` | `ghcr.io/snowmanpy-glitch/voting-worker`      |
| redis   | —        | —         | `redis:8-alpine`                              |
| db      | Postgres | —         | `postgres:18-alpine`                          |

`seed-data/` contains a helper that generates test votes.

## Run locally

Requires Docker with the Compose plugin.

```sh
docker compose up -d --build --wait
```

- Vote: http://localhost:8080
- Results: http://localhost:8081

Stop and remove everything, including the database volume:

```sh
docker compose down -v
```

How the stack is set up:

- Own Dockerfiles for each service: multi-stage builds where it makes sense, runtime images
  without build tools, all containers run as a non-root user.
- Two networks: `frontend` for the public services and `backend` (internal, no outside access)
  for redis, db and worker.
- Healthchecks on redis and db; the app services start only after their dependencies are healthy.
- Postgres data is kept in the `db-data` volume.

## CI

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every pull request and on push to `main`:

1. **lint** — hadolint checks each Dockerfile.
2. **build** — builds each image and scans it with Trivy (fails on fixable HIGH/CRITICAL CVEs).
   On `main` the images are pushed to GHCR, tagged with the commit SHA and `latest`.
3. **smoke** — starts the whole stack with `docker compose up --wait`, checks that both pages
   respond, casts a vote and checks that it reaches Postgres.

`main` is protected by a ruleset: changes go through pull requests with passing checks.
Dependabot ([`.github/dependabot.yml`](.github/dependabot.yml)) keeps GitHub Actions,
base images, pip, npm and NuGet dependencies up to date.

## Roadmap

- [x] Stage 1 — Docker: own Dockerfiles, docker-compose, networks, healthchecks
- [x] Stage 2 — CI with GitHub Actions: lint, build, image scan, push to GHCR, smoke test
- [ ] Stage 3 — Azure and CD (in progress): VM on Azure, deploy from GHCR via GitHub Actions with OIDC
- [ ] Stage 4 — Terraform and Ansible
- [ ] Stage 5 — Kubernetes and Helm
- [ ] Stage 6 — Monitoring

## License

Apache 2.0, see [LICENSE](LICENSE). Original application code by
[dockersamples](https://github.com/dockersamples/example-voting-app).
