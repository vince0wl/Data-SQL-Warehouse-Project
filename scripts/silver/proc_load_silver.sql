/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to 
    populate the 'silver' schema tables from the 'bronze' schema.
	Actions Performed:
		- Truncates Silver tables.
		- Inserts transformed and cleansed data from Bronze into Silver tables.
		
Parameters:
    None. 
	  This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC Silver.load_silver;
===============================================================================
*/

USE DataWarehouse
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME; 
    BEGIN TRY
        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';


	-- Loading silver.artist
	SET @start_time = GETDATE();
	PRINT '>> Truncating Table: silver.artist';
	TRUNCATE TABLE silver.artist;
	PRINT '>> Inserting Data Into: silver.artist';

	INSERT INTO silver.artist (
		artist_id,
		full_name,
		first_name,
		middle_names,
		last_name,
		nationality,
		style,
		birth,
		death
	)
	SELECT
	    artist_id,
	    TRIM(full_name) AS full_name,
	    TRIM(first_name) AS first_name,
	    NULLIF(TRIM(middle_names), '') AS middle_names,
	    TRIM(last_name) AS last_name,
	    TRIM(nationality) AS nationality,
	    TRIM(style) AS style,
	    birth,
	    death
	FROM bronze.artist
	WHERE artist_id IS NOT NULL;
	
	SET @end_time = GETDATE();
	PRINT '>> Load Duration: '
		+ CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(10))
		+ ' seconds';

	PRINT '>> -------------';


	-- Loading silver.canvas_size
	SET @start_time = GETDATE();
	PRINT '>> Truncating Table: silver.canvas_size';
	TRUNCATE TABLE silver.canvas_size;
	PRINT '>> Inserting Data Into: silver.canvas_size';

	INSERT INTO silver.canvas_size (
		size_id,
		width,
		height,
		label
	)
	SELECT DISTINCT
	    size_id,
	    width,
	    height,
	    TRIM(label) AS label
	FROM bronze.canvas_size
	WHERE size_id IS NOT NULL;
	
	SET @end_time = GETDATE();
	PRINT '>> Load Duration: '
	    + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(10))
	    + ' seconds';
	PRINT '>> -------------';


	-- Loading silver.image_link
	-- have to remove the duplicates
    SET @start_time = GETDATE();
	PRINT '>> Truncating Table: silver.image_link';
	TRUNCATE TABLE silver.image_link;
	PRINT '>> Inserting Data Into: silver.image_link';
		
	INSERT INTO silver.image_link (
		work_id,
		url,
		thumbnail_small_url,
		thumbnail_large_url
	)
	SELECT DISTINCT
		work_id,
		TRIM(url) AS url,
		TRIM(thumbnail_small_url) AS thumbnail_small_url,
		TRIM(thumbnail_large_url) AS thumbnail_large_url
	FROM bronze.image_link
	WHERE work_id IS NOT NULL;

    SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';


	-- Loading silver.museum
	/* MUSEUM DATA CLEANING

	museum_id 34:
	- Reconstructed address and city fields
	- Moved "2" from city to address
	- Moved "Sankt-Peterburg" from state to city

	museum_id 36, 37, 38, 40:
	- Reconstructed city and postal fields
	- Postal code was incorrectly stored in city
	- City name was incorrectly stored in state
	
	museum_id 41:
	- Postal code was incorrectly stored in state

	museum_id 42:
	- Searched for the right postal code, its: 02115

	museum_id 48:
	- Searched for the right postal code, its: 2511 CS
	
	museum_id 70:
	- Sobsituted FL with NULL in state

	museum_id 74:
	- Separated postal code and city from city field

	museum_id 84:
	- Incompled value in city: Nové Město, Praga

	museum_id 86:
	- Incomplete value in address, was incorrectly stored in city
	- City name was incorrectly stored in state

	*/

    SET @start_time = GETDATE();
	PRINT '>> Truncating Table: silver.museum';
	TRUNCATE TABLE silver.museum;
	PRINT '>> Inserting Data Into: silver.museum';
	INSERT INTO silver.museum (
		museum_id,
		[name],
		[address],
		city,
		[state],
		postal,
		country,
		phone,
		[url]
	)
	SELECT 
		museum_id,
		TRIM(name) AS name,

		CASE
			WHEN museum_id = 34 THEN CONCAT(TRIM(address), ', 2')
			WHEN museum_id = 86 THEN 'Somerset House, Strand'
			ELSE TRIM(address)
		END AS address,

		CASE
			WHEN museum_id = 34 THEN 'Sankt-Peterburg'
			WHEN museum_id = 36 THEN 'Essen'
			WHEN museum_id = 37 THEN 'Grenoble'
			WHEN museum_id = 38 THEN 'Quimper'
			WHEN museum_id = 40 THEN 'Paris'
			WHEN museum_id = 74 THEN 'Otterlo'
			WHEN museum_id = 84 THEN 'Nové Město'
			WHEN museum_id = 86 THEN 'London'
			ELSE TRIM(city)
		END AS city,

		CASE
			WHEN museum_id IN (34, 36, 37, 38, 40, 41, 70, 86) THEN NULL
			ELSE TRIM([state])
		END AS state,

		CASE
			WHEN museum_id = 36 THEN '45128'
			WHEN museum_id = 37 THEN '38000'
			WHEN museum_id = 38 THEN '29000'
			WHEN museum_id = 40 THEN '75001'
			WHEN museum_id = 41 THEN 'SE10 9NF'
			WHEN museum_id = 42 THEN '02115'
			WHEN museum_id = 48 THEN '2511 CS'
			WHEN museum_id = 74 THEN '6731 AW'
			ELSE TRIM(postal)
		END AS postal,

		TRIM(country) AS country,
		TRIM(phone) AS phone,
		TRIM(url) AS url
	FROM bronze.museum;
	SET @end_time = GETDATE();
    PRINT '>> Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';
    PRINT '>> -------------';


	-- Loading silver.museum_hours
	SET @start_time = GETDATE();
	PRINT '>> Truncating Table: silver.museum_hours';
	TRUNCATE TABLE silver.museum_hours;
	PRINT '>> Inserting Data Into: silver.museum_hours';

	WITH cleaned_data AS (
		SELECT DISTINCT
			museum_id,

	        CASE
		        WHEN TRIM(day) = 'Thusday' THEN 'Thursday'
			    ELSE TRIM(day)
			END	AS day,

			REPLACE(TRIM([open]), ' ', '') AS open_time,
			REPLACE(TRIM([close]), ' ', '') AS close_time

	    FROM bronze.museum_hours
	)
	INSERT INTO silver.museum_hours (
		museum_id,
		day,
		[open],
		[close]
	)
	SELECT
		museum_id,
		day,
		TRY_CONVERT(TIME,
		    CONCAT(
		        LEFT(open_time, LEN(open_time) - 3),
		        ' ',
		        RIGHT(open_time, 2)
		    )
		) AS [open],
		TRY_CONVERT(TIME,
		    CONCAT(
		        LEFT(close_time, LEN(close_time) - 3),
		        ' ',
		        RIGHT(close_time, 2)
		    )
		) AS [close]
	FROM cleaned_data;

	SET @end_time = GETDATE();

	PRINT '>> Load Duration: '
		+ CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(10))
		+ ' seconds';

	PRINT '>> -------------';


    -- Loading silver.product_size
    -- Remove exact duplicates
    SET @start_time = GETDATE();
    PRINT '>> Truncating Table: silver.product_size';
    TRUNCATE TABLE silver.product_size;
    PRINT '>> Inserting Data Into: silver.product_size';

	INSERT INTO silver.product_size (
	    work_id,
	    size_id,
	    size_id_int,
	    size_id_status,
	    sale_price,
	    regular_price
	)
	SELECT DISTINCT
		b.work_id,
		TRIM(b.size_id) AS size_id,

    -- Convert size_id only if it is a valid integer
    CASE
        WHEN TRY_CONVERT(INT, TRIM(b.size_id)) IS NOT NULL
         AND EXISTS (
             SELECT 1
             FROM silver.canvas_size AS cs
             WHERE cs.size_id = TRY_CONVERT(INT, TRIM(b.size_id))
         )
        THEN TRY_CONVERT(INT, TRIM(b.size_id))
        ELSE NULL
    END AS size_id_int,

    -- Classify size_id data quality
    CASE
        WHEN TRY_CONVERT(DECIMAL(18,3), TRIM(b.size_id)) IS NULL
            THEN 'NON_NUMERIC'

        WHEN TRY_CONVERT(INT, TRIM(b.size_id)) IS NULL
            THEN 'DECIMAL_UNVERIFIED'

        WHEN NOT EXISTS (
            SELECT 1
            FROM silver.canvas_size AS cs
            WHERE cs.size_id = TRY_CONVERT(INT, TRIM(b.size_id))
        )
            THEN 'UNMATCHED'

        ELSE 'VALID'
    END AS size_id_status,

    TRY_CONVERT(DECIMAL(10,2), NULLIF(TRIM(b.sale_price), '')),
    TRY_CONVERT(DECIMAL(10,2), NULLIF(TRIM(b.regular_price), ''))

	FROM bronze.product_size AS b
	WHERE b.work_id IS NOT NULL
	  AND NULLIF(TRIM(b.size_id), '') IS NOT NULL;

    SET @end_time = GETDATE();

    PRINT '>> Load Duration: '
        + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(10))
        + ' seconds';

    PRINT '>> -------------';


	-- Loading silver.subject
	-- Remove duplicates
	SET @start_time = GETDATE();
	PRINT '>> Truncating Table: silver.subject';
	TRUNCATE TABLE silver.subject;
	PRINT '>> Inserting Data Into: silver.subject';

	INSERT INTO silver.subject (
		work_id,
		subject
	)
	SELECT DISTINCT
		work_id,
		TRIM(subject)
	FROM bronze.subject
	WHERE work_id IS NOT NULL
	  AND NULLIF(TRIM(subject), '') IS NOT NULL;

	SET @end_time = GETDATE();

	PRINT '>> Load Duration: ' +
		CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(10)) +
		' seconds';

	PRINT '>> -------------';


	-- Loading silver.work
	/* Perfect duplicates concentrated on two artist:
	- 770: 56 groups duplicates with 2 occurrences and one (work_id = 181925) with 3 occurrences
	! all of them have both style and museum_id NULLs

	- 862: 2 groups duplicates with 2 occurrences
	! style = Realism but museum_id is NULL

	There are no duplicates for painting with museum_id != from NULL
	*/

	SET @start_time = GETDATE();	
	PRINT '>> Truncating Table: silver.work';
	TRUNCATE TABLE silver.work;
	PRINT '>> Inserting Data Into: silver.work';

	INSERT INTO silver.work (
		work_id,
		name,
		artist_id,
		style,
		museum_id
	)
	SELECT DISTINCT
		work_id,
		TRIM(name),
		artist_id,
		TRIM(style),
		TRY_CONVERT(INT, museum_id)
	FROM bronze.work;

	SET @end_time = GETDATE();
	PRINT '>> Load Duration: ' +
	    CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(10)) +
		' seconds';
	PRINT '>> -------------';

	SET @batch_end_time = GETDATE();
	PRINT '=========================================='
	PRINT 'Loading Silver Layer is Completed';
    PRINT '   - Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
	PRINT '=========================================='
	
END TRY
BEGIN CATCH
	PRINT '=========================================='
	PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
	PRINT 'Error Message' + ERROR_MESSAGE();
	PRINT 'Error Message' + CAST (ERROR_NUMBER() AS NVARCHAR);
	PRINT 'Error Message' + CAST (ERROR_STATE() AS NVARCHAR);
	PRINT '=========================================='
END CATCH
END

