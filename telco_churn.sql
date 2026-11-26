/* =====================================================================
   TELCO CUSTOMER CHURN - CLEANING & ANALYSIS IN MySQL
   Dataset : WA_Fn-UseC_-Telco-Customer-Churn.csv (7,043 rows, 21 columns)
   Goal    : Find out who churns, and why, so the company can retain customers
   Sections: 1. Import  2. Clean  3. Analyse  4. Export
   ===================================================================== */


/* =====================================================================
   1. IMPORT
   Create the database and a RAW table that mirrors the CSV.
   TotalCharges is VARCHAR here on purpose: 11 rows contain a blank space,
   and MySQL would reject or silently zero them if the column were DECIMAL.
   We convert it properly in the cleaning step.
   ===================================================================== */
-- Using your existing database (already created)
USE sql_practice;

/* ALREADY DONE - telco_raw is created and loaded (7,043 rows). Do NOT run this block again:
DROP TABLE IF EXISTS telco_raw;
CREATE TABLE telco_raw (
    customerID        VARCHAR(20),
    gender            VARCHAR(10),
    SeniorCitizen     TINYINT,          -- 0 / 1 in the raw file
    Partner           VARCHAR(5),
    Dependents        VARCHAR(5),
    tenure            INT,              -- months with the company
    PhoneService      VARCHAR(5),
    MultipleLines     VARCHAR(30),
    InternetService   VARCHAR(20),
    OnlineSecurity    VARCHAR(30),
    OnlineBackup      VARCHAR(30),
    DeviceProtection  VARCHAR(30),
    TechSupport       VARCHAR(30),
    StreamingTV       VARCHAR(30),
    StreamingMovies   VARCHAR(30),
    Contract          VARCHAR(20),
    PaperlessBilling  VARCHAR(5),
    PaymentMethod     VARCHAR(40),
    MonthlyCharges    DECIMAL(8,2),
    TotalCharges      VARCHAR(20),      -- text for now (see note above)
    Churn             VARCHAR(5)
);

*/

/* Load the CSV.
   Option A (easiest): MySQL Workbench > right-click telco_raw > Table Data Import Wizard.
   Option B: the command below. Needs local_infile enabled:
       SET GLOBAL local_infile = 1;   -- and connect with "OPT_LOCAL_INFILE=1" in Workbench
   Change the path to where you saved the CSV. If rows load wrongly,
   change '\n' to '\r\n' (Windows line endings).                           */
-- LOAD DATA LOCAL INFILE 'C:/path/to/WA_Fn-UseC_-Telco-Customer-Churn.csv'
-- INTO TABLE telco_raw
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 LINES;

-- Sanity check: expect 7043
SELECT COUNT(*) AS total_rows FROM telco_raw;


/* =====================================================================
   2. CLEAN
   ===================================================================== */

/* 2.1 NULLs and blanks - count missing or empty values in every column.
   (Blanks are not NULL in MySQL, so we test for both. Use LENGTH(TRIM(col)) = 0
   to detect empty text safely.)                                           */
SELECT
    SUM(customerID       IS NULL OR TRIM(customerID)       = '') AS customerID_missing,
    SUM(gender           IS NULL OR TRIM(gender)           = '') AS gender_missing,
    SUM(SeniorCitizen    IS NULL)                                AS senior_missing,
    SUM(Partner          IS NULL OR TRIM(Partner)          = '') AS partner_missing,
    SUM(Dependents       IS NULL OR TRIM(Dependents)       = '') AS dependents_missing,
    SUM(tenure           IS NULL)                                AS tenure_missing,
    SUM(PhoneService     IS NULL OR TRIM(PhoneService)     = '') AS phone_missing,
    SUM(MultipleLines    IS NULL OR TRIM(MultipleLines)    = '') AS multiplelines_missing,
    SUM(InternetService  IS NULL OR TRIM(InternetService)  = '') AS internet_missing,
    SUM(OnlineSecurity   IS NULL OR TRIM(OnlineSecurity)   = '') AS security_missing,
    SUM(OnlineBackup     IS NULL OR TRIM(OnlineBackup)     = '') AS backup_missing,
    SUM(DeviceProtection IS NULL OR TRIM(DeviceProtection) = '') AS protection_missing,
    SUM(TechSupport      IS NULL OR TRIM(TechSupport)      = '') AS techsupport_missing,
    SUM(StreamingTV      IS NULL OR TRIM(StreamingTV)      = '') AS streamingtv_missing,
    SUM(StreamingMovies  IS NULL OR TRIM(StreamingMovies)  = '') AS streamingmovies_missing,
    SUM(Contract         IS NULL OR TRIM(Contract)         = '') AS contract_missing,
    SUM(PaperlessBilling IS NULL OR TRIM(PaperlessBilling) = '') AS paperless_missing,
    SUM(PaymentMethod    IS NULL OR TRIM(PaymentMethod)    = '') AS payment_missing,
    SUM(MonthlyCharges   IS NULL)                                AS monthly_missing,
    SUM(TotalCharges     IS NULL OR TRIM(TotalCharges)     = '') AS totalcharges_missing,  -- expect 11
    SUM(Churn            IS NULL OR TRIM(Churn)            = '') AS churn_missing
