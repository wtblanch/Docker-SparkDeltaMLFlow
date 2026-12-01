# Spark + Delta Lake + MLflow

This repository provides a small Docker Compose environment for local experiments with Apache Spark 3.5.1, Delta Lake 3.2.0, JupyterLab, and MLflow 3.18.0. It uses the digest-pinned Jupyter PySpark notebook image `quay.io/jupyter/pyspark-notebook:spark-3.5.1@sha256:4363bb864ab09497cdb47c608dd4810269474712aef4e5474eef492211562ffe`.

During the image build, MLflow is installed with mamba from conda-forge. The Delta Spark, Delta Storage, and ANTLR runtime jars are downloaded from Maven Central with Python `urllib` and preloaded into Spark. Therefore, neither Delta jars nor MLflow require the PyPI wheel CDN (`files.pythonhosted.org`) at build time.

This environment is not an Azure Databricks clone. It does not provide Databricks runtimes, DBFS, Unity Catalog, workspace collaboration, clusters, jobs, or other Databricks-managed services. It is a local, single-node development sandbox.

## Prerequisites

- Docker Engine or Docker Desktop with Docker Compose v2
- At least 4 GB of memory available to Docker
- Ports 4040, 5000, and 8888 available on localhost

## Build and run

From the repository root:

```bash
docker compose build
docker compose up
```

The published services are bound to IPv4 localhost only:

- JupyterLab: http://localhost:8888
- MLflow UI: http://localhost:5000
- Spark UI: http://localhost:4040 while a Spark application is running

JupyterLab starts without token or password authentication for local development. Keep the ports localhost-only and do not expose this stack directly to an untrusted network.

Stop the stack with `Ctrl+C`, then remove its containers if needed:

```bash
docker compose down
```

## Verify the environment

1. Open JupyterLab and run all cells in `work/DeltaTest.ipynb`.
2. Confirm the notebook prints the Spark version and displays rows 0 through 4 from a Delta table.
3. Confirm it reports an MLflow artifact URI without an error.
4. Open the MLflow UI and verify the `local-delta-test` experiment and a completed run.
5. While a Spark session is active, open the Spark UI and verify the `DeltaTest` application is listed.

Optional command-line checks:

```bash
docker compose ps
docker compose logs mlflow
docker compose exec spark-delta start.sh python -c "import pyspark, mlflow; print('Python packages loaded')"
```

## Configuration

`docker-compose.yml` defines two services that reuse the same `docker-spark-delta-env:local` image. Only `spark-delta` declares a build:

- `spark-delta` runs JupyterLab and creates the notebook's local Spark session.
- `mlflow` runs an MLflow tracking server backed by SQLite.

The Spark container receives `MLFLOW_TRACKING_URI=http://mlflow:5000`, so notebook code uses Compose DNS instead of a loopback client address. MLflow listens on all container interfaces, while Docker publishes its UI only on `127.0.0.1`. To prevent DNS rebinding, MLflow's trusted-host list is restricted to the local and Compose service addresses used by this stack (`mlflow`, `mlflow:5000`, `localhost`, `localhost:5000`, `127.0.0.1`, and `127.0.0.1:5000`); arbitrary external hosts are not accepted. The MLflow service healthcheck queries its local `/health` endpoint and overrides the base Jupyter image's healthcheck.

The `work/` directory is bind-mounted into both containers at `/home/jovyan/work`. Code and notebook edits in that directory are therefore shared directly with the host.

## Repository behavior and generated state

Running the notebook creates local state:

- `work/delta-table/`: the Delta Lake table tested by the notebook
- `work/mlflow/mlflow.db`: MLflow experiment metadata stored in SQLite
- `work/mlflow/artifacts/`: MLflow run artifacts
- `work/.ipynb_checkpoints/`: Jupyter checkpoint files

These paths are ignored by Git. They persist across `docker compose down` and are removed only when deleted from the host `work/` directory. This also means the MLflow database and artifact files survive normal container replacement.

To force a full image rebuild:

```bash
docker compose build --no-cache
```

Rebuild without recreating containers does not itself replace a running container; follow it with `docker compose up --force-recreate`.
