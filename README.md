# Telco Customer Churn Analysis: MySQL + Excel

## Introduction
Customer churn (customers leaving the company) is costly for a telecom provider, because keeping an existing customer is cheaper than winning a new one. This project analyses the Telco Customer Churn dataset (7,043 customers, 21 columns) to find out **which customers leave (Churn = Yes) and which stay**, and recommends how the company can retain them.

All data cleaning and analysis was done in **SQL (MySQL)**. **Excel** was used only for pivot tables, charts and the dashboard.

## Objectives
- Import the dataset into MySQL and clean it with SQL.
- Measure the overall churn count and churn rate.
- Compare churn across Demographics, Customer Account and Services.
- Compare average monthly charges for churned vs retained customers.
- Visualise the findings in an Excel dashboard and recommend retention actions.

## Dataset Source
Kaggle: [Telco Customer Churn](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) (IBM sample data, 7,043 rows, 21 columns).

## Tools
- **MySQL 8.0 / MySQL Workbench**: import, cleaning, analysis, export
- **Microsoft Excel**: pivot tables, pivot charts, dashboard
- **GitHub**: project hosting

## Repository Contents
| File | Description |
|---|---|
| `telco_churn.sql` | Commented SQL script (import, cleaning, analysis, export) |
| `telco_clean.csv` | Cleaned table exported from MySQL |
| `Telco_Churn_Analysis.xlsx` | Cleaned data, pivot tables, pivot charts and dashboard |
| `images/` | Screenshots used in this README |

---

## Data Cleaning (SQL)
The raw CSV was loaded into a table called `telco_raw`. All cleaning was done by building a new table, `telco_clean`, so the raw data stays untouched.

### 1. Import
I created a table with suitable data types (VARCHAR for text, INT for tenure, DECIMAL for MonthlyCharges, TINYINT for SeniorCitizen) and loaded the CSV with the MySQL Workbench Table Data Import Wizard. `TotalCharges` was loaded as text first because it contains blank values.

```sql
CREATE TABLE telco_raw (
    customerID VARCHAR(20), gender VARCHAR(10), SeniorCitizen TINYINT,
    Partner VARCHAR(5), Dependents VARCHAR(5), tenure INT,
    PhoneService VARCHAR(5), MultipleLines VARCHAR(30), InternetService VARCHAR(20),
    OnlineSecurity VARCHAR(30), OnlineBackup VARCHAR(30), DeviceProtection VARCHAR(30),
    TechSupport VARCHAR(30), StreamingTV VARCHAR(30), StreamingMovies VARCHAR(30),
    Contract VARCHAR(20), PaperlessBilling VARCHAR(5), PaymentMethod VARCHAR(40),
    MonthlyCharges DECIMAL(8,2), TotalCharges VARCHAR(20), Churn VARCHAR(5)
);
SELECT COUNT(*) FROM telco_raw;   -- 7043
```
Result: **7,043 rows** imported. ![TOTAL_ COUNT OF CHURN](Total_COUNT OF CHURN.png)

### 2. Check for NULL and blank values
Blank text is not NULL in MySQL, so I tested for both NULL and empty values in every column.
```sql
SELECT COUNT(*) AS totalcharges_missing
FROM telco_raw
WHERE TotalCharges IS NULL OR LENGTH(TRIM(TotalCharges)) = 0;
```
Result: **11 blank `TotalCharges` values**; no other column had missing values. ![Blank check](images/blank_totalcharges_count.png)

### 3. How the 11 blank TotalCharges were handled
```sql
SELECT customerID, tenure, MonthlyCharges, TotalCharges, Churn
FROM telco_raw WHERE tenure = 0;
```
All 11 customers have **tenure = 0** and **Churn = No**: they are brand-new customers who have not been billed yet. **Decision: set TotalCharges to 0 instead of deleting the rows.** A total of 0 is accurate for someone with no completed billing cycle, and deleting would remove 11 valid customers and slightly distort the churn rate. ![Tenure 0 rows](images/blank_totalcharges_rows.png)

### 4. Check for duplicate customerID values
```sql
SELECT customerID, COUNT(*) AS occurrences
FROM telco_raw GROUP BY customerID HAVING COUNT(*) > 1;
```
Result: **0 rows**, so every customerID is unique. ![Duplicates](images/ZERO DEUPLICATE_ROWS.png)

