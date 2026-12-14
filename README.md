# Art Museum Data Warehouse

A SQL Server data warehouse project built using the **Medallion Architecture** (Bronze, Silver, Gold), inspired by the learning materials from [Data with Baraa](https://www.youtube.com/@DataWithBaraa).

This project adapts the original data warehousing approach to an art museum dataset, transforming raw data about artworks, artists, museums, canvas sizes and subjects into a structured analytical data model.

## Project Overview

The goal of this project is to design and implement a data warehouse that consolidates information from multiple datasets into a consistent and queryable structure.

The project focuses on:

- Building a Medallion Architecture with Bronze, Silver and Gold layers.
- Loading and transforming raw data using SQL Server.
- Improving data quality through cleaning, standardization and deduplication.
- Identifying and handling inconsistent and invalid source values.
- Designing a Gold layer suitable for analytical queries.

## Architecture

The project follows the Medallion Architecture, organized into three layers:

```mermaid
flowchart TD
    A["Source Datasets"] --> B["Bronze Layer"]
    B --> C["Silver Layer"]
    C --> D["Gold Layer"]

    B --> B1["Raw Data"]
    C --> C1["Cleaned and Standardized Data"]
    D --> D1["Analytical Views"]

    D1 --> E["SQL Queries and Analysis"]
```

### Bronze Layer

The Bronze layer stores the raw data loaded from the source datasets.

Its purpose is to preserve the original information before applying transformations.

### Silver Layer

The Silver layer is responsible for data cleaning and standardization.

Main operations include:

- Removing exact duplicate records.
- Trimming unnecessary whitespace.
- Standardizing inconsistent values.
- Converting data types.
- Handling missing and invalid values.
- Identifying candidate keys and checking data quality.

Invalid source values are handled carefully to avoid losing potentially useful information.

For example, invalid canvas size identifiers are preserved in their original form, while separate columns identify valid numeric IDs and data quality statuses.

### Gold Layer

The Gold layer exposes analytical views based on the cleaned Silver data.

It is designed to provide a structured representation of artworks and their relationships with artists, museums, subjects and canvas sizes.

## Gold Data Model

The Gold layer contains the following views:

| View | Description |
|---|---|
| `gold.dim_artworks` | Artwork information, including image URLs and relationships with artists and museums. |
| `gold.dim_artists` | Artist information, including names, nationality, artistic style and life dates. |
| `gold.dim_museums` | Museum information, including location and contact details. |
| `gold.dim_canvas_size` | Available canvas dimensions and their descriptions. |
| `gold.dim_museum_hours` | Museum opening hours by day of the week. |
| `gold.fact_artwork_sizes` | Artwork and canvas size combinations, including source price attributes. |
| `gold.bridge_artwork_subjects` | Relationships between artworks and their subjects. |

The model combines descriptive views with a fact-like view and a bridge view to represent different data relationships.

**Note:** The price attributes `sale_price` and `regular_price` are retained from the source dataset. Their original business meaning is not independently verified.

## Data Quality

Data quality is an important part of this project.

One example is the treatment of inconsistent canvas size identifiers in the `product_size` dataset.

Instead of automatically correcting values that cannot be reliably interpreted, the Silver layer preserves the original value and assigns a status:

| Status | Meaning |
|---|---|
| `VALID` | Integer identifier successfully matched with a canvas size. |
| `UNMATCHED` | Integer identifier without a corresponding canvas size. |
| `DECIMAL_UNVERIFIED` | Numeric decimal value that cannot be reliably interpreted as a size identifier. |
| `NON_NUMERIC` | Non-numeric value, such as `#VALUE!`. |

This approach preserves source information while making data quality issues visible to downstream users.

## Technologies

- Microsoft SQL Server 2025
- SQL Server Management Studio (SSMS)
- T-SQL
- Git and GitHub

## Repository Structure

```text
Data-SQL-Warehouse-Project/
│
├── dataset/       # Source datasets
├── docs/          # Project documentation
├── scripts/       # SQL scripts for the data warehouse
├── tests/         # Data quality and validation queries
│
├── LICENSE
└── README.md
```

## Getting Started

To explore or reproduce the project:

1. Clone this repository.
2. Open SQL Server Management Studio.
3. Connect to your SQL Server instance.
4. Create the required database.
5. Execute the SQL scripts in the appropriate order, starting with the Bronze layer.
6. Load and validate the Silver layer.
7. Create the Gold views.
8. Run analytical queries against the Gold layer.

Refer to the `scripts/` and `docs/` folders for the SQL implementation and additional documentation.

## Project Background

This project is inspired by the data warehousing course and practical exercises from **Data with Baraa**.

It extends the learning experience by applying the same architectural principles to a different dataset and by introducing additional data quality considerations.

## Future Improvements

- Create an Entity Relationship Diagram (ERD) for the Gold layer.
- Add more analytical SQL queries.
- Improve automated data quality checks.
- Document the ETL process in greater detail.
- Develop a dashboard for exploring artworks, artists and museums.

## License

This project is distributed under the MIT License. See the [LICENSE](LICENSE) file for details.
