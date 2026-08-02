# Grocery Customer Analytics

A desktop application for analyzing grocery customer transaction data using **R** for data mining and visualization. The system provides an interactive interface where users can load a dataset, configure analysis parameters, and generate insights through visualizations, customer segmentation, and association rule mining.

## Features

* **Dataset Management**

  * Load a grocery dataset from a user-specified file path.
  * Perform data assessment and cleaning before analysis.

* **Interactive Data Visualization**

  * Compare **cash vs. credit** transaction totals.
  * Visualize the relationship between **customer age** and **total spending**.
  * Display **total spending by city**, sorted in descending order.
  * Show the **distribution of customer spending**.
  * Combine all visualizations into a single interactive dashboard.

* **Customer Segmentation**

  * Cluster customers based on:

    * Total spending
    * Customer age
  * Configurable number of clusters (2–4).
  * Display customer name, age, total spending, and assigned cluster.

* **Association Rule Mining**

  * Discover purchasing patterns using the **Apriori Algorithm**.
  * User-configurable minimum support and confidence values.
  * Generate association rules between purchased items.

## User Inputs

| Input              | Description                      | Validation                |
| ------------------ | -------------------------------- | ------------------------- |
| Dataset Path       | Full path to the grocery dataset | Required                  |
| Number of Clusters | Number of customer clusters      | Integer between 2 and 4   |
| Minimum Support    | Minimum support for Apriori      | Value between 0.001 and 1 |
| Minimum Confidence | Minimum confidence for Apriori   | Value between 0.001 and 1 |

## Technologies Used

* **R** for data cleaning, visualization, clustering, and association rule mining.
* Data visualization libraries (e.g., **ggplot2**).
* Clustering algorithms (such as **K-Means**).
* **Apriori Algorithm** for market basket analysis.
* Graphical User Interface (GUI) for user interaction.

## Learning Objectives

This project demonstrates fundamental data mining concepts, including:

* Data preprocessing and cleaning
* Exploratory Data Analysis (EDA)
* Data visualization
* Customer segmentation using clustering
* Market Basket Analysis with association rules
* Building an interactive analytics application
 
---

## 🖼️ Preview & Screenshots

Below are screenshots demonstrating the system in action:

| Screen 1 | Screen 2 |
|---|---|
| ![Menu Options 1](images/img1.png) | ![Menu Options 2](images/img2.png) |

| Screen 3 | Screen 4 |
|---|---|
| ![Execution Flow 1](images/img3.png) | ![Execution Flow 2](images/img4.png) |
| ![Execution Flow 1](images/img5.png) ||

---