FROM telco_raw;

/* 2.2 Look at the 11 blank TotalCharges rows.
   Every one has tenure = 0: they are brand-new customers who have not been
   billed yet, so a missing total is expected, not an error.               */
SELECT customerID, tenure, MonthlyCharges, TotalCharges, Churn
FROM telco_raw
WHERE TRIM(TotalCharges) = '';

/* DECISION: set blank TotalCharges to 0 (do NOT delete the rows).
   Why: these customers have not completed a billing cycle, so the amount
   billed to date genuinely is 0. Deleting would throw away 11 valid
   customers (all Churn = No) and slightly overstate the churn rate.
   Using NULL would also work, but 0 keeps SUM/AVG and Excel pivots simple. */

/* 2.3 Duplicate customerIDs - expect zero rows returned. */
SELECT customerID, COUNT(*) AS occurrences
FROM telco_raw
GROUP BY customerID
HAVING COUNT(*) > 1;

/* 2.4 Build the CLEAN table in one step (keeps telco_raw untouched).
   - TRIM removes stray spaces from every text column
   - TotalCharges -> DECIMAL(10,2), blanks -> 0
   - SeniorCitizen 0/1 -> No/Yes
   - Tenure_Group via CASE
   - Contract values renamed
   - Churn_Flag (1/0) added so we can use SUM/AVG for churn rates          */
DROP TABLE IF EXISTS telco_clean;
CREATE TABLE telco_clean AS
SELECT
    TRIM(customerID)                              AS CustomerID,
    TRIM(gender)                                  AS Gender,
    CASE WHEN SeniorCitizen = 1 THEN 'Yes' ELSE 'No' END AS SeniorCitizen,
    TRIM(Partner)                                 AS Partner,
    TRIM(Dependents)                              AS Dependents,
    tenure                                        AS Tenure,
    CASE
        WHEN tenure BETWEEN 0  AND 12 THEN 'Short'
        WHEN tenure BETWEEN 13 AND 24 THEN 'Intermediate'
        ELSE 'Long'                                -- 25+ months
    END                                           AS Tenure_Group,
    TRIM(PhoneService)                            AS PhoneService,
    TRIM(MultipleLines)                           AS MultipleLines,
    TRIM(InternetService)                         AS InternetService,
    TRIM(OnlineSecurity)                          AS OnlineSecurity,
    TRIM(OnlineBackup)                            AS OnlineBackup,
    TRIM(DeviceProtection)                        AS DeviceProtection,
    TRIM(TechSupport)                             AS TechSupport,
    TRIM(StreamingTV)                             AS StreamingTV,
    TRIM(StreamingMovies)                         AS StreamingMovies,
    CASE TRIM(Contract)
        WHEN 'Month-to-month' THEN 'Monthly'
        WHEN 'One year'       THEN 'Annually'
        WHEN 'Two year'       THEN 'Biennially'
        ELSE TRIM(Contract)
    END                                           AS Contract,
    TRIM(PaperlessBilling)                        AS PaperlessBilling,
    TRIM(PaymentMethod)                           AS PaymentMethod,
    MonthlyCharges                                AS MonthlyCharges,
    CAST(IF(LENGTH(TRIM(TotalCharges)) = 0, '0', TRIM(TotalCharges)) AS DECIMAL(10,2)) AS TotalCharges,  -- blank -> 0
    TRIM(Churn)                                   AS Churn,
    CASE WHEN TRIM(Churn) = 'Yes' THEN 1 ELSE 0 END AS Churn_Flag
FROM telco_raw;

ALTER TABLE telco_clean ADD PRIMARY KEY (CustomerID);

