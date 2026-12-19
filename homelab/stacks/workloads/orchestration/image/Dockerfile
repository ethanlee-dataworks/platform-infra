# Airflow plus what SparkSubmitOperator needs: the Spark provider, a JRE and spark-submit.
# Build on the node with `mise run image:airflow`; keep the tag in values/airflow.yaml.gotmpl in step.
ARG AIRFLOW_VERSION=3.4.1
# Must match the Spark version of data-platform's image: it creates that image's driver pod.
ARG SPARK_VERSION=4.1.1

FROM apache/spark:${SPARK_VERSION}-python3 AS spark

FROM apache/airflow:${AIRFLOW_VERSION}
ARG AIRFLOW_VERSION
ARG SPARK_PROVIDER_VERSION=6.4.0

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends openjdk-21-jre-headless \
 && rm -rf /var/lib/apt/lists/*
COPY --from=spark /opt/spark /opt/spark
ENV SPARK_HOME=/opt/spark
ENV PATH="${PATH}:/opt/spark/bin"

USER airflow
RUN pip install --no-cache-dir "apache-airflow==${AIRFLOW_VERSION}" "apache-airflow-providers-apache-spark==${SPARK_PROVIDER_VERSION}"
