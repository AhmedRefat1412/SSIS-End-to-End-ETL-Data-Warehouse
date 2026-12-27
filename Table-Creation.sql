CREATE DATABASE SalesDW;
GO
USE SalesDW;
GO
CREATE TABLE stg_Sales (
    order_id INT,
    order_date DATE,
    customer_id VARCHAR(10),
    customer_name NVARCHAR(50),
    city NVARCHAR(50),
    amount DECIMAL(10,2)
);
CREATE TABLE ErrorRows (
    raw_row NVARCHAR(500),
    load_date DATETIME DEFAULT GETDATE()
);

select * from ErrorRows
---------------------------------------------------------------------------------
-- crteate date warehouse 


USE SalesDW;
GO

CREATE TABLE DimCustomer (
    customer_key  INT IDENTITY(1,1) PRIMARY KEY,
    customer_id   VARCHAR(10) NOT NULL UNIQUE,
    customer_name NVARCHAR(50),
    city          NVARCHAR(50)
);

CREATE TABLE FactSales (
    order_id     INT PRIMARY KEY,
    order_date   DATE,
    customer_key INT NOT NULL REFERENCES DimCustomer(customer_key),
    amount       DECIMAL(10,2)
);

-------------------------------------------------------------------------
-- نراجع أنواع الأعمدة
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE,
       CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION, NUMERIC_SCALE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('stg_Sales', 'DimCustomer', 'FactSales')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

USE SalesDW;

UPDATE stg_Sales SET city = N'TestCity'
WHERE customer_id = (SELECT customer_id FROM DimCustomer
                    WHERE customer_key = 1)


SELECT * FROM DimCustomer
WHERE customer_key = 1;

SELECT COUNT(*) AS total FROM DimCustomer;