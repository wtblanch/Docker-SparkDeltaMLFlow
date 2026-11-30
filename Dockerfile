FROM bitnamilegacy/spark:3.5.1-debian-12-r9

USER root
RUN pip install --no-cache-dir delta-spark==3.2.0 mlflow jupyterlab notebook

EXPOSE 4040 5000 8888
WORKDIR /home/jovyan/work
