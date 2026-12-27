-- Run this after importing ShwetaYadav_Diabetes_Risk.csv.
-- It does not change any data.

IF OBJECT_ID(N'dbo.ShwetaYadav_Diabetes_Risk', N'U') IS NULL
BEGIN
    PRINT 'TABLE NOT FOUND: import ShwetaYadav_Diabetes_Risk.csv into this database and keep the table name ShwetaYadav_Diabetes_Risk.';
END
ELSE
BEGIN
    EXEC(N'
        SELECT COUNT(*) AS row_count,
               COUNT(DISTINCT Patient_ID) AS unique_patient_ids,
               COUNT(DISTINCT Country) AS country_count
        FROM dbo.ShwetaYadav_Diabetes_Risk;

        SELECT Diabetes_Risk, COUNT(*) AS patient_count
        FROM dbo.ShwetaYadav_Diabetes_Risk
        GROUP BY Diabetes_Risk
        ORDER BY patient_count DESC;
    ');
END;
