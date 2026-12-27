IF OBJECT_ID(N'dbo.vw_screening_priority', N'V') IS NOT NULL DROP VIEW dbo.vw_screening_priority;
GO
IF OBJECT_ID(N'dbo.vw_condition_profile', N'V') IS NOT NULL DROP VIEW dbo.vw_condition_profile;
GO
IF OBJECT_ID(N'dbo.vw_lifestyle_profile', N'V') IS NOT NULL DROP VIEW dbo.vw_lifestyle_profile;
GO
IF OBJECT_ID(N'dbo.vw_metabolic_profile', N'V') IS NOT NULL DROP VIEW dbo.vw_metabolic_profile;
GO
IF OBJECT_ID(N'dbo.vw_patient_profile', N'V') IS NOT NULL DROP VIEW dbo.vw_patient_profile;
GO
IF OBJECT_ID(N'dbo.ShwetaYadav_Diabetes_Risk', N'U') IS NOT NULL DROP TABLE dbo.ShwetaYadav_Diabetes_Risk;
GO

CREATE TABLE dbo.ShwetaYadav_Diabetes_Risk (
    [Patient_ID] INT NOT NULL,
    [Age] DECIMAL(5,1) NOT NULL,
    [Gender] NVARCHAR(20) NOT NULL,
    [Country] NVARCHAR(60) NOT NULL,
    [Height_cm] DECIMAL(6,1) NOT NULL,
    [Weight_kg] DECIMAL(6,1) NOT NULL,
    [BMI] DECIMAL(6,1) NOT NULL,
    [Waist_Circumference_cm] DECIMAL(6,1) NOT NULL,
    [Blood_Glucose] DECIMAL(7,1) NOT NULL,
    [HbA1c] DECIMAL(5,1) NOT NULL,
    [Fasting_Blood_Sugar] DECIMAL(7,1) NOT NULL,
    [Insulin_Level] DECIMAL(8,1) NOT NULL,
    [Blood_Pressure_Systolic] INT NOT NULL,
    [Blood_Pressure_Diastolic] INT NOT NULL,
    [Total_Cholesterol] DECIMAL(7,1) NOT NULL,
    [HDL] DECIMAL(7,1) NOT NULL,
    [LDL] DECIMAL(7,1) NOT NULL,
    [Triglycerides] DECIMAL(8,1) NOT NULL,
    [Heart_Rate] INT NOT NULL,
    [Physical_Activity_Level] NVARCHAR(20) NOT NULL,
    [Exercise_Hours_Per_Week] DECIMAL(6,1) NOT NULL,
    [Daily_Walking_Minutes] DECIMAL(6,1) NOT NULL,
    [Diet_Quality] NVARCHAR(20) NOT NULL,
    [Sugar_Intake_Level] NVARCHAR(20) NOT NULL,
    [Sleep_Hours] DECIMAL(5,1) NOT NULL,
    [Stress_Level] NVARCHAR(20) NOT NULL,
    [Smoking_Status] NVARCHAR(30) NOT NULL,
    [Alcohol_Consumption] NVARCHAR(30) NOT NULL,
    [Family_History_Diabetes] NVARCHAR(10) NOT NULL,
    [Hypertension] NVARCHAR(10) NOT NULL,
    [Heart_Disease] NVARCHAR(10) NOT NULL,
    [Fatty_Liver] NVARCHAR(10) NOT NULL,
    [PCOS] NVARCHAR(10) NOT NULL,
    [Medication_Adherence] NVARCHAR(20) NOT NULL,
    [Work_Type] NVARCHAR(30) NOT NULL,
    [Residence_Type] NVARCHAR(20) NOT NULL,
    [Daily_Water_Intake_L] DECIMAL(5,1) NOT NULL,
    [Diabetes_Risk_Score] INT NOT NULL,
    [Doctor_Consultation_Needed] NVARCHAR(10) NOT NULL,
    [Diabetes_Risk] NVARCHAR(20) NOT NULL,
    CONSTRAINT PK_ShwetaYadav_Diabetes_Risk PRIMARY KEY ([Patient_ID])
);
GO

