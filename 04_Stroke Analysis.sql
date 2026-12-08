-- Data cleaning and band creation: see the cleaning script (run it first)

USE Intenship;
Go

-- Retreiving table

SELECT * FROM [healthcare-dataset-stroke-data];

-- Overall stroke rate (benchmark)

SELECT 
    COUNT(*) AS Patients,

    SUM(CAST(stroke AS INT)) AS Strokes,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]


/* Review: This is all 5,110 patients, children included, Stroke Patients are 249, with an approximate Stroke_rate of 4.9% */

-- Stroke rate by age

SELECT
    age_group,

    COUNT(*) AS Patients,

    SUM(CAST(stroke AS INT)) AS Strokes,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct,

    MAX(age) AS maxAge

FROM [healthcare-dataset-stroke-data]
WHERE age >= 1
GROUP BY age_group
ORDER BY maxAge ASC;

/* Review: Stroke rate rises steadily with age: Middle-Aged Adults 2.29%, Older Adults 7.62% and
   Seniors 17.75% (about 3.6 times the overall rate of 4.9%).
   The Child, Teen and Young Adult groups have only 1 stroke each, so their rates are close to zero
   and rest on very few cases; screening attention therefore goes to the older groups. */

-- Hypertension by stroke rate Metric

SELECT 
    CASE 
        WHEN hypertension = 1 THEN 'Yes'
        WHEN hypertension = 0 THEN 'No'
        ELSE 'Unknown'
    END AS Hypertension,

    COUNT(*) AS Patients,

    SUM(CAST(stroke AS INT)) AS Strokes,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
GROUP BY 
    CASE 
        WHEN hypertension = 1 THEN 'Yes'
        WHEN hypertension =0 THEN 'No'
        ELSE 'Unknown'
    END;

/* Review: Hypertensive patients (498) have a stroke rate of 13.25% (66 strokes), about 3.3 times the
   rate of non-hypertensive patients (4,612 patients, 3.97%) and about 2.7 times the overall rate of 4.9%.
   They are about 10% of patients but account for about 26% of all strokes.
   Hypertension is more common in older patients, so part of this gap may reflect age;
   see the age group by hypertension query below. */

-- Heart disease by Stroke rate

SELECT 
    CASE
        WHEN heart_disease = 1 THEN 'Yes'
        ELSE 'NO'
    END AS Heart_Disease,

    COUNT(*) AS Patients,

    SUM(CAST(stroke AS INT)) AS Strokes,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct
FROM [healthcare-dataset-stroke-data]
GROUP BY 
    CASE
        WHEN heart_disease = 1 THEN 'Yes'
        ELSE 'NO'
    END;

/* Review: Patients with heart disease (276) have a stroke rate of 17.03% (47 strokes), about 4.1 times
   the rate of patients without it (4,834 patients, 4.18%) and about 3.5 times the overall rate of 4.9%.
   They are about 5% of patients but account for about 19% of all strokes.
   Heart disease is more common in older patients, so part of this gap reflects age; the age group by
   heart disease query below shows the gap is clear in older adults but small in seniors. */

-- Glucose band by stroke rate

SELECT
    glucose_band,
    COUNT(*)    AS patients,
    
    SUM(CAST (stroke AS INT)) AS strokes ,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct
    
FROM [healthcare-dataset-stroke-data]
GROUP BY glucose_band
ORDER BY stroke_rate_pct ASC;

/* Review: The dataset does not say whether glucose was measured fasting or after a meal, so the bands use
   fixed cut-offs. The stroke rate is similar below 126 mg/dL (3.58% and 3.71%) and rises from there:
   8.04% for 126 to 199.99 (547 patients) and 12.9% for 200+ (434 patients), about 2.6 times the overall rate of 4.9%.
   The 200+ band is 8.5% of patients but about 22% of strokes. The 126 to 199.99 band is ambiguous, since
   it counts as diabetes range only if fasting. Glucose rises with age, so part of this gap may reflect age. */

-- BMI By stroke rate

SELECT
    CASE 
        WHEN bmi < 18.5 THEN 'Underweight'
        WHEN bmi < 25 THEN 'Healthy Weight'
        WHEN bmi < 30 THEN 'Overweight'
        WHEN bmi >= 30 THEN 'Obese'
        ELSE 'BMI not recorded'
    END AS BMI,

    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct,

    MAX(bmi) AS MaxBmi

FROM [healthcare-dataset-stroke-data]
WHERE age >= 18
GROUP BY 
    CASE 
        WHEN bmi < 18.5 THEN 'Underweight'
        WHEN bmi < 25 THEN 'Healthy Weight'
        WHEN bmi < 30 THEN 'Overweight'
        WHEN bmi >= 30 THEN 'Obese'
        ELSE 'BMI not recorded'
    END
ORDER BY MaxBmi ASC;

