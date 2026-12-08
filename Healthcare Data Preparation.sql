USE Intenship;
Go

-- Retreiving table

SELECT * FROM [healthcare-dataset-stroke-data];

-- Removing Duplicate

WITH Duplicate_Check AS (
    SELECT
        ROW_NUMBER() OVER(
            PARTITION BY id
            ORDER BY  id 
        ) AS RowNum,
        *
    FROM [healthcare-dataset-stroke-data]
)
DELETE FROM Duplicate_Check
WHERE RowNum >1;
GO 
/* Note: No Duplicate found */

-- Trimming Spaces

UPDATE [healthcare-dataset-stroke-data]
SET gender         = TRIM(gender),
    ever_married   = TRIM(ever_married),
    work_type      = TRIM(work_type),
    Residence_type = TRIM(Residence_type),
    smoking_status = TRIM(smoking_status);

-- Creating New Dimensions

ALTER TABLE [healthcare-dataset-stroke-data]
ADD age_years INT, 
age_group VARCHAR(20);
GO

-- Inserting Values into the New Columns

UPDATE [healthcare-dataset-stroke-data]
SET age_years = FLOOR(age),
	age_group =  CASE
		WHEN age < 1  THEN 'Infant'
        WHEN age < 13 THEN 'Child'
        WHEN age < 18 THEN 'Teen'
        WHEN age < 35 THEN 'Young Adult'
        WHEN age < 55 THEN 'Middle-Aged Adult'
        WHEN age < 70 THEN 'Older Adult'
        ELSE 'Senior'
    END;
GO

-- Checking the New Dimensioin Created.

SELECT age,
       age_years,
       age_group
FROM [healthcare-dataset-stroke-data]
ORDER BY age ASC;

-- Checking how many rows fall in each group

SELECT age_group,
       COUNT(*) AS patients,
       MIN(age) AS youngest,
       MAX(age) AS oldest
FROM [healthcare-dataset-stroke-data]
GROUP BY age_group
ORDER BY MIN(age);

-- Rounding Up avg_glucose_level and bmi columns

UPDATE [healthcare-dataset-stroke-data]
    SET avg_glucose_level =
            CAST(
                ROUND(avg_glucose_level,2)  AS float
            ),
        bmi =  CAST(
                ROUND(bmi,2)  AS float
            );
GO

-- Creating a glucose band column

ALTER TABLE [healthcare-dataset-stroke-data]
ADD glucose_band VARCHAR(25);
GO

-- Inserting data into the new column

UPDATE [healthcare-dataset-stroke-data]
SET glucose_band = 
        CASE
            WHEN avg_glucose_level < 100 THEN 'Under 100'
            WHEN avg_glucose_level < 126 THEN '100 to 125.99'
            WHEN avg_glucose_level < 200 THEN '126 to 199.99'
            ELSE '200+'
        END;
GO

-- Checking the New Dimensioin Created.

SELECT 
    glucose_band,
    COUNT(*) AS Patients
FROM [healthcare-dataset-stroke-data]
GROUP BY glucose_band

-- Correcting an Error made during cleaning in the bmi column

BEGIN TRANSACTION;

UPDATE h
SET h.bmi = s.bmi
FROM [healthcare-dataset-stroke-data] AS h
INNER JOIN [stroke-data-raw] AS s
    ON h.id = s.id;

COMMIT TRANSACTION;
 
-- Creating a BMI band
BEGIN TRANSACTION;

ALTER TABLE [healthcare-dataset-stroke-data]
ADD bmi_band VARCHAR(20);
GO

-- Inserting data into the new column

UPDATE [healthcare-dataset-stroke-data]
SET bmi_band = 
    CASE 
        WHEN bmi < 18.5 THEN 'Underweight'
        WHEN bmi < 25 THEN 'Healthy Weight'
        WHEN bmi < 30 THEN 'Overweight'
        WHEN bmi >= 30 THEN 'Obese'
        ELSE 'BMI not recorded'
    END;
GO

COMMIT TRANSACTION
