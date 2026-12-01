FROM quay.io/jupyter/pyspark-notebook:spark-3.5.1@sha256:4363bb864ab09497cdb47c608dd4810269474712aef4e5474eef492211562ffe

USER root
RUN mamba install --yes --channel conda-forge mlflow=3.18.0 \
    && mamba clean --all --yes

RUN python -c "from pathlib import Path; from urllib.request import urlretrieve; base='https://repo1.maven.org/maven2/'; paths=['io/delta/delta-spark_2.12/3.2.0/delta-spark_2.12-3.2.0.jar', 'io/delta/delta-storage/3.2.0/delta-storage-3.2.0.jar', 'org/antlr/antlr4-runtime/4.9.3/antlr4-runtime-4.9.3.jar']; target=Path('/usr/local/spark/jars'); target.mkdir(parents=True, exist_ok=True); [urlretrieve(base + path, target / Path(path).name) for path in paths]"

USER jovyan
EXPOSE 4040 5000 8888
WORKDIR /home/jovyan/work