/* Review: Adults only (18+), because BMI cut-offs apply to adults. The adult stroke rate is about 5.8%
   (247 strokes in 4,254 patients).
   Patients with no BMI recorded (181) have a stroke rate of 21.55%, about 3.7 times the adult rate.
   They are 4% of patients but about 16% of strokes. A missing BMI cannot cause a stroke, so this is
   best treated as a data-quality flag, not a risk factor.
   Among recorded BMIs the rates are modest: Healthy Weight 4.05%, Overweight 5.69%, Obese 5.24%.
   The 0.45-percentage-point gap between Overweight and Obese is small enough to be chance, so there is
   no evidence that Overweight patients are at higher risk than Obese patients.
   Underweight (38 patients, 1 stroke) is too small to interpret. Age may influence these
   comparisons, so BMI should be checked within age groups. */

-- Smoking Status by stroke rate

SELECT
    smoking_status,
    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 18
GROUP BY smoking_status
ORDER BY stroke_rate_pct ASC;

/* Review: Adults only (18+), 4,254 patients, overall rate about 5.8%. Before filtering, the Unknown group
   showed the lowest rate (3.04%) because about 80% of under-18 patients (682 of 856) were in it
   and had only 2 strokes between them.
   Among adults, former smokers (860 patients) have the highest stroke rate at 8.14%, about 1.4 times the
   adult rate. Never smoked (5.14%), Unknown (5.22%) and current smokers (5.38%) are almost the same,
   so there is no clear difference between them.
   Former smokers tend to be older, so part of their higher rate may reflect age; see the age group
   by smoking status query below. */

-- Work type by stroke rate

SELECT
    work_type,
    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE work_type NOT IN('Never_worked', 'children')
GROUP BY work_type
ORDER BY stroke_rate_pct ASC;

/* Review: The 'children' work type (reflects age, not a job) and 'Never_worked' (very few patients)
   are excluded. Government job (5.02%) and Private (5.09%) have almost the same stroke rate.
   Self-employed patients (819) have the highest rate at 7.94%, about 1.4 times the overall rate of
   5.6% for these 4,401 patients. Self-employed patients may be older on average, so part of this
   gap may reflect age; work type should be checked within age groups. */

-- Stroke Cases Per Age group and Smoking status

SELECT 
    age_group,
    smoking_status,
    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY age_group, 
    smoking_status
ORDER BY MIN(age) ASC;

/* Review: Patients aged 35+ (3,265 patients, 246 strokes; overall rate about 7.5%). Under-35s are excluded
   because only 3 strokes occurred in those groups.
   Within every smoking category the stroke rate rises steeply with age, from about 1 to 3% in the
   middle-aged group to 16 to 19% in seniors, so age is the clearest pattern.
   The higher crude rate of former smokers (8.14%) largely reflects their older age mix: within
   age groups they are close to never smokers, and slightly lower among seniors.
   Older adults who never smoked have a lower rate (4.15%), but the group is small (16 strokes) and
   Unknown is similar to smokers, so there is no consistent difference by smoking status. */

-- Hypertensive Patients Age group by stoke rate

SELECT 
    age_group,
    CASE    
        WHEN hypertension = 1 THEN 'Yes'
        ELSE 'NO'
    END AS [Hypertensive?],

    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY 
    age_group,
    CASE    
        WHEN hypertension = 1 THEN 'Yes'
        ELSE 'NO'
    END
ORDER BY stroke_rate_pct ASC   

/* Review: Patients aged 35+ (3,265 patients; overall rate about 7.5%). Hypertensive patients have a
   higher stroke rate than non-hypertensive patients in every age group:
   Middle-Aged 6.06% vs 1.92%, Older Adult 10.63% vs 7.06%, Senior 21.93% vs 16.37%,
   a gap of about 4 to 6 percentage points. So hypertension is linked to a higher stroke rate within
   age groups, although part of the crude 3.3-times gap seen earlier reflected age.
   Stroke rate also rises steeply with age in both groups, with Seniors the highest.
   The Middle-Aged hypertensive group is small (132 patients, 8 strokes), so its rate is less reliable. */
-- Stroke rate by heart disease and age

SELECT 
    age_group,
    CASE    
        WHEN heart_disease = 1 THEN 'Yes'
        ELSE 'NO'
    END AS [Heart Disease?],

    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct,

    MAX(age) maxAge,
    MIN(age) minAge

FROM [healthcare-dataset-stroke-data]
WHERE age !< 35
GROUP BY 
    age_group,
    CASE    
        WHEN heart_disease = 1 THEN 'Yes'
        ELSE 'NO'
    END
ORDER BY stroke_rate_pct ASC 

/* Review: Patients aged 35+ (overall rate about 7.5%). The stroke rate rises steeply with age
   (2.34%, 6.32% and 17.46% without heart disease).
   Heart disease is linked to a higher rate in Older Adults (21.11% vs 6.32%) but not clearly in
   Seniors (18.92% vs 17.46%). Middle-Aged patients with heart disease (35 patients, 0 strokes)
   are too few to judge. */

