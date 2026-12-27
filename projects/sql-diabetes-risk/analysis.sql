-- SQL Phase 2 Capstone Project
-- Diabetes Risk Prediction Dataset - Option 2
-- Prepared by Shweta Yadav
-- Main table: dbo.ShwetaYadav_Diabetes_Risk

-- Q01 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | EASY
-- Question: List the first 20 patient records with age, gender, country and diabetes risk.
-- Concept: Basic SELECT
SELECT TOP (20) Patient_ID, Age, Gender, Country, Diabetes_Risk, Diabetes_Risk_Score
FROM dbo.ShwetaYadav_Diabetes_Risk
ORDER BY Patient_ID;

-- Q02 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | EASY
-- Question: Which patients are classified as high diabetes risk?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Gender, Country, Diabetes_Risk_Score
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Diabetes_Risk = N'High'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q03 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | EASY
-- Question: Which patients are aged 60 years or older?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Gender, Country, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Age >= 60
ORDER BY Age DESC, Patient_ID;

-- Q04 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | EASY
-- Question: Which countries are represented in the working dataset?
-- Concept: DISTINCT / ORDER BY
SELECT DISTINCT Country
FROM dbo.ShwetaYadav_Diabetes_Risk
ORDER BY Country;

-- Q05 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | EASY
-- Question: Which high-risk patients live in rural areas?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Residence_Type, Diabetes_Risk_Score
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Diabetes_Risk = N'High' AND Residence_Type = N'Rural'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q06 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | MEDIUM
-- Question: How many patients fall into each diabetes-risk category?
-- Concept: GROUP BY / Aggregation
SELECT Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Diabetes_Risk
ORDER BY patient_count DESC;

-- Q07 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | MEDIUM
-- Question: What is the average diabetes-risk score for each gender?
-- Concept: GROUP BY / Aggregation
SELECT Gender, COUNT(*) AS patient_count, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Gender
ORDER BY avg_risk_score DESC;

-- Q08 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | MEDIUM
-- Question: What percentage of patients in each country are high risk?
-- Concept: GROUP BY / CASE
SELECT Country, COUNT(*) AS patient_count, SUM(CASE WHEN Diabetes_Risk=N'High' THEN 1 ELSE 0 END) AS high_risk_count, ROUND(100.0*SUM(CASE WHEN Diabetes_Risk=N'High' THEN 1 ELSE 0 END)/COUNT(*),2) AS high_risk_pct
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Country
ORDER BY high_risk_pct DESC, Country;

-- Q09 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | MEDIUM
-- Question: How is diabetes risk distributed across age bands?
-- Concept: GROUP BY / CASE
SELECT CASE WHEN Age IS NULL THEN N'Unknown' WHEN Age<30 THEN N'18-29' WHEN Age<45 THEN N'30-44' WHEN Age<60 THEN N'45-59' ELSE N'60+' END AS age_band, Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY CASE WHEN Age IS NULL THEN N'Unknown' WHEN Age<30 THEN N'18-29' WHEN Age<45 THEN N'30-44' WHEN Age<60 THEN N'45-59' ELSE N'60+' END, Diabetes_Risk
ORDER BY age_band, Diabetes_Risk;

-- Q10 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | MEDIUM
-- Question: Which countries have at least five high-risk patients in the working file?
-- Concept: GROUP BY / HAVING
SELECT Country, COUNT(*) AS high_risk_count
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Diabetes_Risk=N'High'
GROUP BY Country
HAVING COUNT(*)>=5
ORDER BY high_risk_count DESC, Country;

-- Q11 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | DIFFICULT
-- Question: Rank countries by the percentage of patients classified as high risk.
-- Concept: CTE / Window Function
WITH country_risk AS (
    SELECT Country, COUNT(*) AS patient_count, SUM(CASE WHEN Diabetes_Risk=N'High' THEN 1 ELSE 0 END) AS high_risk_count
    FROM dbo.ShwetaYadav_Diabetes_Risk
    GROUP BY Country
)
SELECT Country, patient_count, high_risk_count, ROUND(100.0*high_risk_count/patient_count,2) AS high_risk_pct, RANK() OVER (ORDER BY 1.0*high_risk_count/patient_count DESC) AS risk_rank
FROM country_risk
ORDER BY risk_rank, Country;

-- Q12 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | DIFFICULT
-- Question: Who is the oldest recorded patient in each country?
-- Concept: ROW_NUMBER Window Function
WITH ranked AS (
    SELECT Patient_ID, Country, Age, Gender, Diabetes_Risk, ROW_NUMBER() OVER (PARTITION BY Country ORDER BY Age DESC, Patient_ID) AS rn
    FROM dbo.ShwetaYadav_Diabetes_Risk
    WHERE Age IS NOT NULL
)
SELECT Patient_ID, Country, Age, Gender, Diabetes_Risk
FROM ranked
WHERE rn=1
ORDER BY Country;

