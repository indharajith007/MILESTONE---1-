#Create a Database
CREATE DATABASE salary;

USE salary;

#Create a Table 
CREATE TABLE salary_survey (
  Age_range VARCHAR(32),
  Industry VARCHAR(255),
  Job_title VARCHAR(500),
  Annual_salary varchar(200),              
  Additional_compensation VARCHAR(255), 
  Currency VARCHAR(64),
  Country VARCHAR(128),
  State VARCHAR(128),
  City VARCHAR(128),
  Experience_overall VARCHAR(64),       
  Experience_field VARCHAR(64),
  Highest_education VARCHAR(128),
  Gender VARCHAR(32)
  );
  
  #After Upload the Data
  SELECT * FROM salary_survey;
  
  #Querys
  #1. Average Salary by Industry and Gender
  SELECT 
    industry,
    gender,
    ROUND(AVG(annual_salary), 2) AS avg_salary,
    COUNT(*) AS employee_count
FROM salary_survey
WHERE annual_salary IS NOT NULL
GROUP BY industry, gender
ORDER BY industry, gender;

#2. Total Salary Compensation by Job Title
SELECT 
    job_title,
    ROUND(SUM(COALESCE(annual_salary, 0) + COALESCE(additional_compensation, 0)), 2) AS total_compensation,
    COUNT(*) AS employee_count
FROM salary_survey
GROUP BY job_title
ORDER BY total_compensation DESC;

#3. Salary Distribution by Education Level
SELECT 
    highest_education,
    ROUND(AVG(annual_salary), 2) AS avg_salary,
    ROUND(MIN(annual_salary), 2) AS min_salary,
    ROUND(MAX(annual_salary), 2) AS max_salary,
    COUNT(*) AS employee_count
FROM salary_survey
WHERE annual_salary IS NOT NULL
GROUP BY highest_education
ORDER BY avg_salary DESC;

#4. Number of Employees by Industry and Years of Experience
SELECT 
    industry,
    CASE
        WHEN experience_overall < 2 THEN 'less 2 years'
        WHEN experience_overall BETWEEN 2 AND 5 THEN '2-5 years'
        WHEN experience_overall BETWEEN 6 AND 10 THEN '6-10 years'
        WHEN experience_overall BETWEEN 11 AND 15 THEN '11-15 years'
        ELSE '15+ years'
    END AS experience_group,
    COUNT(*) AS employee_count
FROM salary_survey
GROUP BY industry, experience_group
ORDER BY industry, experience_group;

#5. Median Salary by Age Range and Gender
SELECT 
    age_range,
    gender,
    ROUND(AVG(annual_salary), 2) AS median_salary
FROM (
    SELECT 
        age_range,
        gender,
        annual_salary,
        ROW_NUMBER() OVER (PARTITION BY age_range, gender ORDER BY annual_salary) AS rn,
        COUNT(*) OVER (PARTITION BY age_range, gender) AS total_count
    FROM salary_survey
    WHERE annual_salary IS NOT NULL
) ranked
WHERE rn IN (FLOOR((total_count + 1)/2), CEIL((total_count + 1)/2))
GROUP BY age_range, gender
ORDER BY age_range, gender;

#6. Job Titles with the Highest Salary in Each Country
SELECT 
    s.country,
    s.job_title,
    s.annual_salary
FROM salary_survey s
INNER JOIN (
    SELECT 
        country,
        MAX(annual_salary) AS max_salary
    FROM salary_survey
    WHERE annual_salary IS NOT NULL
    GROUP BY country
) m ON s.country = m.country AND s.annual_salary = m.max_salary
ORDER BY s.country;

#7. Average Salary by City and Industry
SELECT 
    city,
    industry,
    ROUND(AVG(annual_salary), 2) AS avg_salary,
    COUNT(*) AS employee_count
FROM salary_survey
WHERE annual_salary IS NOT NULL
GROUP BY city, industry
ORDER BY city, avg_salary DESC;

#8. Percentage of Employees with Additional Monetary Compensation by Gender
SELECT 
    gender,
    ROUND(100 * SUM(CASE WHEN additional_compensation IS NOT NULL AND additional_compensation > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS percent_with_bonus,
    COUNT(*) AS total_employees
FROM salary_survey
GROUP BY gender;

#9. Total Compensation by Job Title and Years of Experience
SELECT 
    job_title,
    CASE
        WHEN experience_overall < 2 THEN 'less 2 years'
        WHEN experience_overall BETWEEN 2 AND 5 THEN '2-5 years'
        WHEN experience_overall BETWEEN 6 AND 10 THEN '6-10 years'
        WHEN experience_overall BETWEEN 11 AND 15 THEN '11-15 years'
        ELSE '15+ years'
    END AS experience_group,
    ROUND(SUM(COALESCE(annual_salary, 0) + COALESCE(additional_compensation, 0)), 2) AS total_compensation,
    COUNT(*) AS employee_count
FROM salary_survey
GROUP BY job_title, experience_group
ORDER BY total_compensation DESC;

#10. Average Salary by Industry, Gender, and Education Level
SELECT 
    industry,
    gender,
    highest_education,
    ROUND(AVG(annual_salary), 2) AS avg_salary,
    COUNT(*) AS employee_count
FROM salary_survey
WHERE annual_salary IS NOT NULL
GROUP BY industry, gender, highest_education
ORDER BY industry, gender, avg_salary DESC;

