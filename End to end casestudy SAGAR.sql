


create database [end-to-end caseStudy]

--===============================================Case Study===========================================================

--1. List all customers

select * from Customer

--2. List the first name, last name, and city of all customers

select Concat(firstname,' ', Lastname) as Fullname , city from Customer

-- 
--3. List the customers in Sweden. Remember it is "Sweden" and NOT "sweden" because filtering 
--value is case sensitive in Redshift

select id ,concat(firstname,' ' ,lastname) as fullname, country from Customer
where country = 'Sweden'

--4. Create a copy of Supplier table. Update the city to Sydney for supplier starting with letter P. 

select * into Supplier_copy from Supplier

select * from  Supplier_copy
update Supplier_copy set City = 'Sydney'
where CompanyName like  'P%'

--5. Create a copy of Products table and Delete all products with unit price higher than $50.

select * into product_copy from Product

select * from product_copy
delete from product_copy
where unitprice > 50

--6. List the number of customers in each country

select Country,Count(id) as Cust_no  from Customer
group by Country

-- 7. List the number of customers in each country sorted high to low 

select Country,Count(id) as Cust_no  from Customer
group by Country
order by Country desc

--8. List the total amount for items ordered by each customer 

Select CustomerId, Sum(TotalAmount) from [Orders]
group by CustomerId
order by CustomerId 

--9. List the number of customers in each country. Only include countries with more than 10 
--customers.

select Country,Count(id) as Cust_no  from Customer
group by Country
having Count(id) >10

-- 10. List the number of customers in each country, except the USA, sorted high to low. Only 
--include countries with 9 or more customers. 


select Country,Count(id) as Cust_no  from Customer
where Country<>'USA' 
group by Country
having count(id) >= 9
order by Country desc

--11. List all customers whose first name or last name contains "ill". 

select * FROM Customer
where Concat(Firstname,' ' ,lastname) like '%ill%'

--12. List all customers whose average of their total order amount is between $1000 and 
--$1200.Limit your output to 5 results. 

select C.Id, Concat(FirstName,' ',LastName) as fullname,avg(totalamount) as Avg_amount from customer as C
inner join Orders as O
on C.Id= O.CustomerId
group by C.Id, Concat(FirstName,' ',LastName)
having avg(totalamount) between  1000 and 1200

-- 13. List all suppliers in the 'USA', 'Japan', and 'Germany', ordered by country 
-- from A-Z, and then by company name in reverse order.

select Country, CompanyName from Supplier_copy
where Country in ('USA' , 'Japan' ,'Germany')
order by CompanyName desc


-- 14. Show all orders, sorted by total amount (the largest amount first), 
-- within each year.

Select  year(orderdate) as Years,Id , TotalAmount from Orders
order by totalamount desc , year(orderdate)

-- 15. Products with UnitPrice greater than 50 are not selling despite promotions. 
-- You are asked to discontinue products over $25. Write a query to relfelct this. 
-- Do this in the copy of the Product table. DO NOT perform the update operation in 
-- the Product table.

select * from product_copy
delete from product_copy
where unitprice > 25


-- 16. List top 10 most expensive products.

select top 10 * from product_copy
order by UnitPrice desc

-- 17. Get all, but the 10 most expensive products sorted by price.

select * from product_copy
order by UnitPrice desc
offset 10 rows 

-- 18. Get the 10th to 15th most expensive products sorted by price.

select * from product_copy
order by UnitPrice desc
offset 10 rows
fetch next 5 rows only

-- 19. Write a query to get the number of supplier countries. Do not count 
-- duplicate values.

select Count( distinct Country) as Count_Supplier from Supplier_copy

--20. Find the total sales cost in each month of the year 2013. 

select year(OrderDate) as Years,month(OrderDate)as Months, sum(totalamount) as tot_Sales from Orders
where year(OrderDate) = 2013
group by year(OrderDate) ,month(OrderDate)

--21. List all products with names that start with 'Ca'. 

select * from product
where ProductName like 'Ca%'

 
--22. List all products that start with 'Cha' or 'Chan' and have one more character.

select * from product
where ProductName like 'Cha_' or ProductName like 'Chan_'

 
/* 23. Your manager notices there are some suppliers without fax numbers. He seeks your help to 
get a list of suppliers with remark as "No fax number" for suppliers who do not have fax 
numbers (fax numbers might be null or blank).Also, Fax number should be displayed for 
customer with fax numbers. */

select * from Supplier_copy
UPDATE SUPPLIER_COPY SET Fax = 'NO FAX NUMBER'
WHERE Fax IS NULL

--24. List all orders, their orderDates with product names, quantities, and prices. 

select O.Id, ProductId,Quantity,UnitPrice from Orders as O 
inner join OrderItem as OI
on O.Id= OI.OrderId

--25. List all customers who have not placed any Orders. 

select * from Customer as C
left join Orders as O
on O.CustomerId=C.Id
where O.id is null

--26.List suppliers that have no customers in their country, and customers that have no suppliers 
--in their country, and customers and suppliers that are from the same country.   

select FirstName, LastName, C.Country as CustomerCountry, S.Country as SupplierCountry, CompanyName  from Supplier_copy as S
Right join Customer as C
on C.Country = S.Country
Where S.Country is null
union
select FirstName, LastName, C.Country as CustomerCountry, S.Country as SupplierCountry,CompanyName from Supplier_copy as S
LEft join Customer as C
on C.Country = S.Country
Where C.Country is null
union all
select FirstName, LastName, C.Country as CustomerCountry, S.Country as SupplierCountry , CompanyName from Supplier_copy as S
inner  join Customer as C
on C.Country = S.Country
Where S.Country = C.Country

 --27. Match customers that are from the same city and country. That is you are asked to give a list 
