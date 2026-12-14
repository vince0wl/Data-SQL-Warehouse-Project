/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse.

    The Gold layer contains the final dimension and fact-like tables,
    organized to support artwork and artist research and data analysis.

Usage:
    - These views can be queried directly for analysis and exploration.
===============================================================================
*/

USE DataWarehouse
GO

-- =============================================================================
-- Create Dimension: gold.dim_artists
-- =============================================================================

IF OBJECT_ID('gold.dim_artists', 'V') IS NOT NULL
    DROP VIEW gold.dim_artists;
GO

CREATE VIEW gold.dim_artists AS
SELECT
    artist_id,
    full_name,
    first_name,
    middle_names,
    last_name,
    nationality,
    style,
    birth,
    death
FROM silver.artist;
GO

SELECT *
FROM gold.dim_artists;


-- =============================================================================
-- Create Dimension: gold.dim_canvas_size
-- =============================================================================

IF OBJECT_ID('gold.dim_canvas_size', 'V') IS NOT NULL
    DROP VIEW gold.dim_canvas_size;
GO

CREATE VIEW gold.dim_canvas_size AS
SELECT
    size_id,
    width,
    height,
    label
FROM silver.canvas_size;
GO

SELECT *
FROM gold.dim_canvas_size;


-- =============================================================================
-- Create Dimension: gold.dim_museums
-- =============================================================================

IF OBJECT_ID('gold.dim_museums', 'V') IS NOT NULL
    DROP VIEW gold.dim_museums;
GO

CREATE VIEW gold.dim_museums AS
SELECT
    museum_id,
    [name],
    [address],
    city,
    [state],
    postal,
    country,
    phone,
    [url]
FROM silver.museum;
GO

SELECT *
FROM gold.dim_museums;



-- =============================================================================
-- Create Dimension: gold.dim_museum_hours
-- =============================================================================

IF OBJECT_ID('gold.dim_museum_hours', 'V') IS NOT NULL
    DROP VIEW gold.dim_museum_hours;
GO

CREATE VIEW gold.dim_museum_hours AS
SELECT
    museum_id,
    [day],
    [open],
    [close]
FROM silver.museum_hours;
GO

SELECT *
FROM gold.dim_museum_hours;


-- =============================================================================
-- Create Dimension: gold.dim_artworks
-- =============================================================================

IF OBJECT_ID('gold.dim_artworks', 'V') IS NOT NULL
    DROP VIEW gold.dim_artworks;
GO

CREATE VIEW gold.dim_artworks AS
SELECT
    w.work_id,
    w.name AS artwork_name,
    w.artist_id,
    w.style,
    w.museum_id,
    i.url,
    i.thumbnail_small_url,
    i.thumbnail_large_url
FROM silver.work AS w
LEFT JOIN silver.image_link AS i
    ON w.work_id = i.work_id;
GO

SELECT *
FROM gold.dim_artworks;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT work_id) AS distinct_artworks
FROM gold.dim_artworks;


-- =============================================================================
-- Create Fact Table: gold.fact_artwork_sizes
-- =============================================================================

IF OBJECT_ID('gold.fact_artwork_sizes', 'V') IS NOT NULL
    DROP VIEW gold.fact_artwork_sizes;
GO

CREATE OR ALTER VIEW gold.fact_artwork_sizes AS
SELECT
    ps.work_id,
    ps.size_id_int AS size_id,
    ps.size_id AS size_id_original,
    ps.size_id_status,
    cs.width,
    cs.height,
    cs.[label],
    ps.sale_price,
    ps.regular_price
FROM silver.product_size AS ps
LEFT JOIN silver.canvas_size AS cs
    ON ps.size_id_int = cs.size_id;
GO

-- =============================================================================
-- Create Bridge Table: gold.bridge_artwork_subjects
-- =============================================================================

IF OBJECT_ID('gold.bridge_artwork_subjects', 'V') IS NOT NULL
    DROP VIEW gold.bridge_artwork_subjects;
GO

CREATE VIEW gold.bridge_artwork_subjects AS
SELECT
    work_id,
    subject
FROM silver.subject;
GO

SELECT *
FROM gold.bridge_artwork_subjects;

-- Check artwork subjects
SELECT
    work_id,
    subject,
    COUNT(*) AS occurrences
FROM gold.bridge_artwork_subjects
GROUP BY work_id, subject
HAVING COUNT(*) > 1;