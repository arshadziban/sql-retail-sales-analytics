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


select top 100 *
from dbo.onlineretail_clean;




------------------------------------ Analysis -----------------------------------



-----------------Revenue & Sales Performance

-- handle the negrtaive value of quantity
select count(*) as total_returns
from dbo.onlineretail_clean
where quantity < 0;


update dbo.onlineretail_clean
set quantity = abs(quantity)
where quantity < 0;



--total revenue
select 
    round(sum(quantity * unitprice), 2) as total_revenue
from dbo.onlineretail_clean;



-- monthly revenue trend
select
    year(invoicedate)  as year,
    month(invoicedate) as month,
    round(sum(quantity * unitprice), 2) as monthly_revenue
from dbo.onlineretail_clean
group by year(invoicedate), month(invoicedate)
order by year, month;



-- month-over-month revenue growth
with monthly_sales as (
    select
        format(invoicedate, 'yyyy-MM') as month,
        sum(quantity * unitprice) as revenue
    from dbo.onlineretail_clean
    group by format(invoicedate, 'yyyy-MM')
)
select
    month,
    revenue,
    revenue - lag(revenue) over (order by month) as mom_change,
    round(
        (revenue - lag(revenue) over (order by month)) * 100.0
        / lag(revenue) over (order by month), 2
    ) as mom_growth_pct
from monthly_sales;






--------------------------Product Analysis

--top 10 products by revenue

select top 10
    stockcode,
    [description],
    round(sum(quantity * unitprice), 2) as revenue
from dbo.onlineretail_clean
group by stockcode, [description]
order by revenue desc;


-- products with highest average unit price
select
    stockcode,
    [description],
    round(avg(unitprice), 2) as avg_price
from dbo.onlineretail_clean
group by stockcode, [description]
order by avg_price desc;


-- low-selling products (inventory risk)
select
    stockcode,
    [description],
    sum(quantity) as total_quantity
from dbo.onlineretail_clean
group by stockcode, [description]
having sum(quantity) < 50
order by total_quantity;



------------------------------ Customer Analytics

-- number of unique customers
select count(distinct customerid) as total_customers
from dbo.onlineretail_clean;

-- top 10 customers by lifetime value (LTV)
select top 10
    customerid,
    round(sum(quantity * unitprice), 2) as lifetime_value
from dbo.onlineretail_clean
group by customerid
order by lifetime_value desc;


-- Repeat vs one-time customers
with customer_orders as (
    select
        customerid,
        count(distinct invoiceno) as orders
    from dbo.onlineretail_clean
    group by customerid
)
select
    case 
        when orders = 1 then 'one-time'
        else 'repeat'
    end as customer_type,
    count(*) as customers
from customer_orders
group by
    case 
        when orders = 1 then 'one-time'
        else 'repeat'
    end;



--------------------------------Geographic Analysis

-- revenue by country
select
    country,
    round(sum(quantity * unitprice), 2) as revenue
from dbo.onlineretail_clean
group by country
order by revenue desc;


-- Top products per country
with country_product as (
    select
        country,
        stockcode,
        [description],
        sum(quantity * unitprice) as revenue,
        rank() over (
            partition by country
            order by sum(quantity * unitprice) desc
        ) as rnk
    from dbo.onlineretail_clean
    group by country, stockcode, [description]
)
select *
from country_product
where rnk = 1;



--------------------------- Time-Based Behavior

-- Best hour of day for sales
select
    datepart(hour, invoicedate) as hour_of_day,
    round(sum(quantity * unitprice), 2) as revenue
from dbo.onlineretail_clean
group by datepart(hour, invoicedate)
order by revenue desc;


-- best day of week
select
    datename(weekday, invoicedate) as weekday,
    round(sum(quantity * unitprice), 2) as revenue
from dbo.onlineretail_clean
group by datename(weekday, invoicedate)
order by revenue desc;



--------------------------------- Advanced KPIs

-- Average Order Value
select
    round(
        sum(quantity * unitprice) 
        / count(distinct invoiceno), 2
    ) as avg_order_value
from dbo.onlineretail_clean;


-- revenue contribution per customer
with customer_revenue as (
    select
        customerid,
        sum(quantity * unitprice) as revenue
    from dbo.onlineretail_clean
    group by customerid
),
ranked as (
    select
        customerid,
        revenue,
        sum(revenue) over () as total_revenue,
        sum(revenue) over (order by revenue desc) as running_revenue
    from customer_revenue
)
select
    customerid,
    revenue,
    round(running_revenue * 100.0 / total_revenue, 2) as revenue_pct
from ranked
where running_revenue <= total_revenue * 0.8;
