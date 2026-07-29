# CLAUDE.md — naui-dive-stream

## Project Overview
Real-time streaming pipeline ingesting simulated NAUI dive telemetry events, enriched with nitrogen safety logic, used to assess dive shop and instructor compliance with decompression sickness protocols.

## Architecture (working direction, subject to change)
```
Python script → Kinesis Data Streams → Kinesis Firehose → S3 → Glue → Iceberg → Athena
```
All infrastructure provisioned with Terraform. CI/CD via GitHub Actions.

---

## Stack
- **Ingestion:** AWS Kinesis Data Streams + Kinesis Firehose
- **Storage:** S3 — Apache Iceberg format
- **Compute:** AWS Glue (PySpark)
- **Query:** Amazon Athena
- **IaC:** Terraform (remote state in S3)
- **CI/CD:** GitHub Actions
- **Language:** Python

---

## Event Types
Two event types emitted by the Python producer script:

**DIVE** — fields TBD, roughly: event_id, diver_id, dive_shop_id, instructor_id, event_type, depth_ft, dive_time_min, dive_site, ascent_rate_mps, tank_pressure_bar, event_date, event_dttm

**SURFACE_INTERVAL** — same fields, depth_ft=0, dive/ascent/tank fields null, dive_time_min = rest duration

`event_dttm` uses microsecond precision. Producer sleeps `random.uniform(0.5, 2.0)` between events to prevent timestamp collisions. Window functions order by `event_dttm`.

---

## Tables (working direction)

**`raw_dive_events`** — bronze layer, append-only Iceberg table written by Firehose

**`enriched_dive_events`** — silver layer, written by PySpark Glue job. Adds NAUI-derived columns against reference tables.

**NAUI reference tables** (static, loaded once from NAUI dive tables):
- `fct_end_of_dive_letter_group` — (depth_ft + dive_time_min) → letter group
- `fct_surface_interval_time` — (group + interval_min) → new group
- `fct_repetitive_dive_timetable` — (group + depth_ft) → residual nitrogen time + max dive time

---

## Enrichment Logic (working direction)
Chain of three NAUI lookups using PySpark window functions:
- End of dive group → surface interval group → repetitive dive limits
- Derive `exceeded_max_time` boolean from total vs max dive time
- Details TBD as implementation progresses

---

## Athena Queries (initial ideas, subject to change)
- Compliance scoring per dive shop and instructor based on % of dives where `exceeded_max_time = false`
- Rough tiers: HIGH_COMPLIANCE / COMPLIANT / NON_COMPLIANT
- Additional queries TBD

---

## Terraform Infrastructure (planned)
- S3 buckets (raw, processed, tfstate)
- Kinesis Data Stream + Firehose
- IAM roles
- Glue database + crawler
- CloudWatch monitoring

Never use AWS console to provision resources. Never commit `terraform.tfvars` or `.terraform/`.

---

## Repo Structure (subject to change)
```
naui-dive-stream/
├── CLAUDE.md
├── README.md
├── terraform/
│   └── bootstrap/    # module provisions the tfstate S3 bucket for project
├── producer/
├── glue/
├── reference_data/
├── athena/
└── .github/workflows/
```

`terraform/bootstrap/` is intentionally a standalone Terraform root (own init, own local state, never migrated) — it exists to solve the chicken-and-egg problem of remote state needing an S3 bucket that Terraform itself would normally manage. `terraform/` (the main config) points its backend at the bucket this bootstrap module creates.

---

## Cost Management
```bash
terraform destroy
```
Tear down between sessions. Estimated ~$5–8 total.