-- Q13 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | DIFFICULT
-- Question: Create a reusable patient profile view with age, BMI and blood-pressure bands, then summarise risk by age band.
-- Concept: VIEW
GO
CREATE OR ALTER VIEW dbo.vw_patient_profile AS
SELECT Patient_ID, Age, Gender, Country, BMI, Blood_Pressure_Systolic, Blood_Pressure_Diastolic, Diabetes_Risk_Score, Diabetes_Risk,
       CASE WHEN Age IS NULL THEN N'Unknown' WHEN Age<30 THEN N'18-29' WHEN Age<45 THEN N'30-44' WHEN Age<60 THEN N'45-59' ELSE N'60+' END AS age_band,
       CASE WHEN BMI<18.5 THEN N'Underweight' WHEN BMI<25 THEN N'Normal' WHEN BMI<30 THEN N'Overweight' ELSE N'Obesity' END AS bmi_band,
       CASE WHEN Blood_Pressure_Systolic>=140 OR Blood_Pressure_Diastolic>=90 THEN N'High BP' ELSE N'Below high-BP threshold' END AS bp_band
FROM dbo.ShwetaYadav_Diabetes_Risk;
GO
SELECT age_band, Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.vw_patient_profile
GROUP BY age_band, Diabetes_Risk
ORDER BY age_band, Diabetes_Risk;

-- Q14 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | DIFFICULT
-- Question: Within each age band, rank patients by diabetes-risk score.
-- Concept: Window Function
SELECT Patient_ID, age_band, Country, Diabetes_Risk_Score, RANK() OVER (PARTITION BY age_band ORDER BY Diabetes_Risk_Score DESC) AS score_rank
FROM dbo.vw_patient_profile
ORDER BY age_band, score_rank, Patient_ID;

-- Q15 | PERSPECTIVE 1: Patient Demographics and Risk Distribution | DIFFICULT
-- Question: Compare each country average risk score with the overall average risk score.
-- Concept: CTE / JOIN
WITH country_avg AS (SELECT Country, AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))) AS country_avg_score FROM dbo.ShwetaYadav_Diabetes_Risk GROUP BY Country),
overall_avg AS (SELECT AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))) AS overall_avg_score FROM dbo.ShwetaYadav_Diabetes_Risk)
SELECT c.Country, ROUND(c.country_avg_score,2) AS country_avg_score, ROUND(o.overall_avg_score,2) AS overall_avg_score, ROUND(c.country_avg_score-o.overall_avg_score,2) AS difference_from_overall
FROM country_avg c CROSS JOIN overall_avg o
ORDER BY difference_from_overall DESC, c.Country;

-- Q16 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | EASY
-- Question: Which patients have blood glucose of 200 mg/dL or higher?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Blood_Glucose, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Blood_Glucose>=200
ORDER BY Blood_Glucose DESC, Patient_ID;

-- Q17 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | EASY
-- Question: Which patients have HbA1c at or above 6.5 percent?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, HbA1c, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE HbA1c>=6.5
ORDER BY HbA1c DESC, Patient_ID;

-- Q18 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | EASY
-- Question: Which patients have fasting blood sugar at or above 126 mg/dL?
-- Concept: Basic WHERE
SELECT Patient_ID, Fasting_Blood_Sugar, Diabetes_Risk_Score, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Fasting_Blood_Sugar>=126
ORDER BY Fasting_Blood_Sugar DESC, Patient_ID;

-- Q19 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | EASY
-- Question: Which patients have BMI of 30 or higher?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, BMI, Waist_Circumference_cm, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE BMI>=30
ORDER BY BMI DESC, Patient_ID;

-- Q20 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | EASY
-- Question: Which patients have total cholesterol of 240 or higher?
-- Concept: Basic WHERE
SELECT Patient_ID, Total_Cholesterol, HDL, LDL, Triglycerides, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Total_Cholesterol>=240
ORDER BY Total_Cholesterol DESC, Patient_ID;

-- Q21 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | MEDIUM
-- Question: What are the average glucose, HbA1c and fasting sugar values for each diabetes-risk group?
-- Concept: GROUP BY / Aggregation
SELECT Diabetes_Risk, COUNT(*) AS patient_count, ROUND(AVG(Blood_Glucose),2) AS avg_blood_glucose, ROUND(AVG(HbA1c),2) AS avg_hba1c, ROUND(AVG(Fasting_Blood_Sugar),2) AS avg_fasting_sugar
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Diabetes_Risk
ORDER BY avg_fasting_sugar DESC;

-- Q22 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | MEDIUM
-- Question: How does average HbA1c vary by BMI band?
-- Concept: GROUP BY / CASE
SELECT CASE WHEN BMI<18.5 THEN N'Underweight' WHEN BMI<25 THEN N'Normal' WHEN BMI<30 THEN N'Overweight' ELSE N'Obesity' END AS bmi_band, COUNT(*) AS patient_count, ROUND(AVG(HbA1c),2) AS avg_hba1c
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY CASE WHEN BMI<18.5 THEN N'Underweight' WHEN BMI<25 THEN N'Normal' WHEN BMI<30 THEN N'Overweight' ELSE N'Obesity' END
ORDER BY avg_hba1c DESC;

-- Q23 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | MEDIUM
-- Question: How many patients have both HbA1c at least 6.5 and fasting blood sugar at least 126?
-- Concept: GROUP BY / CASE
SELECT Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE HbA1c>=6.5 AND Fasting_Blood_Sugar>=126
GROUP BY Diabetes_Risk
ORDER BY patient_count DESC;

-- Q24 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | MEDIUM
-- Question: What are the average BMI and fasting blood sugar values by country?
-- Concept: GROUP BY / Aggregation
SELECT Country, COUNT(*) AS patient_count, ROUND(AVG(BMI),2) AS avg_bmi, ROUND(AVG(Fasting_Blood_Sugar),2) AS avg_fasting_sugar
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Country
ORDER BY avg_fasting_sugar DESC, Country;