-- Stroke rate by glucose band and age

SELECT
    age_group,
    glucose_band,
    COUNT(*)    AS patients,
    
    SUM(CAST (stroke AS INT)) AS strokes ,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct
    
FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY glucose_band,
    age_group
ORDER BY MIN(avg_glucose_level);

/* Review: Patients aged 35+ (overall rate about 7.5%). Before filtering, patients under 35 had 0 or 1 stroke
   in every glucose band, so they were excluded.
   Among Older Adults the stroke rate rises with glucose (4.95%, 9.03%, 9.52%, 14.65%). Seniors with glucose
   of 126 or more have the highest rates (27.08% for 126 to 199.99 and 20.26% for 200+, against about 15% below 126).
   Middle-Aged patients show no clear pattern and have only 2 to 20 strokes per band, so their rates are
   unreliable. The 126 to 199.99 band is the ambiguous one, since the test type is unknown. */

-- Stroke rate by bmi and age

SELECT
    CASE 
        WHEN bmi < 18.5 THEN 'Underweight'
        WHEN bmi < 25 THEN 'Healthy Weight'
        WHEN bmi < 30 THEN 'Overweight'
        WHEN bmi >= 30 THEN 'Obese'
        ELSE 'BMI not recorded'
    END AS BMI,
    age_group,

    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY age_group,
    CASE 
        WHEN bmi < 18.5 THEN 'Underweight'
        WHEN bmi < 25 THEN 'Healthy Weight'
        WHEN bmi < 30 THEN 'Overweight'
        WHEN bmi >= 30 THEN 'Obese'
        ELSE 'BMI not recorded'
    END
ORDER BY MIN(bmi) ASC;

/* Review: Patients aged 35+ (overall rate about 7.5%). BMI shows no consistent pattern within age groups:
   the stroke rate rises with BMI in Older Adults (3.91% to 7.71%) but falls in Seniors (19.86% to 14.75%),
   so BMI is a weak signal. BMI not recorded has high rates (Seniors 40%, Older Adults 28.89%) in small
   groups; treat it as a data-quality flag, not a risk factor. */

-- Stroke rate by work type and age

SELECT
    age_group,
    work_type,
    COUNT(*) AS Patients,

    SUM(CAST (stroke AS INT)) AS strokes,

    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY work_type,
    age_group
ORDER BY stroke_rate_pct ASC;

/* Review: Patients aged 35+ (overall rate about 7.5%). The higher crude rate of Self-employed patients
   largely reflects age: 41% of them are Seniors, against 18% of Private and 16% of Government patients.
   Within age groups the work types are close with no consistent order (Self-employed is lowest in Older
   Adults, 6.7%, and Seniors, 14.38%), so work type is a weak signal. */

-- Stroke rate by gender and age group
  
SELECT 
    gender,
    age_group,
    COUNT(*) AS Patients,

    SUM(CAST(stroke AS INT)) AS Strokes,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY gender, age_group
ORDER BY age_group

/* Review: Patients aged 35+ (overall rate about 7.5%). Male and female stroke rates are similar in two of
   the three age groups: Middle-Aged 1.76% (male) vs 2.61% (female), Older Adult 9.37% vs 6.19%, and
   Senior 17.97% vs 17.59%. The Older Adult gap (about 3 percentage points) is the largest, but it does
   not repeat in the other groups. Neither gender is higher in every age group, so gender shows no
   consistent pattern. Age remains the clearest pattern. */

-- Stroke rate by residence type

SELECT 
    Residence_type,
    COUNT(*) AS Patients,

    SUM(CAST(stroke AS INT)) AS Strokes,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY Residence_type
/* Review: Patients aged 35+ (overall rate about 7.5%). Urban patients have a stroke rate of 8.06%
   (1,663 patients) and Rural patients 6.99% (1,602 patients). The gap is about 1 percentage point,
   small enough to be chance, and both rates sit close to the overall 7.5%. Residence type is
   therefore a weak signal. */

-- Stroke rate by marital status

SELECT 
    CASE 
        WHEN ever_married = 1 THEN 'Yes'
        ELSE 'No'
    END AS [ever_married?],
    COUNT(*) AS Patients,

    SUM(CAST(stroke AS INT)) AS Strokes,
    
    ROUND(100 * AVG(CAST(stroke AS FLOAT)), 2) AS stroke_rate_pct

FROM [healthcare-dataset-stroke-data]
WHERE age >= 35
GROUP BY 
    CASE 
        WHEN ever_married = 1 THEN 'Yes'
        ELSE 'No'
    END

/* Review: Patients aged 35+ (overall rate about 7.5%). Ever-married patients (2,954) have a stroke
   rate of 7.41% and never-married patients (311) have 8.68%. The gab is about 1.3 percentage points,Small 
   enough to be chance, and the never-married group is small (27 strokes). Both rates sit close to the overall
   7.5%, so married status is a weaak signal. */

