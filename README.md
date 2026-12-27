# SSIS Sales Data Warehouse

An end-to-end ETL project built using **SQL Server Integration Services (SSIS)** and **SQL Server** to process sales data, manage customer dimensions, and load sales transactions into a data warehouse.

The pipeline handles data cleansing, validation, duplicate removal, error handling, customer updates, and incremental fact loading through modular SSIS packages.

## Architecture

![SSIS ETL Data Warehouse Architecture](https://github.com/AhmedRefat1412/SSIS-End-to-End-ETL-Data-Warehouse/blob/main/SSIS%20ETL%20Data%20Warehouse%20Flowchart.png?raw=true)

```text
             sales.csv
                 |
                 v
          Master.dtsx
                 |
                 v
          Package.dtsx
          (Data Staging)
                 |
          +------+------+
          |             |
          v             v
       ErrorRows     stg_Sales
                        |
               +--------+--------+
               |                 |
               v                 v
         DimCustomer.dtsx   FactSales.dtsx
               |                 |
               v                 v
          DimCustomer         FactSales
```

## Data Processing

The source dataset contains **102,000 sales records** with customer information and transaction amounts.

| Processing | Records |
|---|---:|
| Source records | 102,000 |
| Invalid monetary values | 500 |
| Missing customer references | 1,000 |
| Duplicate records removed | 2,000 |
| Clean records loaded | 98,500 |

Invalid records are redirected to `ErrorRows` for separate handling.

## SSIS Packages

### 1. Package.dtsx – Staging

- Truncates the staging table before each execution.
- Converts source columns into the required data types.
- Redirects conversion errors to `ErrorRows`.
- Separates records with missing customer references.
- Removes duplicates using Sort Transformation.
- Loads validated records into `stg_Sales`.

### 2. DimCustomer.dtsx – Customer Dimension

- Uses `ROW_NUMBER()` to select the latest customer record.
- Identifies new and existing customers using Lookup.
- Inserts new customers.
- Updates changed customer attributes using OLE DB Command.
- Implements **Slowly Changing Dimension (SCD) Type 1**.
- Assigns a unique `customer_key` to each customer.

**Result:** 2,000 customer records.

### 3. FactSales.dtsx – Sales Fact

- Resolves customer surrogate keys using Lookup.
- Checks existing transactions before insertion.
- Implements incremental loading to prevent duplicate fact records.
- Loads new sales transactions into the Fact table.

**Execution Results:**

| Execution | Inserted Records |
|---|---:|
| First Run | 98,500 |
| Second Run | 0 |

The incremental loading approach was also compared with a T-SQL `MERGE` implementation.

### 4. Master.dtsx – Orchestration

- Coordinates all SSIS packages using Execute Package Task.
- Controls execution dependencies and package sequence.
- Implements SSIS Checkpoints for package recovery.

**Execution Order:**

1. Package.dtsx
2. DimCustomer.dtsx
3. FactSales.dtsx

## Technologies

- SQL Server
- SQL Server Integration Services (SSIS)
- T-SQL
- Visual Studio / SSDT
- CSV

## Key Concepts

`ETL` · `Data Cleansing` · `Data Validation` · `Error Handling` · `Data Staging` · `Dimensional Modeling` · `SCD Type 1` · `Surrogate Keys` · `Incremental Loading` · `Lookup Transformations` · `Package Orchestration` · `Checkpoints`

## Project Structure

```text
SSIS-Sales-Data-Warehouse/
│
├── SSIS/
│   ├── Package.dtsx
│   ├── DimCustomer.dtsx
│   ├── FactSales.dtsx
│   └── Master.dtsx
│
├── SQL/
│   ├── Database-Setup.sql
│   ├── Table-Creation.sql
│   └── Merge-Comparison.sql
│
├── Dataset/
│   └── sales.csv
│
├── Screenshots/
│
└── README.md
```

## Results

- Processed 102,000 source records.
- Loaded 98,500 clean sales records into staging.
- Processed 2,000 customer dimension records.
- Separated invalid and incomplete records.
- Implemented SCD Type 1 for customer updates.
- Achieved duplicate-safe incremental loading.
- Validated the pipeline through multiple executions.

