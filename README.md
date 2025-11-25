
# WCC dbt Starter (Snowflake + GitHub Actions)

A minimal dbt project wired for CI/CD on **Snowflake** using **GitHub Actions**.  
It uses small CSV **seeds** as dummy data and builds Bronze → Silver → Gold layers in a single database with separate schemas.

## What you get
- dbt project (`dbt-core` + `dbt-snowflake`).
- Seeds: `customers.csv`, `orders.csv`.
- Models:
  - **bronze**: type casting and standardization
  - **silver**: cleaned/joined data
  - **gold**: simple revenue aggregation
- CI workflow for PRs and a deploy workflow for `main` (or manual run).
- Bootstraps Snowflake database & schemas if missing.
- Uploads `target/` (manifest, run_results) as build artifacts.

## One‑time setup (Snowflake trial ok)
1. **Snowflake**: note your account (e.g. `xy12345.eu-west-2`) and create (or reuse) a user + role with rights on a warehouse.
2. **Recommended defaults** (edit later as you wish):
   - Database: `DBT_DEMO`
   - Schemas: `LANDING`, `BRONZE`, `SILVER`, `GOLD`, `PLATINUM`
   - Warehouse: `COMPUTE_WH` (or any existing)
   - Role: `ACCOUNTADMIN` (for trial/testing; tighten later)

3. **GitHub repository secrets** (Settings → Secrets and variables → Actions → New repository secret):
   - `SNOWFLAKE_ACCOUNT` (e.g. `xy12345.eu-west-2`)
   - `SNOWFLAKE_USER`
   - `SNOWFLAKE_PASSWORD`
   - `SNOWFLAKE_ROLE` (e.g. `ACCOUNTADMIN`)
   - `SNOWFLAKE_WAREHOUSE` (e.g. `COMPUTE_WH`)

> Tip: for production use, move to key‑pair auth or GitHub Environments with protected approvals.

## Run the pipeline
- **Pull Request** → `dbt-ci` runs compile/tests on Snowflake.
- **Push to main** or **Run manually** → `dbt-deploy` seeds + builds Bronze/Silver/Gold.

From the Actions tab you will see artifacts under each run (dbt `target/`).

## Verify in Snowflake
Run these sample queries after a successful workflow:

```sql
-- look at raw seeds
select * from DBT_DEMO.LANDING.CUSTOMERS limit 10;
select * from DBT_DEMO.LANDING.ORDERS limit 10;

-- bronze (casted/standardized)
select * from DBT_DEMO.BRONZE.CUSTOMERS_BRONZE limit 10;
select * from DBT_DEMO.BRONZE.ORDERS_BRONZE limit 10;

-- silver (joined & cleaned)
select * from DBT_DEMO.SILVER.ORDERS_ENRICHED limit 10;

-- gold (aggregated revenue by customer)
select * from DBT_DEMO.GOLD.CUSTOMER_REVENUE order by total_amount desc;
```

## Local development (optional)
```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

# Create ~/.dbt/profiles.yml from the template below,
# then run:
dbt deps
dbt seed --full-refresh
dbt build
```

### Example `~/.dbt/profiles.yml`
```yaml
wcc_dbt_demo:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: "{{ env_var('SNOWFLAKE_ACCOUNT') }}"
      user: "{{ env_var('SNOWFLAKE_USER') }}"
      password: "{{ env_var('SNOWFLAKE_PASSWORD') }}"
      role: "{{ env_var('SNOWFLAKE_ROLE', 'ACCOUNTADMIN') }}"
      warehouse: "{{ env_var('SNOWFLAKE_WAREHOUSE', 'COMPUTE_WH') }}"
      database: DBT_DEMO
      schema: DEV
      threads: 4
      client_session_keep_alive: false
```

## Diagram
```mermaid
flowchart LR
  subgraph GitHub
    A[PR opened] -->|ci| B[dbt-ci workflow]
    C[Push to main or Manual] -->|cd| D[dbt-deploy workflow]
  end
  D -->|connects with secrets| S(Snowflake)
  B --> S
  S -->|Seeds -> LANDING| L[DBT_DEMO.LANDING]
  S -->|Bronze models| BR[DBT_DEMO.BRONZE]
  S -->|Silver models| SI[DBT_DEMO.SILVER]
  S -->|Gold models| GO[DBT_DEMO.GOLD]
```

---

Happy building! ✨
