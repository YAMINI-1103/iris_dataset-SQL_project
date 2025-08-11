-- Create database
CREATE DATABASE IF NOT EXISTS iris_db;
USE iris_db;
-- Create table
CREATE TABLE iris (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sepal_length FLOAT,
  sepal_width  FLOAT,
  petal_length FLOAT,
  petal_width  FLOAT,
  species VARCHAR(100)
);
-- Quick validation & cleaning
-- row count
SELECT COUNT(*) AS total_rows FROM iris; -- q1 
-- null counts
SELECT
  SUM(sepal_length IS NULL) AS sepal_len_null,
  SUM(sepal_width  IS NULL) AS sepal_wid_null,
  SUM(petal_length IS NULL) AS petal_len_null,
  SUM(petal_width  IS NULL) AS petal_wid_null
FROM iris; -- iris is csv_table name - q2
-- Remove exact duplicates 
CREATE TABLE iris_dedup AS
SELECT DISTINCT sepal_length, sepal_width, petal_length, petal_width, species
FROM iris;

DROP TABLE iris;
ALTER TABLE iris_dedup RENAME TO iris;
ALTER TABLE iris ADD COLUMN id INT AUTO_INCREMENT PRIMARY KEY FIRST;
-- basic queries
-- show first 10 rows
SELECT * FROM iris LIMIT 10; -- q3
-- species counts
SELECT species, COUNT(*) AS count
FROM iris
GROUP BY species
ORDER BY count DESC; -- q4
-- average sepal length per species
SELECT species,
       AVG(sepal_length) AS avg_sepal,
       MIN(sepal_length) AS min_sepal,
       MAX(sepal_length) AS max_sepal
FROM iris
GROUP BY species; -- q5
--  Filtering aggregated results (HAVING)
SELECT species, AVG(sepal_length) AS avg_sepal
FROM iris
GROUP BY species
HAVING AVG(sepal_length) > 5.0; -- q6
-- Person correlation (sepal_length vs petal_length) by species 
-- (using covariance / (std_x * std_y) formula)
SELECT
  species,
  (SUM(sepal_length * petal_length) - SUM(sepal_length)*SUM(petal_length)/COUNT(*))
  / SQRT(
      (SUM(sepal_length*sepal_length) - SUM(sepal_length)*SUM(sepal_length)/COUNT(*))
    * (SUM(petal_length*petal_length) - SUM(petal_length)*SUM(petal_length)/COUNT(*))
    ) AS pearson_corr
FROM iris
GROUP BY species; -- q7
-- Window functions (ranking — MySQL 8+)
SELECT id, species, petal_length,
       ROW_NUMBER() OVER (PARTITION BY species ORDER BY petal_length DESC) AS petal_rank
FROM iris; -- q8
-- Views — reusable reports
CREATE OR REPLACE VIEW v_species_summary AS
SELECT species,
       COUNT(*) AS total_samples,
       AVG(sepal_length) AS avg_sepal,
       AVG(petal_length) AS avg_petal
FROM iris
GROUP BY species;
--  create new table for species info 
CREATE TABLE species_info (
  species_id INT AUTO_INCREMENT PRIMARY KEY,
  species_name VARCHAR(100) UNIQUE,
  common_name VARCHAR(100),
  notes TEXT
);
INSERT INTO species_info (species_name, common_name, notes) VALUES
('Iris-setosa', 'Setosa', 'Short petals, distinct'),
('Iris-versicolor', 'Versicolor', 'Intermediate'),
('Iris-virginica', 'Virginica', 'Large petals');
-- joining new table to existing
SELECT i.id, i.species, s.common_name, i.sepal_length, i.petal_length
FROM iris AS i
JOIN species_info s ON i.species = s.species_name; -- q9
-- Procedure to return basic stats for a species
DELIMITER //
CREATE PROCEDURE species_stats(IN in_species VARCHAR(100))
BEGIN
  SELECT
    in_species AS species,
    COUNT(*) AS n,
    AVG(sepal_length) AS avg_sepal,
    AVG(petal_length) AS avg_petal
  FROM iris
  WHERE species = in_species;
END //
DELIMITER ;
-- for example
CALL species_stats('Iris-setosa');-- q10
-- Scalar function to classify sepal size
DELIMITER //
CREATE FUNCTION sepal_size(sl FLOAT) RETURNS VARCHAR(10)
DETERMINISTIC
RETURN
  CASE
    WHEN sl < 4.8 THEN 'small'
    WHEN sl < 5.8 THEN 'medium'
    ELSE 'large'
  END;
//
DELIMITER ;
-- use
SELECT id, sepal_length, sepal_size(sepal_length) AS size FROM iris LIMIT 10; -- q11
--  Trigger (data integrity)
DELIMITER //
CREATE TRIGGER trg_before_insert_iris
BEFORE INSERT ON iris
FOR EACH ROW
BEGIN
  IF NEW.sepal_length <= 0 OR NEW.petal_length <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lengths must be positive';
  END IF;
END;
//
DELIMITER ;
 -- Indexing & performance
 CREATE INDEX idx_species ON iris(species);