/* 2.5 Verify the cleaning. */
SELECT COUNT(*) AS rows_in_clean FROM telco_clean;                      -- 7043
SELECT COUNT(*) AS blank_totalcharges FROM telco_clean WHERE TotalCharges IS NULL;   -- 0
SELECT Tenure_Group, MIN(Tenure) AS min_tenure, MAX(Tenure) AS max_tenure, COUNT(*) AS customers
FROM telco_clean GROUP BY Tenure_Group;
SELECT Contract, COUNT(*) AS customers FROM telco_clean GROUP BY Contract;
SELECT SeniorCitizen, COUNT(*) AS customers FROM telco_clean GROUP BY SeniorCitizen;
DESCRIBE telco_clean;                                                    -- confirm data types


/* =====================================================================
   3. ANALYSE
   Churn rate (%) = churned customers / total customers * 100
   Every query below follows the same pattern, so only the GROUP BY column changes.
   ===================================================================== */

/* 3.1 Overall churn count and churn rate */
SELECT
    COUNT(*)                                            AS total_customers,
    SUM(Churn = 'Yes')                                  AS churned_customers,
    SUM(Churn = 'No')                                   AS retained_customers,
    ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2)     AS churn_rate_pct
FROM telco_clean;

/* ---------- 3.2 DEMOGRAPHICS ---------- */

-- Gender
SELECT Gender, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY Gender ORDER BY churn_rate_pct DESC;

-- Senior citizen
SELECT SeniorCitizen, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY SeniorCitizen ORDER BY churn_rate_pct DESC;

-- Partner
SELECT Partner, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY Partner ORDER BY churn_rate_pct DESC;

-- Dependents
SELECT Dependents, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY Dependents ORDER BY churn_rate_pct DESC;

/* ---------- 3.3 CUSTOMER ACCOUNT ---------- */

-- Tenure group (ordered Short > Intermediate > Long)
SELECT Tenure_Group, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY Tenure_Group
ORDER BY FIELD(Tenure_Group, 'Short', 'Intermediate', 'Long');

-- Contract
SELECT Contract, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY Contract ORDER BY churn_rate_pct DESC;

-- Paperless billing
SELECT PaperlessBilling, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY PaperlessBilling ORDER BY churn_rate_pct DESC;

-- Payment method
SELECT PaymentMethod, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY PaymentMethod ORDER BY churn_rate_pct DESC;

/* ---------- 3.4 SERVICES ---------- */

-- Phone service
SELECT PhoneService, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY PhoneService ORDER BY churn_rate_pct DESC;

-- Multiple lines
SELECT MultipleLines, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY MultipleLines ORDER BY churn_rate_pct DESC;

-- Internet service
SELECT InternetService, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY InternetService ORDER BY churn_rate_pct DESC;

-- Online security
SELECT OnlineSecurity, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY OnlineSecurity ORDER BY churn_rate_pct DESC;

-- Online backup
SELECT OnlineBackup, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY OnlineBackup ORDER BY churn_rate_pct DESC;

-- Device protection
SELECT DeviceProtection, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY DeviceProtection ORDER BY churn_rate_pct DESC;

-- Tech support
SELECT TechSupport, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY TechSupport ORDER BY churn_rate_pct DESC;

-- Streaming TV
SELECT StreamingTV, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY StreamingTV ORDER BY churn_rate_pct DESC;

-- Streaming movies
SELECT StreamingMovies, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean GROUP BY StreamingMovies ORDER BY churn_rate_pct DESC;

/* ---------- 3.5 CHARGES: churned vs retained ---------- */
SELECT Churn,
       COUNT(*)                        AS customers,
       ROUND(AVG(MonthlyCharges), 2)   AS avg_monthly_charges,
       ROUND(AVG(TotalCharges), 2)     AS avg_total_charges,
       ROUND(AVG(Tenure), 1)           AS avg_tenure_months
FROM telco_clean GROUP BY Churn;

/* ---------- 3.6 OPTIONAL: a combination worth highlighting ---------- */
-- Highest-risk segment: monthly contract + fibre optic + short tenure
SELECT COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM telco_clean
WHERE Contract = 'Monthly' AND InternetService = 'Fiber optic' AND Tenure_Group = 'Short';


/* =====================================================================
   4. EXPORT
   Easiest: run  SELECT * FROM telco_clean;  then in Workbench use the
   Result Grid "Export" button and save as CSV (includes the header row).
   Do the same for any analysis query you want as a pivot source.

   Command-line alternative (needs secure_file_priv folder - check with
   SHOW VARIABLES LIKE 'secure_file_priv';). Does NOT write a header row:   */
-- SELECT * FROM telco_clean
-- INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/telco_clean.csv'
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n';