-- Q25 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | MEDIUM
-- Question: Which countries have an average fasting blood sugar above 120 mg/dL?
-- Concept: GROUP BY / HAVING
SELECT Country, COUNT(*) AS patient_count, ROUND(AVG(Fasting_Blood_Sugar),2) AS avg_fasting_sugar
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Country
HAVING AVG(Fasting_Blood_Sugar)>120
ORDER BY avg_fasting_sugar DESC, Country;

-- Q26 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | DIFFICULT
-- Question: Which patients have the largest number of elevated metabolic markers?
-- Concept: CTE / CASE
WITH flags AS (
 SELECT Patient_ID, Country, Diabetes_Risk,
        CASE WHEN BMI>=30 THEN 1 ELSE 0 END + CASE WHEN HbA1c>=6.5 THEN 1 ELSE 0 END + CASE WHEN Fasting_Blood_Sugar>=126 THEN 1 ELSE 0 END + CASE WHEN Blood_Pressure_Systolic>=140 OR Blood_Pressure_Diastolic>=90 THEN 1 ELSE 0 END + CASE WHEN Total_Cholesterol>=240 THEN 1 ELSE 0 END AS metabolic_flag_count
 FROM dbo.ShwetaYadav_Diabetes_Risk
)
SELECT TOP (30) Patient_ID, Country, Diabetes_Risk, metabolic_flag_count
FROM flags
ORDER BY metabolic_flag_count DESC, Patient_ID;

-- Q27 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | DIFFICULT
-- Question: Rank patients within each country by HbA1c.
-- Concept: RANK Window Function
SELECT Patient_ID, Country, HbA1c, Diabetes_Risk, RANK() OVER (PARTITION BY Country ORDER BY HbA1c DESC) AS hba1c_rank
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE HbA1c IS NOT NULL
ORDER BY Country, hba1c_rank, Patient_ID;

-- Q28 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | DIFFICULT
-- Question: For each country, compare each age-ordered patient HbA1c with the previous patient record.
-- Concept: LAG Window Function
SELECT Patient_ID, Country, Age, HbA1c, LAG(HbA1c) OVER (PARTITION BY Country ORDER BY Age, Patient_ID) AS previous_hba1c, ROUND(HbA1c-LAG(HbA1c) OVER (PARTITION BY Country ORDER BY Age, Patient_ID),2) AS hba1c_difference
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Age IS NOT NULL AND HbA1c IS NOT NULL
ORDER BY Country, Age, Patient_ID;

-- Q29 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | DIFFICULT
-- Question: Create a metabolic profile view and return the patients with the highest metabolic burden.
-- Concept: VIEW
GO
CREATE OR ALTER VIEW dbo.vw_metabolic_profile AS
SELECT Patient_ID, Country, BMI, HbA1c, Fasting_Blood_Sugar, Blood_Glucose, Total_Cholesterol, Blood_Pressure_Systolic, Blood_Pressure_Diastolic, Diabetes_Risk_Score, Diabetes_Risk,
       CASE WHEN BMI>=30 THEN 1 ELSE 0 END + CASE WHEN HbA1c>=6.5 THEN 1 ELSE 0 END + CASE WHEN Fasting_Blood_Sugar>=126 THEN 1 ELSE 0 END + CASE WHEN Blood_Pressure_Systolic>=140 OR Blood_Pressure_Diastolic>=90 THEN 1 ELSE 0 END + CASE WHEN Total_Cholesterol>=240 THEN 1 ELSE 0 END AS metabolic_flag_count
FROM dbo.ShwetaYadav_Diabetes_Risk;
GO
SELECT TOP (30) Patient_ID, Country, metabolic_flag_count, Diabetes_Risk_Score, Diabetes_Risk
FROM dbo.vw_metabolic_profile
ORDER BY metabolic_flag_count DESC, Diabetes_Risk_Score DESC, Patient_ID;

-- Q30 | PERSPECTIVE 2: Metabolic Indicators and Diabetes Risk | DIFFICULT
-- Question: Compare country-level glycaemic averages with country-level lipid averages.
-- Concept: CTE / JOIN
WITH glycaemic AS (SELECT Country, AVG(Fasting_Blood_Sugar) AS avg_fasting, AVG(HbA1c) AS avg_hba1c FROM dbo.ShwetaYadav_Diabetes_Risk GROUP BY Country),
lipids AS (SELECT Country, AVG(Total_Cholesterol) AS avg_cholesterol, AVG(Triglycerides) AS avg_triglycerides FROM dbo.ShwetaYadav_Diabetes_Risk GROUP BY Country)
SELECT g.Country, ROUND(g.avg_fasting,2) AS avg_fasting, ROUND(g.avg_hba1c,2) AS avg_hba1c, ROUND(l.avg_cholesterol,2) AS avg_cholesterol, ROUND(l.avg_triglycerides,2) AS avg_triglycerides
FROM glycaemic g INNER JOIN lipids l ON g.Country=l.Country
ORDER BY avg_fasting DESC, g.Country;

