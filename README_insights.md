<!-- ============ PASTE EACH BLOCK UNDER ITS SECTION IN README.md ============ -->
<!-- Keep your own screenshot image lines. Only replace the placeholder text. -->

## OVERALL CHURN (put under Exploratory Analysis)

**Result:** Out of **7,043** customers, **1,869** churned and **5,174** were retained. The overall churn rate is **26.54%** and the retention rate is **73.46%**.

**Insight:** About 1 in every 4 customers left the company, which is a significant revenue risk. The sections below show which customer groups are driving this.

---

## Data Representation & Insights

### 1. Demographics

**Gender**
- Female churn rate: **26.92%**. Male churn rate: **26.16%**.
- **Insight:** Gender makes almost no difference to churn, so retention efforts do not need to be targeted by gender.

**Senior Citizen**
- Senior citizens: **41.68%** churn. Non-seniors: **23.61%** churn.
- **Insight:** Senior citizens are only 1,142 of the 7,043 customers, but they churn at almost twice the rate of other customers. This group may need simpler plans and easier customer support.

**Partner**
- Customers with a partner: **19.66%** churn. Customers without a partner: **32.96%** churn.
- **Insight:** Customers without a partner are about 1.7 times more likely to churn.

**Dependents**
- Customers with dependents: **15.45%** churn. Customers without dependents: **31.28%** churn.
- **Insight:** Customers without dependents are about twice as likely to leave. They make up 4,933 customers and 1,543 of the 1,869 churned customers (about 83%). Together with the Partner result, this suggests that customers with a household or family tie are more likely to stay.

### 2. Customer Account

**Tenure Group**
- Short (0-12 months): **47.44%** churn. Intermediate (13-24 months): **28.71%** churn. Long (25+ months): **14.04%** churn.
- **Insight:** Churn falls steadily as customers stay longer. Almost half of new customers leave within their first year, so the first 12 months are the most critical period.

**Contract Type**
- Monthly: **42.71%** churn. Annually: **11.27%** churn. Biennially: **2.83%** churn.
- **Insight:** This is one of the strongest patterns in the data. Of the 1,869 churned customers, 1,655 were on monthly contracts. Customers on longer contracts rarely leave.

**Paperless Billing**
- Paperless billing: **33.57%** churn. No paperless billing: **16.33%** churn.
- **Insight:** Customers on paperless billing churn at about twice the rate. This may reflect the type of customer who chooses it (for example, newer and more digital customers) and is worth investigating.

**Payment Method**
- Electronic check: **45.29%** churn. The other three methods: **15.24% to 19.11%** churn.
- **Insight:** Electronic check users churn at more than twice the rate of customers on automatic payment methods. Automatic payments are associated with much better retention.

**Average Monthly Charges and Tenure (Churned vs Retained)**

| Customer Status | Customers | Avg Monthly Charges | Avg Tenure (months) |
|---|---|---|---|
| Retained (No) | 5,174 | 61.27 | 37.6 |
| Churned (Yes) | 1,869 | 74.44 | 18.0 |

- **Insight:** Churned customers pay about **13.17 (roughly 21%) more per month** than retained customers, and their average tenure is about **half** (18.0 vs 37.6 months). Customers who leave tend to be newer and pay higher monthly bills, so price may be a factor.

### 3. Services

**Internet Service**
- Fiber optic: **41.89%** churn. DSL: **18.96%** churn. No internet: **7.40%** churn.
- **Insight:** Fiber optic customers churn more than twice as much as DSL customers. Since fiber is usually the more expensive service, price, reliability or service quality should be investigated.

**Online Security**
- Without Online Security: **41.77%** churn. With it: **14.61%** churn.

**Tech Support**
- Without Tech Support: **41.64%** churn. With it: **15.17%** churn.

**Online Backup**
- Without Online Backup: **39.93%** churn. With it: **21.53%** churn.

**Device Protection**
- Without Device Protection: **39.13%** churn. With it: **22.50%** churn.

- **Insight (for the four add-on services):** Customers without Online Security or Tech Support churn about three times as much as customers who have them. Customers without Online Backup or Device Protection also churn noticeably more. Support and protection add-ons are associated with stronger retention.

**Phone Service, Multiple Lines, Streaming TV and Streaming Movies**
- Phone Service: **26.71% vs 24.93%**. Multiple Lines: **28.61% vs 25.04%**. Streaming TV and Streaming Movies: **30.07% to 33.68%**.
- **Insight:** The differences are small, so these services are not strong drivers of churn.

> **Note:** These results show associations, not proof of cause. For example, a group having a higher churn rate does not by itself prove that the feature caused customers to leave.

---

## Recommendations

1. **Move monthly customers to longer contracts.** Offer discounts or perks for 1-year and 2-year plans, since monthly customers account for most churn (1,655 of 1,869).
2. **Focus on the first year.** Almost half (47.44%) of customers with 0-12 months tenure churn. Use onboarding calls, check-ins and early loyalty rewards.
3. **Bundle Online Security and Tech Support.** Offer them free or discounted for the first months, especially to fiber optic customers, because customers without them churn about three times as much.
4. **Review the fiber optic service.** Check pricing, speed and reliability, since fiber customers churn at 41.89% versus 18.96% for DSL.
5. **Encourage automatic payment.** Electronic check users churn at 45.29%. A small incentive for switching to automatic payment may help retention.
6. **Support senior citizens and customers without partners or dependents.** Offer simpler plans, easier help channels and tailored retention offers for these higher-churn groups.
7. **Review pricing for new customers.** Churned customers pay more per month (74.44 vs 61.27) and have a shorter tenure, so a loyalty discount for new customers may help.

---

## Conclusion

This analysis of 7,043 Telco customers found an overall churn rate of **26.54%**. Churn is concentrated among customers who are **new** (0-12 months), on **monthly contracts**, paying by **electronic check**, using **fiber optic** internet **without** Online Security or Tech Support, and **senior citizens** or customers **without partners or dependents**. Churned customers also pay **more per month** and stay about **half as long** as retained customers. Gender and basic phone or streaming services have little effect.

By encouraging longer contracts, improving the first-year experience, bundling support and security services, and promoting automatic payments, the company can reduce churn and protect its revenue.