--of customers that are from same country and city.  Display firstname, lastname, city and 
--country of such customers.  

select C.FirstName as Firstname1, C.LastName as Lastname1, C1.FirstName as Firstname2,C1.lastname as lastname2,C.city,C.country from Customer as C
join Customer as C1
on C.Id <> C1.Id
order by Firstname1 desc, Lastname1 desc, Firstname2 desc, lastname2 desc

 --28. List all Suppliers and Customers. Give a Label in a separate column as 'Suppliers' if he is a 
--supplier and 'Customer' if he is a customer accordingly. Also, do not display firstname and 
--lastname as twoi fields; Display Full name of customer or supplier. 
select case 
when (Contactname in (select  Concat(Firstname,' ',lastname) from Customer))
then 'Customer'
else 'Supplier'
end  as [Type],* from (
select  Concat(Firstname,' ',lastname) as Contactname ,City,Country from Customer
union
select  CompanyName as Contactname,City,Country from Supplier_copy

) as X

 --29. Create a copy of orders table. In this copy table, now add a column city of type varchar (40). 
--Update this city column using the city info in customers table. 

select O. *,C.City into [order_copy] from Orders as O 
left join customer as C
on O.CustomerId=C.Id

select * from order_copy

--30. Suppose you would like to see the last OrderID and the OrderDate for this last order that 
--was shipped to 'Paris'. Along with that information, say you would also like to see the 
--OrderDate for the last order shipped regardless of the Shipping City. In addition to this, you 
--would also like to calculate the difference in days between these two OrderDates that you get. 
--Write a single query which performs this. 
select *, 
datediff (day,[Last Paris Order],[Last Order Date]) as [Difference Days] from (
select top 1 Id , orderdate as [Last Paris Order], 
(select top 1 orderdate  from Orders 
order by OrderDate desc )as [Last Order Date] from order_copy
where city = 'Paris'
order by id desc
) as X

--31. Find those customer countries who do not have suppliers. This might help you provide 
--better delivery time to customers by adding suppliers to these countires. Use SubQueries.

select  distinct C.Country as [Country noSupp.] 
from Supplier_copy as S
Right join Customer as C
on C.Country = S.Country
Where S.Country is null

--32. Suppose a company would like to do some targeted marketing where it would contact 
--customers in the country with the fewest number of orders. It is hoped that this targeted 
--marketing will increase the overall sales in the targeted country. You are asked to write a query 
--to get all details of such customers from top 5 countries with fewest numbers of orders. Use 
--Subqueries. 
select * from Customer 
where Country in (
                       select top 5 Country 
                       from Customer as C
                       inner join order_copy as O
                       on C.Id = O.CustomerId
                       group by Country
                       order by count(O.Id) asc
                       )

-- 33. Let's say you want report of all distinct "OrderIDs" where the customer did not purchase 
--more than 10% of the average quantity sold for a given product. This way you could review 
--these orders, and possibly contact the customers, to help determine if there was a reason for 
--the low quantity order. Write a query to report such orderIDs. 
select  distinct OrderId from Orderitem as T1
inner join (
              select OI.ProductId,P.productname, avg(OI.Quantity) as Avg_sold
              from OrderItem as OI
              inner join product_copy as P
              on P.Id=OI.ProductId
              group by productid,P.productname
              ) as T2
              on T1.productid = T2.ProductId
              where Quantity <0.1*Avg_sold

--34.  Find Customers whose total orderitem amount is greater than 7500$ for the year 2013. The 
--total order item amount for 1 order for a customer is calculated using the formula UnitPrice * 
--Quantity * (1 - Discount). DO NOT consider the total amount column from 'Order' table to 
--calculate the total orderItem for a customer. 

select C.Id , Concat(firstname, ' ' ,lastname )as Cust_name, Sum(UnitPrice* Quantity * (1-Discount)) as TOT_ORD_ITEM from Customer as C
inner join Orders as O
on O.customerid = C.Id
inner join OrderItem as OI
on OI.OrderId = O.Id
where year(OrderDate) = 2013
group by  C.Id , Concat(firstname, ' ' ,lastname )
having Sum(UnitPrice* Quantity * (1-Discount)) > 7500

--35. Display the top two customers, based on the total dollar amount associated with their 
--orders, per country.  The dollar amount is calculated as OI.unitprice * OI.Quantity * (1 - 
--OI.Discount).  You might want to perform a query like this so you can reward these customers, 
--since they buy the most per country. 
select * 
from (
                 select DENSE_RANK() over(partition by country order by TOT_DOLLAR_AMT desc) as RANKS ,* 
                 from(
                       select CustomerId,O.Id as OrderID,Concat(FirstName,' ',LastName)as Cust_name,
                       sum(OI.UnitPrice*OI.Quantity*OI.Quantity*(1-OI.Discount))as TOT_DOLLAR_AMT, Country 
                       from Customer as C
                       inner join order_copy as O 
                       on O.CustomerId = C.Id
                       inner join OrderItem as OI
                       on OI.OrderId = O.Id
                       group by CustomerId,O.Id ,
                       Concat(FirstName,' ',LastName),country
                     ) as X
                     ) as FINAL
              where RANKS <=2

-- 36. Create a View of Products whose unit price are above average Price.

create view product_Avg_price as 

                select ProductName,UnitPrice 
                from Product
                where UnitPrice > (select avg(UnitPrice) from Product)

select * from product_Avg_price