### 5. Build the clean table
In one `CREATE TABLE ... AS SELECT` statement I:
- trimmed extra spaces from all text columns (`TRIM`)
- converted `TotalCharges` to `DECIMAL(10,2)` (blanks became 0)
- converted `SeniorCitizen` from 0/1 to No/Yes
- created `Tenure_Group` with `CASE`: 0-12 months = Short, 13-24 = Intermediate, 25+ = Long
- renamed Contract values: Month-to-month = Monthly, One year = Annually, Two year = Biennially
- added a `Churn_Flag` column (1 = churned, 0 = retained) and set `CustomerID` as the primary key

```sql
CREATE TABLE telco_clean AS
SELECT
  TRIM(customerID) AS CustomerID,
  TRIM(gender) AS Gender,
  CASE WHEN SeniorCitizen = 1 THEN 'Yes' ELSE 'No' END AS SeniorCitizen,
  TRIM(Partner) AS Partner,
  TRIM(Dependents) AS Dependents,
  tenure AS Tenure,
  CASE WHEN tenure BETWEEN 0 AND 12 THEN 'Short'
       WHEN tenure BETWEEN 13 AND 24 THEN 'Intermediate'
       ELSE 'Long' END AS Tenure_Group,
  -- ... other TRIMmed columns (see telco_churn.sql) ...
  CASE TRIM(Contract)
       WHEN 'Month-to-month' THEN 'Monthly'
       WHEN 'One year' THEN 'Annually'
       WHEN 'Two year' THEN 'Biennially'
       ELSE TRIM(Contract) END AS Contract,
  MonthlyCharges,
  CAST(IF(LENGTH(TRIM(TotalCharges)) = 0, '0', TRIM(TotalCharges)) AS DECIMAL(10,2)) AS TotalCharges,
  TRIM(Churn) AS Churn,
  CASE WHEN TRIM(Churn) = 'Yes' THEN 1 ELSE 0 END AS Churn_Flag
FROM telco_raw;
ALTER TABLE telco_clean ADD PRIMARY KEY (CustomerID);
```
The full statement is in [`telco_churn.sql`](telco_churn.sql). ![Clean table created](images/telco_clean_created.png)

### 6. Verification
`telco_clean` has **7,043 rows**. Tenure groups: Short (0-12) = **2,186** customers, Intermediate (13-24) = **1,024**, Long (25-72) = **3,833**. ![Tenure groups](images/tenure_group_check.png)

### 7. Export
`telco_clean` was exported from MySQL Workbench (Table Data Export Wizard) to `telco_clean.csv`, then opened in Excel for visualisation.

---

## Exploratory / Descriptive Analysis (SQL)
Every query uses `SELECT`, `COUNT`, `SUM`, `ROUND`, aliases (`AS`), `GROUP BY` and `ORDER BY`. Churn rate = churned customers / total customers x 100.

**Overall churn**
```sql
SELECT COUNT(*) AS total_customers,
       SUM(Churn = 'Yes') AS churned_customers,
       SUM(Churn = 'No') AS retained_customers,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(SUM(Churn = 'No') * 100.0 / COUNT(*), 2) AS retention_rate_pct
FROM telco_clean;
```
**Result:** total customers = 7,043; churned = **1,869**; retained = **5,174**; churn rate = **26.54%**, retention rate = **73.46%**
**Insight:** About 1 in every 4 Customers left the Company, Which is a significant revenue risk. The Section below show which customer groups are driving this.

**Churn by group (pattern used for every variable)**
```sql
SELECT Contract, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       SUM(Churn = 'No') AS retained,
       ROUND(SUM(Churn = 'Yes') * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(SUM(Churn = 'No') * 100.0 / COUNT(*), 2) AS churn_rate_pct,
FROM telco_clean
GROUP BY Contract;
```
The same query was run for Gender, SeniorCitizen, Partner, Dependents, Tenure_Group, PaperlessBilling, PaymentMethod, PhoneService, MultipleLines, InternetService, OnlineSecurity, OnlineBackup, DeviceProtection, TechSupport, StreamingTV and StreamingMovies (see `telco_churn.sql`).

**Average charges: churned vs retained**
```sql
SELECT Churn, COUNT(*) AS customers,
       ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charges,
       ROUND(AVG(Tenure), 1) AS avg_tenure_months
FROM telco_clean GROUP BY Churn;
```
**Result:** retained customers pay **61.27** per month on average; churned customers pay **74.44**. Churned customers stay on average **18.0** months vs **37.6** for retained customers.
**Insight:** Churned customers pay about 13.17 (roughly 21%) more per month than retained customers, and they stay about half as long. Customers who leave tend to be newer and on higher monthly bills, so price may be a factor.

## Data Representation & Insights (Excel)