-- Q31 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | EASY
-- Question: Which patients have low physical activity?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Physical_Activity_Level, Exercise_Hours_Per_Week, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Physical_Activity_Level=N'Low'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q32 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | EASY
-- Question: Which patients report poor diet quality?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Diet_Quality, Sugar_Intake_Level, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Diet_Quality=N'Poor'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q33 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | EASY
-- Question: Which patients report high sugar intake?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Sugar_Intake_Level, BMI, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Sugar_Intake_Level=N'High'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q34 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | EASY
-- Question: Which patients sleep fewer than six hours per night?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Sleep_Hours, Stress_Level, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Sleep_Hours<6
ORDER BY Sleep_Hours, Patient_ID;

-- Q35 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | EASY
-- Question: Which patients are current smokers?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Smoking_Status, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Smoking_Status=N'Current'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q36 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | MEDIUM
-- Question: What is the average risk score by physical-activity level?
-- Concept: GROUP BY / Aggregation
SELECT Physical_Activity_Level, COUNT(*) AS patient_count, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Physical_Activity_Level
ORDER BY avg_risk_score DESC;

-- Q37 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | MEDIUM
-- Question: How does risk vary by diet quality?
-- Concept: GROUP BY / Aggregation
SELECT Diet_Quality, Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Diet_Quality, Diabetes_Risk
ORDER BY Diet_Quality, Diabetes_Risk;

-- Q38 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | MEDIUM
-- Question: What is the average BMI and risk score by sugar-intake level?
-- Concept: GROUP BY / Aggregation
SELECT Sugar_Intake_Level, COUNT(*) AS patient_count, ROUND(AVG(BMI),2) AS avg_bmi, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Sugar_Intake_Level
ORDER BY avg_risk_score DESC;

-- Q39 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | MEDIUM
-- Question: How does average risk score vary by smoking status?
-- Concept: GROUP BY / Aggregation
SELECT Smoking_Status, COUNT(*) AS patient_count, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Smoking_Status
ORDER BY avg_risk_score DESC;

-- Q40 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | MEDIUM
-- Question: How many adverse lifestyle factors does each risk category show on average?
-- Concept: GROUP BY / CASE
SELECT Diabetes_Risk, ROUND(AVG(CAST((CASE WHEN Physical_Activity_Level=N'Low' THEN 1 ELSE 0 END + CASE WHEN Diet_Quality=N'Poor' THEN 1 ELSE 0 END + CASE WHEN Sugar_Intake_Level=N'High' THEN 1 ELSE 0 END + CASE WHEN Sleep_Hours<6 THEN 1 ELSE 0 END + CASE WHEN Smoking_Status=N'Current' THEN 1 ELSE 0 END + CASE WHEN Alcohol_Consumption=N'Frequently' THEN 1 ELSE 0 END + CASE WHEN Stress_Level=N'High' THEN 1 ELSE 0 END) AS DECIMAL(10,2))),2) AS avg_lifestyle_flags
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Diabetes_Risk
ORDER BY avg_lifestyle_flags DESC;

-- Q41 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | DIFFICULT
-- Question: Which patients have the highest combined lifestyle-risk score?
-- Concept: CTE / CASE
WITH lifestyle AS (
 SELECT Patient_ID, Country, Diabetes_Risk_Score, Diabetes_Risk,
        CASE WHEN Physical_Activity_Level=N'Low' THEN 1 ELSE 0 END + CASE WHEN Diet_Quality=N'Poor' THEN 1 ELSE 0 END + CASE WHEN Sugar_Intake_Level=N'High' THEN 1 ELSE 0 END + CASE WHEN Sleep_Hours<6 THEN 1 ELSE 0 END + CASE WHEN Smoking_Status=N'Current' THEN 1 ELSE 0 END + CASE WHEN Alcohol_Consumption=N'Frequently' THEN 1 ELSE 0 END + CASE WHEN Stress_Level=N'High' THEN 1 ELSE 0 END AS lifestyle_flag_count
 FROM dbo.ShwetaYadav_Diabetes_Risk
)
SELECT TOP (30) Patient_ID, Country, lifestyle_flag_count, Diabetes_Risk_Score, Diabetes_Risk
FROM lifestyle
ORDER BY lifestyle_flag_count DESC, Diabetes_Risk_Score DESC, Patient_ID;

-- Q42 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | DIFFICULT
-- Question: Create a reusable lifestyle profile view and summarise patients by lifestyle burden.
-- Concept: VIEW
GO
CREATE OR ALTER VIEW dbo.vw_lifestyle_profile AS
SELECT Patient_ID, Country, Physical_Activity_Level, Diet_Quality, Sugar_Intake_Level, Sleep_Hours, Stress_Level, Smoking_Status, Alcohol_Consumption, Diabetes_Risk_Score, Diabetes_Risk,
       CASE WHEN Physical_Activity_Level=N'Low' THEN 1 ELSE 0 END + CASE WHEN Diet_Quality=N'Poor' THEN 1 ELSE 0 END + CASE WHEN Sugar_Intake_Level=N'High' THEN 1 ELSE 0 END + CASE WHEN Sleep_Hours<6 THEN 1 ELSE 0 END + CASE WHEN Smoking_Status=N'Current' THEN 1 ELSE 0 END + CASE WHEN Alcohol_Consumption=N'Frequently' THEN 1 ELSE 0 END + CASE WHEN Stress_Level=N'High' THEN 1 ELSE 0 END AS lifestyle_flag_count
FROM dbo.ShwetaYadav_Diabetes_Risk;
GO
SELECT lifestyle_flag_count, Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.vw_lifestyle_profile
GROUP BY lifestyle_flag_count, Diabetes_Risk
ORDER BY lifestyle_flag_count DESC, Diabetes_Risk;

