# Anime Ratings Database Project

## Introduction
The following project focuses on the design and implementation of a relational database for the analysis of an anime ratings dataset.  
Starting from raw CSV files, the project models the domain through a conceptual Entity-Relationship (ER) diagram and provides an interactive Python application that allows users to explore the dataset by executing predefined SQL queries.

The application enables users to dynamically provide input parameters and obtain meaningful insights about anime popularity, genres, user activity, rating distributions, controversial titles, and hidden gems.

---

## Project Structure
- `database_creation.sql` – Database schema definition and dataset loading  
- `queries.sql` – SQL queries executed by the application  
- `mysql_app.py` – Python application for interactive database querying  
- `anime.csv`, `rating.csv` – Original dataset files  
- `ER_diagram.pdf` – Conceptual Entity-Relationship diagram  

---

## How to use the application 
The project includes a Python-based command-line application connected to a MySQL database.  
For the best experience, we suggest running the application in a fullscreen terminal window to ensure proper visualization of tables and formatted output.

Before launching the application, the database must be created and populated using the provided SQL script. This script initializes the database schema, loads the dataset, and prepares all tables required by the application.

Once the database is ready, the Python application can be started. During execution, the user is prompted to insert the MySQL localhost password. After a successful connection, the application displays a menu with the available queries and guides the user through the required inputs.

---

## Available MySQL Queries

### Query 1 – Top anime by average user rating
The user selects a minimum number of votes.  
The query returns the anime with the highest average user rating, considering only those titles that meet the selected vote threshold.

### Query 2 – Best genres by average rating
The user selects a minimum number of votes per genre.  
The query computes the average rating for each genre and returns the highest-rated genres that satisfy the given condition.

### Query 3 – Ratings distribution
This query analyzes the overall distribution of rating values in the dataset, including missing ratings (`-1`), and reports both absolute counts and percentages.

### Query 4 – Most active users
The user selects a minimum number of total ratings per user.  
The query identifies the most active users and reports their total number of ratings, the number of real votes (1–10), and the average rating they provided.

### Query 5 – Most controversial anime
The user selects a minimum number of votes per anime.  
The query highlights anime titles with the highest rating variability, measured through standard deviation, thus identifying the most controversial entries in the dataset.

### Query 6 – Hidden gems
The user selects a minimum number of votes and a maximum popularity threshold.  
The query returns highly rated anime with relatively low popularity, identifying potential hidden gems within the dataset.


---

## Notes
The conceptual model reflects domain-level assumptions, such as each anime belonging to at least one genre.  
Any missing or incomplete information found in the dataset is treated as a data quality issue and is not considered a property of the domain itself.
