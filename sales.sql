create database sales
use sales;

-- create table 
create table dbo.OnlineRetail (
    [index]       nvarchar(50),
    InvoiceNo     nvarchar(50),
    StockCode     nvarchar(50),
    [Description] nvarchar(255),
    Quantity      nvarchar(50),
    InvoiceDate   nvarchar(50),
    UnitPrice     nvarchar(50),
    CustomerID    nvarchar(50),
    Country       nvarchar(50)
);


-- import data from csv file
bulk insert dbo.OnlineRetail
from N'online_retail.csv'
with (
    firstrow       = 2,
    fieldterminator = ',',
    rowterminator   = '\n',
    tablock,
    maxerrors      = 0
);


select top 50 * from dbo.OnlineRetail;



-- create final table
drop table if exists dbo.onlineretail_clean;

create table dbo.onlineretail_clean (
    [index]       int,
    invoiceno     nvarchar(20),
    stockcode     nvarchar(20),
    [description] nvarchar(255),
    quantity      int,
    invoicedate   datetime,
    unitprice     decimal(10,2),
    customerid    int null,
    country       nvarchar(100)
);


-- inser data into final table and fix the columns type
insert into dbo.onlineretail_clean
select
    try_cast([index] as int),

    invoiceno,
    stockcode,
    [description],

    try_cast(quantity as int),

    try_cast(invoicedate as datetime),

    try_cast(unitprice as decimal(10,2)),

    try_cast(replace(customerid, '.0', '') as int),

    country
from dbo.onlineretail
where
    try_cast(quantity as int) is not null
    and try_cast(unitprice as decimal(10,2)) is not null;
go


select top 50 *
from dbo.onlineretail_clean;