-- Q43 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | DIFFICULT
-- Question: Rank countries by the percentage of patients with three or more adverse lifestyle factors.
-- Concept: CTE / Window Function
WITH country_lifestyle AS (
 SELECT Country, COUNT(*) AS patient_count, SUM(CASE WHEN lifestyle_flag_count>=3 THEN 1 ELSE 0 END) AS high_lifestyle_burden
 FROM dbo.vw_lifestyle_profile
 GROUP BY Country
)
SELECT Country, patient_count, high_lifestyle_burden, ROUND(100.0*high_lifestyle_burden/patient_count,2) AS burden_pct, RANK() OVER (ORDER BY 1.0*high_lifestyle_burden/patient_count DESC) AS burden_rank
FROM country_lifestyle
ORDER BY burden_rank, Country;

-- Q44 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | DIFFICULT
-- Question: Divide patients into four exercise-hour quartiles and compare average diabetes-risk scores.
-- Concept: NTILE Window Function
WITH exercise_groups AS (
 SELECT Patient_ID, Exercise_Hours_Per_Week, Diabetes_Risk_Score, NTILE(4) OVER (ORDER BY Exercise_Hours_Per_Week) AS exercise_quartile
 FROM dbo.ShwetaYadav_Diabetes_Risk
 WHERE Exercise_Hours_Per_Week IS NOT NULL
)
SELECT exercise_quartile, COUNT(*) AS patient_count, ROUND(MIN(Exercise_Hours_Per_Week),1) AS min_exercise_hours, ROUND(MAX(Exercise_Hours_Per_Week),1) AS max_exercise_hours, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM exercise_groups
GROUP BY exercise_quartile
ORDER BY exercise_quartile;

-- Q45 | PERSPECTIVE 3: Lifestyle and Behavioural Risk Factors | DIFFICULT
-- Question: Compare country lifestyle burden with country average diabetes-risk score.
-- Concept: CTE / JOIN
WITH lifestyle AS (SELECT Country, AVG(CAST(lifestyle_flag_count AS DECIMAL(10,2))) AS avg_lifestyle_flags FROM dbo.vw_lifestyle_profile GROUP BY Country),
risk AS (SELECT Country, AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))) AS avg_risk_score FROM dbo.ShwetaYadav_Diabetes_Risk GROUP BY Country)
SELECT l.Country, ROUND(l.avg_lifestyle_flags,2) AS avg_lifestyle_flags, ROUND(r.avg_risk_score,2) AS avg_risk_score
FROM lifestyle l INNER JOIN risk r ON l.Country=r.Country
ORDER BY avg_lifestyle_flags DESC, avg_risk_score DESC;

-- Q46 | PERSPECTIVE 4: Comorbidities and Medical History | EASY
-- Question: Which patients have a family history of diabetes?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Family_History_Diabetes, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Family_History_Diabetes=N'Yes'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q47 | PERSPECTIVE 4: Comorbidities and Medical History | EASY
-- Question: Which patients have hypertension?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Blood_Pressure_Systolic, Blood_Pressure_Diastolic, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Hypertension=N'Yes'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q48 | PERSPECTIVE 4: Comorbidities and Medical History | EASY
-- Question: Which patients have heart disease?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Heart_Disease, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Heart_Disease=N'Yes'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q49 | PERSPECTIVE 4: Comorbidities and Medical History | EASY
-- Question: Which patients have fatty liver?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Fatty_Liver, BMI, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Fatty_Liver=N'Yes'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q50 | PERSPECTIVE 4: Comorbidities and Medical History | EASY
-- Question: Which patients have PCOS?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Gender, Country, PCOS, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE PCOS=N'Yes'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q51 | PERSPECTIVE 4: Comorbidities and Medical History | MEDIUM
-- Question: How does average risk score differ by family-history status?
-- Concept: GROUP BY / Aggregation
SELECT Family_History_Diabetes, COUNT(*) AS patient_count, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Family_History_Diabetes
ORDER BY avg_risk_score DESC;

-- Q52 | PERSPECTIVE 4: Comorbidities and Medical History | MEDIUM
-- Question: How does average risk score differ by hypertension status?
-- Concept: GROUP BY / Aggregation
SELECT Hypertension, COUNT(*) AS patient_count, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Hypertension
ORDER BY avg_risk_score DESC;

-- Q53 | PERSPECTIVE 4: Comorbidities and Medical History | MEDIUM
-- Question: How many recorded comorbidities does each risk group have on average?
-- Concept: GROUP BY / CASE
SELECT Diabetes_Risk, ROUND(AVG(CAST((CASE WHEN Hypertension=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Heart_Disease=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Fatty_Liver=N'Yes' THEN 1 ELSE 0 END + CASE WHEN PCOS=N'Yes' THEN 1 ELSE 0 END) AS DECIMAL(10,2))),2) AS avg_comorbidity_count
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Diabetes_Risk
ORDER BY avg_comorbidity_count DESC;

-- Q54 | PERSPECTIVE 4: Comorbidities and Medical History | MEDIUM
-- Question: How many high-risk patients have at least two recorded comorbidities?
-- Concept: GROUP BY / CASE
SELECT COUNT(*) AS high_risk_with_multiple_conditions
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Diabetes_Risk=N'High' AND (CASE WHEN Hypertension=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Heart_Disease=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Fatty_Liver=N'Yes' THEN 1 ELSE 0 END + CASE WHEN PCOS=N'Yes' THEN 1 ELSE 0 END)>=2;

