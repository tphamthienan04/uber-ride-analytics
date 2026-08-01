# 🚗 Uber Ride Analytics: Reducing Customer Cancellations

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-blue?style=flat&logo=postgresql)
![Power BI](https://img.shields.io/badge/Power_BI-Dashboard-yellow?style=flat&logo=powerbi)
![Data Analysis](https://img.shields.io/badge/Data_Analysis-Business_Strategy-green)

## 📌 Executive Summary
This repository contains the technical implementation for the **Uber Ride Analytics** project. The project analyzes 150,000 ride bookings to diagnose the root causes of a high cancellation rate (25%) and proposes a data-driven product intervention (an "Edit Location" feature) validated by an A/B Testing framework.

👉 **[READ THE FULL BUSINESS REPORT ON NOTION](https://app.notion.com/p/Uber-Reducing-Customer-Ride-Cancellations-3add0e8d030280fb8a44cd1998353b38#3add0e8d03028024b90ffca04146b2e3)** 👈

---

## 📂 Repository Contents

*   **`master_query.sql`**: A consolidated SQL script containing the complete analytical workflow. It is heavily commented and structured into two phases: Defensive Data Profiling (handling 'null' strings, ID collisions) and Exploratory Data Analysis (EDA metrics aggregation).
*   **`PowerBI_Dashboard.pbix`**: The master Power BI file containing all interactive dashboard pages (Overview, Fleet Ecosystem, Temporal Trends, Driver Cancellation Deep-dive, and the proposed A/B Test Monitoring architecture).

---

## 🛠️ Tech Stack & Skills Highlighted
*   **Database Querying:** Advanced SQL (Defensive Casting, Window Functions, CTEs, Aggregations).
*   **Data Visualization:** Power BI (Data Storytelling, Conditional Formatting, DAX for Randomized Splits).
*   **Business Analytics:** A/B Testing Framework Design, Product Metrics tracking, Operational bottleneck identification.

---
**Author:** An Tran (Ashley)