### Demographics
![Partner Churn](DEMOGRAPHICS_PARTNER.PNG)
![Gender Churn](DEMOGRAPHICS_Gender.PNG)
![Dependents Churn](DEMOGRAPHICS_DEPENDENTS.PNG)
![SeniorCitizen Churn](DEMOGRAPHICS_SENIORCITIZEN.PNG)
- **Gender:** churn is almost the same for males (26.16%) and females (26.92%), so gender is not a strong driver.
- **Senior citizens:** 41.68% of senior citizens churn vs 23.61% of non-seniors, almost double the rate.
- **Partner / Dependents:** customers without a partner churn at 32.96% vs 19.66% with one; customers without dependents churn at 31.28% vs 15.45% with them. Customers with a household tie are more likely to stay.

### Customer Account
![Tenure Group CHURN](DEMOGRAPHICS_TENURE_GROUP.png)
![Contract CHURN](CONTRACT_COUNT.PNG.jpg)
![Paperless Billing CHURN](DEMOGRAPHICS_PAPERLESS BILLING.png)
![Payment Method CHURN](DEMOGRAPHICS_paymentmethod.png)
- **Tenure:** Short-tenure (0-12 months) customers churn the most at 47.44%, compared with 28.71% for Intermediate and 14.04% for Long.Almost half of new customers leave in the first year.
- **Contract:** Monthly contracts churn at 42.71%, Annual at 11.27%, Biennial at 2.83%. Of the 1,869 churned customers, 1,655 were on monthly contracts.
- **Paperless billing:** 33.57% churn with paperless billing vs 16.33% without.
- **Payment method:** Electronic check has the highest churn (45.29%); credit card(automatic) has the lowest (15.24%).

### Services
![Internet Services Churn](Services_InternetServices.png)
![OnlineBackup Churn](Services_OnlineBackup.png)
![Device Protection Churn](Services_DeviceProtection.png)
![Streaming Movies Churn](Services_StreamingMovies.png)
![Online Security Churn](Services_onlinesecurity.png)
![TechSupport Churn](Services_TechSupport.png)
![StreamingTV Churn](Services_StreamingTV.PNG)
- **Internet service:** Fiber optic customers churn at 41.89%, DSL at 18.96%, and customers with no internet at 7.40%.
- **Online security and tech support:** customers **without** these services churn at 41.77%, and 41.64%, versus 14.61% and 15.17% for customers who have them.
- **Streaming and phone services and multiplelines:** Differences are small (about 25% to 34% churn in every group), so these are strong drivers of churn. 

---

## Recommendations
1. **Focus on new customers (first 12 months).** Offer onboarding calls, welcome discounts or loyalty rewards, because Short-tenure customers churn the most(47.44%, vs 14.04% for long-tenure customers).
2. **Move monthly customers onto annual or two-year contracts** with a discount or perk. Monthly contracts churn at 42.71% vs 11.27% (annual) and 2.83% (biennial), and 1655 of the 1,869 churned customers were on monthly contracts.
3. **Bundle online security and tech support** free for a trial period or at a discount. Customers without them churn at about 41.7%, vs about 14.6% to 15.2% for customers who have them.
4. **Review fiber optic service quality and pricing,** since fiber customers churn ar 41.89% vs 18.96% for DSL.
5. **Encourage automatic payment methods** (bank transfer / card) over the electronic check,which has the highest churn at 45.29% (the lowest is credit card at 15.24%).
6. **Target senior citizens and customers without partners or dependents** with simpler plans and dedicated support. Senior churn at 41.68% 23.61% for non-seniors.
7. **Review pricing for new customers.**Churned customers pay more per month on average (74.44 vs 61.27) and stay about half as long (18.0 vs 37.6 months).

## Dashboard
![Dashboard](images/dashboard.png)

The one-page dashboard in `Telco_Churn_Analysis.xlsx` covers Demographics, Customer Account and Services, with headline figures for total customers, churned customers, churn rate and average monthly charges.

## Conclusion
Out of 7,043 customers, 1,869 churned, an overall churn rate of 26.54%. Churn is driven mainly by **customer account factors** (short tenure, monthly contracts, electronic check payment, paperless billing) and by **missing support services** (no Online security or Tech Support), and it is highest for fiber optic customers and senior citizens. Churned customers also pay more per month (74.44 vs 61.27) and stay about half as long ( 18.0 vs 37.6 months). Gender and basic phone or streaming services matter little. Retentions efforts should focus on new and month-to-month customers, on building protective services, ans on encouraging automatic payments to reduce churn and protect revenue.