-- Q55 | PERSPECTIVE 4: Comorbidities and Medical History | MEDIUM
-- Question: How does diabetes risk vary by medication-adherence level?
-- Concept: GROUP BY / Aggregation
SELECT Medication_Adherence, Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Medication_Adherence, Diabetes_Risk
ORDER BY Medication_Adherence, Diabetes_Risk;

-- Q56 | PERSPECTIVE 4: Comorbidities and Medical History | DIFFICULT
-- Question: Which patients have the greatest comorbidity burden?
-- Concept: CTE / CASE
WITH burden AS (
 SELECT Patient_ID, Country, Diabetes_Risk_Score, Diabetes_Risk,
        CASE WHEN Hypertension=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Heart_Disease=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Fatty_Liver=N'Yes' THEN 1 ELSE 0 END + CASE WHEN PCOS=N'Yes' THEN 1 ELSE 0 END AS comorbidity_count
 FROM dbo.ShwetaYadav_Diabetes_Risk
)
SELECT TOP (30) Patient_ID, Country, comorbidity_count, Diabetes_Risk_Score, Diabetes_Risk
FROM burden
ORDER BY comorbidity_count DESC, Diabetes_Risk_Score DESC, Patient_ID;

-- Q57 | PERSPECTIVE 4: Comorbidities and Medical History | DIFFICULT
-- Question: Within each comorbidity count, rank patients by diabetes-risk score.
-- Concept: Window Function
WITH burden AS (
 SELECT Patient_ID, Country, Diabetes_Risk_Score, Diabetes_Risk,
        CASE WHEN Hypertension=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Heart_Disease=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Fatty_Liver=N'Yes' THEN 1 ELSE 0 END + CASE WHEN PCOS=N'Yes' THEN 1 ELSE 0 END AS comorbidity_count
 FROM dbo.ShwetaYadav_Diabetes_Risk
)
SELECT Patient_ID, Country, comorbidity_count, Diabetes_Risk_Score, RANK() OVER (PARTITION BY comorbidity_count ORDER BY Diabetes_Risk_Score DESC) AS risk_rank
FROM burden
ORDER BY comorbidity_count DESC, risk_rank, Patient_ID;

-- Q58 | PERSPECTIVE 4: Comorbidities and Medical History | DIFFICULT
-- Question: Create a reusable condition profile and summarise diabetes risk by comorbidity burden.
-- Concept: VIEW
GO
CREATE OR ALTER VIEW dbo.vw_condition_profile AS
SELECT Patient_ID, Country, Hypertension, Heart_Disease, Fatty_Liver, PCOS, Family_History_Diabetes, Medication_Adherence, Diabetes_Risk_Score, Diabetes_Risk,
       CASE WHEN Hypertension=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Heart_Disease=N'Yes' THEN 1 ELSE 0 END + CASE WHEN Fatty_Liver=N'Yes' THEN 1 ELSE 0 END + CASE WHEN PCOS=N'Yes' THEN 1 ELSE 0 END AS comorbidity_count
FROM dbo.ShwetaYadav_Diabetes_Risk;
GO
SELECT comorbidity_count, Diabetes_Risk, COUNT(*) AS patient_count
FROM dbo.vw_condition_profile
GROUP BY comorbidity_count, Diabetes_Risk
ORDER BY comorbidity_count DESC, Diabetes_Risk;

-- Q59 | PERSPECTIVE 4: Comorbidities and Medical History | DIFFICULT
-- Question: Rank countries by the prevalence of two or more recorded comorbidities.
-- Concept: CTE / Window Function
WITH country_conditions AS (
 SELECT Country, COUNT(*) AS patient_count, SUM(CASE WHEN comorbidity_count>=2 THEN 1 ELSE 0 END) AS multiple_condition_count
 FROM dbo.vw_condition_profile
 GROUP BY Country
)
SELECT Country, patient_count, multiple_condition_count, ROUND(100.0*multiple_condition_count/patient_count,2) AS multiple_condition_pct, RANK() OVER (ORDER BY 1.0*multiple_condition_count/patient_count DESC) AS prevalence_rank
FROM country_conditions
ORDER BY prevalence_rank, Country;

-- Q60 | PERSPECTIVE 4: Comorbidities and Medical History | DIFFICULT
-- Question: Compare country comorbidity burden with country metabolic burden.
-- Concept: CTE / JOIN
WITH conditions AS (SELECT Country, AVG(CAST(comorbidity_count AS DECIMAL(10,2))) AS avg_comorbidity_count FROM dbo.vw_condition_profile GROUP BY Country),
metabolic AS (SELECT Country, AVG(CAST(metabolic_flag_count AS DECIMAL(10,2))) AS avg_metabolic_flags FROM dbo.vw_metabolic_profile GROUP BY Country)
SELECT c.Country, ROUND(c.avg_comorbidity_count,2) AS avg_comorbidity_count, ROUND(m.avg_metabolic_flags,2) AS avg_metabolic_flags
FROM conditions c INNER JOIN metabolic m ON c.Country=m.Country
ORDER BY avg_comorbidity_count DESC, avg_metabolic_flags DESC;

