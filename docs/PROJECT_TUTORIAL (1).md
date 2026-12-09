# U.S. Accidents Project Tutorial

## 1\. Project Overview

This tutorial explains how to reproduce a big-data analysis of the U.S. Accidents (2016–2023) dataset using HDFS, Hive through Beeline, and Tableau.

The project analyzes:

* Accident totals by year
* Top 10 states by accident count
* Accident severity levels
* Top 10 weather conditions
* Accidents by hour of day
* Geographic and temporal accident patterns in Tableau

> Run only one Hive query at a time through Beeline. Wait for each query to finish before starting another query.

## 2\. Dataset

**Dataset:** U.S. Accidents (2016–2023)

**Source:** [Kaggle — U.S. Accidents](https://www.kaggle.com/datasets/sobhanmoosavi/us-accidents)

**Original file:**

```text
US\_Accidents\_March23.csv
```

Dataset characteristics:

* Approximately 2.9 GB
* 7,728,394 accident records
* 46 columns

The original dataset is not stored in this GitHub repository. Download it directly from Kaggle.

## 3\. Verify the Dataset

Open Git Bash and navigate to the folder containing the downloaded CSV:

```bash
cd /path/to/dataset/folder
```

Check the file size:

```bash
ls -lh US\_Accidents\_March23.csv
```

Check the total number of lines:

```bash
wc -l US\_Accidents\_March23.csv
```

The file should contain 7,728,395 lines: one header row and 7,728,394 data records.

## 4\. Create the Development Sample

The original dataset satisfies the project requirement of at least 2 GB. A 1% systematic sample was used for development because the shared class HDFS environment had limited available storage.

Create the sample while preserving the header:

```bash
awk 'NR==1 || NR%100==0' US\_Accidents\_March23.csv > US\_Accidents\_Sample\_1pct.csv
```

Verify the sample:

```bash
wc -l US\_Accidents\_Sample\_1pct.csv
```

Expected result:

```text
77284
```

This represents one header row and 77,283 accident records.

## 5\. Compress the Sample

Compress the sample while keeping the original CSV:

```bash
gzip -k US\_Accidents\_Sample\_1pct.csv
```

Verify the compressed file:

```bash
gzip -t US\_Accidents\_Sample\_1pct.csv.gz
```

List both versions:

```bash
ls -lh US\_Accidents\_Sample\_1pct.csv\*
```

## 6\. Transfer the Sample to the Hadoop Server

Replace `YOUR\_USERNAME` and `SERVER\_HOST` with the values supplied by the course administrator.

```bash
scp US\_Accidents\_Sample\_1pct.csv.gz YOUR\_USERNAME@SERVER\_HOST:\~
```

Connect to the server:

```bash
ssh YOUR\_USERNAME@SERVER\_HOST
```

Verify the transferred file:

```bash
ls -lh US\_Accidents\_Sample\_1pct.csv.gz
```

## 7\. Upload the Sample to HDFS

Create the HDFS project directory:

```bash
hdfs dfs -mkdir -p /user/YOUR\_USERNAME/project/us\_accidents/sample
```

Upload the compressed sample with a replication factor of one:

```bash
hdfs dfs -Ddfs.replication=1 -put -f US\_Accidents\_Sample\_1pct.csv.gz /user/YOUR\_USERNAME/project/us\_accidents/sample/
```

Verify the HDFS file:

```bash
hdfs dfs -ls -h /user/YOUR\_USERNAME/project/us\_accidents/sample/
```

After confirming the HDFS copy, the duplicate compressed file in the Linux home directory may be removed to conserve shared storage:

```bash
rm -- US\_Accidents\_Sample\_1pct.csv.gz
```

Do not remove the HDFS sample because the Hive external table depends on it.

## 8\. Open Beeline

Use Beeline instead of the older Hive command-line interface.

Open Beeline using the connection information supplied by the course administrator:

```bash
beeline -u 'jdbc:hive2://HIVE\_SERVER\_HOST:10000/default'
```

The exact server hostname and authentication requirements depend on the course environment.

## 9\. Create the Hive External Table

The complete table definition and analysis queries are located in:

```text
sql/US\_Accidents\_Hive\_Queries.sql
```

Before using the script:

1. Replace `YOUR\_USERNAME` with your class-server username.
2. Confirm that the sample exists in your HDFS directory.
3. Run each statement individually in Beeline.
4. Wait for the Beeline prompt to return before running the next statement.

The script creates:

```text
us\_accidents\_project.us\_accidents\_sample
```

The table uses `OpenCSVSerde` so quoted CSV values can be read correctly.

Verify the table:

```sql
USE us\_accidents\_project;

SHOW TABLES;

SELECT COUNT(\*) AS sample\_record\_count
FROM us\_accidents\_project.us\_accidents\_sample;
```

Expected sample record count:

```text
77283
```

## 10\. Run the Hive Analyses

Run the queries in `sql/US\_Accidents\_Hive\_Queries.sql` one at a time.

The analyses include:

1. Accidents by year
2. Top 10 states
3. Accidents by severity level
4. Top 10 weather conditions
5. Accidents by hour of day

Important findings from the development sample include:

* Accident records generally increased from 2016 through 2022.
* The 2023 count is lower because the dataset contains only part of 2023.
* California had the largest sampled accident count.
* Severity Level 2 was the most common category.
* Accidents occurred frequently during ordinary weather conditions.
* Morning and afternoon commuting periods had high accident activity.

## 11\. Create the Tableau Visualizations

### Connect the Sample

1. Open Tableau.
2. Select **Connect → Text File**.
3. Open `US\_Accidents\_Sample\_1pct.csv`.
4. Confirm that the first row is interpreted as field names.
5. Confirm that `Start Time` is a date-and-time field.
6. Change `Start Lat` and `Start Lng` to decimal numbers if necessary.

### Create the State-and-Year Tempo-Spatial Map

1. Open a new worksheet.
2. Drag `Start Lng` to Columns.
3. Drag `Start Lat` to Rows.
4. Drag `State` to Detail on the Marks card.
5. Use the record-count measure to size the marks.
6. Drag `Start Time` to Pages.
7. Change the date level to Year.
8. Add `State` to Label if state labels are required.
9. Title the worksheet **U.S. Accidents by State and Year**.

### Create the Yearly Trend Chart

1. Open a new worksheet.
2. Drag `Start Time` to Columns.
3. Change the date level to Year.
4. Drag the record-count measure to Rows.
5. Select a line chart.
6. Show mark labels.
7. Title the worksheet **U.S. Accidents by Year (2016–2023)**.

### Create the Severity Chart

1. Open a new worksheet.
2. Drag `Severity` to Columns.
3. Convert `Severity` to a discrete dimension if necessary.
4. Drag the record-count measure to Rows.
5. Select a bar chart.
6. Drag `Severity` to Color.
7. Show mark labels.
8. Title the worksheet **U.S. Accidents by Severity Level**.

### Build the Dashboard

1. Select **Dashboard → New Dashboard**.
2. Add the state-and-year map.
3. Add the yearly trend chart.
4. Add the severity chart.
5. Arrange the visualizations so all titles and labels remain readable.
6. Keep the year control available for the tempo-spatial map.
7. Save the workbook as a Tableau packaged workbook.

The exported dashboard image is located in:

```text
tableau/US\_Accidents\_Tableau\_Dashboard.png
```

## 12\. Project Architecture

The project uses the following workflow:

1. Kaggle dataset
2. Local verification and sampling
3. HDFS storage
4. Hive external table through Beeline
5. Hive analysis
6. Tableau visualizations and dashboard

The architecture and implementation diagrams are stored in the `diagrams` directory.

## 13\. Privacy and Data Policy

This public repository does not include:

* The original 2.9 GB dataset
* The development-sample CSV or GZIP file
* Passwords or authentication information
* Private server addresses
* Personal Windows file paths
* Account-specific screenshots

Download the source data directly from Kaggle and use the placeholders in this tutorial for your own environment.

