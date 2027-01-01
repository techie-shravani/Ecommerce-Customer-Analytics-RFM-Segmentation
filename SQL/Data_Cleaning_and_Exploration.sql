create database EcommerceCustomerAnalytics;

--row count

select count(*) as Row_year2009_2010 from dbo.[year 2009-2010];
select count(*) as Row_year2009_2010 from dbo.[year 2010-2011];

SELECT
    Invoice, StockCode, Description, Quantity,
    COALESCE(
        TRY_CONVERT(datetime2, InvoiceDate, 120),
        TRY_CONVERT(datetime2, InvoiceDate, 105)
    ) AS InvoiceDate,
    TRY_CONVERT(decimal(10,2), Price) AS Price,
    Customer_ID, Country, '2009-2010' AS SourceSheet
INTO dbo.RetailCombined
FROM dbo.[Year 2009-2010]

UNION ALL

SELECT
    Invoice, StockCode, Description, Quantity,
    COALESCE(
        TRY_CONVERT(datetime2, InvoiceDate, 120),
        TRY_CONVERT(datetime2, InvoiceDate, 105)
    ) AS InvoiceDate,
    TRY_CONVERT(decimal(10,2), Price) AS Price,
    Customer_ID, Country, '2010-2011' AS SourceSheet
FROM dbo.[Year 2010-2011];

--confirm the conversions works cleanly

select count(*) as Total_Rows from dbo.RetailCombined;
select count(*) as Total_Rows from dbo.RetailCombined where InvoiceDate is NULL;
select count(*) as Total_Rows from dbo.RetailCombined where Price is NULL;

--CHECK 1 missing customer IDS
select count(*) as Missing_CustomerID from dbo.RetailCombined where Customer_ID IS NULL

--CHECK 2 - negative or zero quantity
select count(*) as Negative_Qty from dbo.RetailCombined where Quantity <=0;

--CHECK 3 - Missing Description
select count(*) as Missing_Description from dbo.RetailCombined where Description IS NULL;

--CHECK 4 - Exact Duplicate Rows
-- Since no primary key or unique constraint is defined, duplicate records can exist in the table.

select Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country,count(*) as ExactDupeCount 
from dbo.RetailCombined 
group by Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country
having count(*)>1;

--CHECK5 - DEDUPLICATE AND PRODUCE THE FINAL CLEAN TABLE (RetailCleaned)

WITH Deduped as (
select *, ROW_NUMBER() OVER(
    PARTITION BY Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country
    ORDER BY (select NULL)
) AS RowNum
From dbo.RetailCombined
)

select Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country , SourceSheet
INTO dbo.RetailCleaned
FROM Deduped
WHERE RowNum = 1;


select * from dbo.RetailCleaned