-- Q61 | PERSPECTIVE 5: Screening Priorities and Care Planning | EASY
-- Question: Which patients are marked as needing a doctor consultation?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Diabetes_Risk_Score, Diabetes_Risk, Doctor_Consultation_Needed
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Doctor_Consultation_Needed=N'Yes'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q62 | PERSPECTIVE 5: Screening Priorities and Care Planning | EASY
-- Question: Which high-risk patients are marked as needing a consultation?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Diabetes_Risk_Score, Doctor_Consultation_Needed
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Diabetes_Risk=N'High' AND Doctor_Consultation_Needed=N'Yes'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q63 | PERSPECTIVE 5: Screening Priorities and Care Planning | EASY
-- Question: Which patients have poor medication adherence?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Medication_Adherence, Diabetes_Risk_Score, Diabetes_Risk
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Medication_Adherence=N'Poor'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q64 | PERSPECTIVE 5: Screening Priorities and Care Planning | EASY
-- Question: Which urban patients are high risk?
-- Concept: Basic WHERE
SELECT Patient_ID, Country, Residence_Type, Diabetes_Risk_Score
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Residence_Type=N'Urban' AND Diabetes_Risk=N'High'
ORDER BY Diabetes_Risk_Score DESC, Patient_ID;

-- Q65 | PERSPECTIVE 5: Screening Priorities and Care Planning | EASY
-- Question: Which patients aged 60 or older are high risk?
-- Concept: Basic WHERE
SELECT Patient_ID, Age, Country, Diabetes_Risk_Score
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Age>=60 AND Diabetes_Risk=N'High'
ORDER BY Diabetes_Risk_Score DESC, Age DESC;

-- Q66 | PERSPECTIVE 5: Screening Priorities and Care Planning | MEDIUM
-- Question: What percentage of each risk group is marked as needing a doctor consultation?
-- Concept: GROUP BY / CASE
SELECT Diabetes_Risk, COUNT(*) AS patient_count, SUM(CASE WHEN Doctor_Consultation_Needed=N'Yes' THEN 1 ELSE 0 END) AS consultation_count, ROUND(100.0*SUM(CASE WHEN Doctor_Consultation_Needed=N'Yes' THEN 1 ELSE 0 END)/COUNT(*),2) AS consultation_pct
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Diabetes_Risk
ORDER BY consultation_pct DESC;

-- Q67 | PERSPECTIVE 5: Screening Priorities and Care Planning | MEDIUM
-- Question: How does average risk score vary by work type and residence type?
-- Concept: GROUP BY / Aggregation
SELECT Work_Type, Residence_Type, COUNT(*) AS patient_count, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Work_Type, Residence_Type
ORDER BY avg_risk_score DESC, Work_Type, Residence_Type;

-- Q68 | PERSPECTIVE 5: Screening Priorities and Care Planning | MEDIUM
-- Question: Assign each patient a simple screening-priority band from risk, consultation need and adherence.
-- Concept: CASE Expression
SELECT TOP (50) Patient_ID, Country, Diabetes_Risk_Score, Diabetes_Risk, Doctor_Consultation_Needed, Medication_Adherence,
       CASE WHEN Diabetes_Risk=N'High' OR (Diabetes_Risk=N'Moderate' AND Doctor_Consultation_Needed=N'Yes') THEN N'Priority 1' WHEN Medication_Adherence=N'Poor' OR Diabetes_Risk=N'Moderate' THEN N'Priority 2' ELSE N'Priority 3' END AS screening_priority
FROM dbo.ShwetaYadav_Diabetes_Risk
ORDER BY CASE WHEN Diabetes_Risk=N'High' OR (Diabetes_Risk=N'Moderate' AND Doctor_Consultation_Needed=N'Yes') THEN 1 WHEN Medication_Adherence=N'Poor' OR Diabetes_Risk=N'Moderate' THEN 2 ELSE 3 END, Diabetes_Risk_Score DESC, Patient_ID;

-- Q69 | PERSPECTIVE 5: Screening Priorities and Care Planning | MEDIUM
-- Question: Which countries have the largest number of high-risk patients marked for consultation?
-- Concept: GROUP BY / CASE
SELECT Country, COUNT(*) AS priority_patient_count
FROM dbo.ShwetaYadav_Diabetes_Risk
WHERE Diabetes_Risk=N'High' AND Doctor_Consultation_Needed=N'Yes'
GROUP BY Country
ORDER BY priority_patient_count DESC, Country;

-- Q70 | PERSPECTIVE 5: Screening Priorities and Care Planning | MEDIUM
-- Question: Which countries have an average risk score of at least 45?
-- Concept: GROUP BY / HAVING
SELECT Country, COUNT(*) AS patient_count, ROUND(AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2))),2) AS avg_risk_score
FROM dbo.ShwetaYadav_Diabetes_Risk
GROUP BY Country
HAVING AVG(CAST(Diabetes_Risk_Score AS DECIMAL(10,2)))>=45
ORDER BY avg_risk_score DESC, Country;

