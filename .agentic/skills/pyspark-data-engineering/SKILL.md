---
name: pyspark-data-engineering
description: Build, modify, review, debug, and maintain PySpark and data engineering workloads, including Spark DataFrames, Spark SQL, batch ETL, structured streaming, data quality, partitioning, file formats, orchestration, Delta Lake, pipeline testing, performance tuning, and production troubleshooting.
---

# PySpark Data Engineering

## Purpose

Deliver reliable data pipelines that process data correctly, scale predictably, and are observable in production.

## Use When

- Creating or changing PySpark batch jobs, Spark SQL transformations, DataFrame pipelines, structured streaming jobs, or data ingestion workflows.
- Working with Parquet, ORC, JSON, CSV, Avro, Delta Lake, partitioned datasets, schema evolution, deduplication, joins, aggregations, or window functions.
- Designing data pipeline tests, data quality checks, backfills, idempotent writes, checkpoints, or recovery workflows.
- Debugging Spark failures, skew, shuffles, executor memory errors, serialization issues, slow jobs, schema drift, bad records, or streaming lag.
- Integrating Spark jobs with orchestration systems such as Airflow or managed data platforms.

## Inputs

- Spark, PySpark, Python, Java, and cluster/runtime versions
- Source and target schemas, data volumes, partitioning, file formats, and storage locations
- Batch or streaming requirements, latency expectations, checkpoint locations, and replay/backfill needs
- Existing PySpark code, SQL, job configuration, DAGs, logs, Spark UI evidence, query plans, and failing records
- Data quality rules, SLAs, security constraints, and downstream consumers

## Process

1. Confirm Spark runtime version, execution environment, data source semantics, and expected data contract before changing pipeline logic.
2. Prefer DataFrame and Spark SQL APIs over RDDs unless low-level control is required.
3. Make schemas explicit when correctness or stability matters; handle schema drift intentionally.
4. Design transformations to be deterministic, idempotent, and restartable.
5. Treat partitioning, file sizes, joins, shuffles, caching, broadcast behavior, and skew as first-class performance concerns.
6. For streaming, define checkpointing, trigger behavior, output mode, watermarking, late data handling, and recovery expectations.
7. Add targeted tests for transformation logic, edge cases, nulls, duplicate keys, malformed data, and schema changes.
8. Validate with representative sample data, query plans, Spark UI metrics, row counts, data quality checks, and downstream contract checks.

## Outputs

- PySpark or Spark SQL implementation patch
- Pipeline design or troubleshooting plan
- Data quality, schema, partitioning, and idempotency notes
- Batch, streaming, orchestration, or Delta Lake configuration changes
- Verification commands, test coverage, metrics, and remaining risk

## Documentation

- [PySpark documentation](https://spark.apache.org/docs/latest/api/python/index.html)
- [Spark SQL and DataFrames guide](https://spark.apache.org/docs/latest/sql-programming-guide.html)
- [Structured Streaming guide](https://spark.apache.org/docs/latest/structured-streaming-programming-guide.html)
- [Spark tuning guide](https://spark.apache.org/docs/latest/tuning.html)
- [Spark configuration](https://spark.apache.org/docs/latest/configuration.html)
- [Spark monitoring](https://spark.apache.org/docs/latest/monitoring.html)
- [Delta Lake getting started](https://delta.io/learn/getting-started/)
- [Apache Airflow documentation](https://airflow.apache.org/docs/)