-- Q71 | PERSPECTIVE 5: Screening Priorities and Care Planning | DIFFICULT
-- Question: Create a reusable screening-priority view and return the 30 highest-priority patients.
-- Concept: VIEW
GO
CREATE OR ALTER VIEW dbo.vw_screening_priority AS
SELECT p.Patient_ID, p.Country, p.Age, p.Gender, p.Residence_Type, p.Diabetes_Risk_Score, p.Diabetes_Risk, p.Doctor_Consultation_Needed, p.Medication_Adherence,
       m.metabolic_flag_count, l.lifestyle_flag_count, c.comorbidity_count,
       p.Diabetes_Risk_Score + 5*m.metabolic_flag_count + 3*l.lifestyle_flag_count + 4*c.comorbidity_count + CASE WHEN p.Doctor_Consultation_Needed=N'Yes' THEN 5 ELSE 0 END + CASE WHEN p.Medication_Adherence=N'Poor' THEN 3 ELSE 0 END AS priority_score
FROM dbo.ShwetaYadav_Diabetes_Risk p
INNER JOIN dbo.vw_metabolic_profile m ON p.Patient_ID=m.Patient_ID
INNER JOIN dbo.vw_lifestyle_profile l ON p.Patient_ID=l.Patient_ID
INNER JOIN dbo.vw_condition_profile c ON p.Patient_ID=c.Patient_ID;
GO
SELECT TOP (30) Patient_ID, Country, Diabetes_Risk, metabolic_flag_count, lifestyle_flag_count, comorbidity_count, priority_score
FROM dbo.vw_screening_priority
ORDER BY priority_score DESC, Patient_ID;

-- Q72 | PERSPECTIVE 5: Screening Priorities and Care Planning | DIFFICULT
-- Question: Rank patients within each country by screening-priority score.
-- Concept: RANK Window Function
SELECT Patient_ID, Country, Diabetes_Risk, priority_score, RANK() OVER (PARTITION BY Country ORDER BY priority_score DESC) AS country_priority_rank
FROM dbo.vw_screening_priority
ORDER BY Country, country_priority_rank, Patient_ID;

-- Q73 | PERSPECTIVE 5: Screening Priorities and Care Planning | DIFFICULT
-- Question: Divide all patients into five risk-score groups and compare consultation rates.
-- Concept: NTILE Window Function
WITH risk_groups AS (
 SELECT Patient_ID, Diabetes_Risk_Score, Doctor_Consultation_Needed, NTILE(5) OVER (ORDER BY Diabetes_Risk_Score) AS risk_quintile
 FROM dbo.ShwetaYadav_Diabetes_Risk
)
SELECT risk_quintile, COUNT(*) AS patient_count, MIN(Diabetes_Risk_Score) AS min_risk_score, MAX(Diabetes_Risk_Score) AS max_risk_score, ROUND(100.0*SUM(CASE WHEN Doctor_Consultation_Needed=N'Yes' THEN 1 ELSE 0 END)/COUNT(*),2) AS consultation_pct
FROM risk_groups
GROUP BY risk_quintile
ORDER BY risk_quintile;

-- Q74 | PERSPECTIVE 5: Screening Priorities and Care Planning | DIFFICULT
-- Question: Which moderate-risk patients are not marked for consultation but have multiple additional risk flags?
-- Concept: CTE / Exception Analysis
WITH combined AS (
 SELECT p.Patient_ID, p.Country, p.Diabetes_Risk_Score, p.Doctor_Consultation_Needed, m.metabolic_flag_count, l.lifestyle_flag_count, c.comorbidity_count
 FROM dbo.ShwetaYadav_Diabetes_Risk p
 INNER JOIN dbo.vw_metabolic_profile m ON p.Patient_ID=m.Patient_ID
 INNER JOIN dbo.vw_lifestyle_profile l ON p.Patient_ID=l.Patient_ID
 INNER JOIN dbo.vw_condition_profile c ON p.Patient_ID=c.Patient_ID
 WHERE p.Diabetes_Risk=N'Moderate' AND p.Doctor_Consultation_Needed=N'No'
)
SELECT Patient_ID, Country, Diabetes_Risk_Score, metabolic_flag_count, lifestyle_flag_count, comorbidity_count
FROM combined
WHERE metabolic_flag_count>=2 OR lifestyle_flag_count>=3 OR comorbidity_count>=2
ORDER BY Diabetes_Risk_Score DESC, metabolic_flag_count DESC, Patient_ID;

-- Q75 | PERSPECTIVE 5: Screening Priorities and Care Planning | DIFFICULT
-- Question: Rank countries by a combined screening burden using high-risk prevalence and average priority score.
-- Concept: CTE / JOIN / Window Function
WITH risk_summary AS (
 SELECT Country, COUNT(*) AS patient_count, SUM(CASE WHEN Diabetes_Risk=N'High' THEN 1 ELSE 0 END) AS high_risk_count
 FROM dbo.ShwetaYadav_Diabetes_Risk
 GROUP BY Country
), priority_summary AS (
 SELECT Country, AVG(CAST(priority_score AS DECIMAL(10,2))) AS avg_priority_score
 FROM dbo.vw_screening_priority
 GROUP BY Country
), combined AS (
 SELECT r.Country, r.patient_count, r.high_risk_count, 100.0*r.high_risk_count/r.patient_count AS high_risk_pct, p.avg_priority_score
 FROM risk_summary r INNER JOIN priority_summary p ON r.Country=p.Country
)
SELECT Country, patient_count, high_risk_count, ROUND(high_risk_pct,2) AS high_risk_pct, ROUND(avg_priority_score,2) AS avg_priority_score, RANK() OVER (ORDER BY high_risk_pct DESC, avg_priority_score DESC) AS screening_burden_rank
FROM combined
ORDER BY screening_burden_rank, Country;
