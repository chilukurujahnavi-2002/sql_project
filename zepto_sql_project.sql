create table zepto(
sku_id SERIAL PRIMARY KEY,
category VARCHAR(120),
name VARCHAR(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
availableQuantity INTEGER,
discountedSellingPrice NUMERIC(8,2),
weightInGms INTEGER,
outOfStock BOOLEAN,
quantity INTEGER
);

--data exploration

--count of rows
SELECT COUNT(*) FROM zepto;

SELECT * FROM zepto
LIMIT 10;

SELECT *
FROM zepto
WHERE name IS NULL
OR
category IS NULL
OR
mrp IS NULL
OR
discountPercent IS NULL
OR
discountedSellingPrice IS NULL
OR
WeightInGms IS NULL
OR
availableQuantity IS NULL
OR
outOfStock IS NULL
OR
quantity IS NULL;

--different product categories
SELECT DISTINCT category
FROM zepto
ORDER BY category;

--products in stock vs out of stock
SELECT outOfStock, COUNT(sku_id)
FROM zepto
GROUP BY outOfStock;

--product names present multiple times 
SELECT name, COUNT(sku_id) AS "number of skus"
FROM zepto
GROUP BY name
HAVING COUNT(sku_id)>1
ORDER BY COUNT(sku_id) DESC;

--data cleaning

--products with price = 0
SELECT * 
FROM zepto
WHERE mrp = 0 OR discountedSellingPrice = 0;

DELETE FROM zepto
WHERE mrp = 0;

-- concerting paise to rupees
UPDATE zepto
SET mrp = mrp/100.0,
discountedSellingPrice = discountedSellingPrice/100.0;

SELECT mrp, discountedSellingPrice
FROM zepto;

--Q1.find the top 10 best-value products based on the discount percentage?
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;

--Q2.what are the products with high mrp but out of stock?
SELECT DISTINCT name, mrp
FROM zepto
WHERE outOfStock = TRUE and mrp>300
ORDER BY mrp DESC;

--Q3.calculate estimated revenue for each category?
SELECT category, SUM(discountedSellingPrice*availableQuantity) AS total_revenue
FROM zepto 
GROUP BY category
ORDER BY total_revenue;

--Q4.find all products where mrp is geater than rs.500 and discount is less than 10%?
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
WHERE mrp>500 AND discountPercent<10
ORDER BY mrp DESC, discountPercent DESC;

--Q5.identify the top 5 categories offering the highest average discount percentage?
SELECT category, ROUND(AVG(discountPercent),2) AS avg_discount
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC
LIMIT 5;

--Q6.find the price per gram for products above 100g and sort by best value?
SELECT DISTINCT name, weightInGms, discountedSellingPrice, ROUND(discountedSellingPrice/weightInGms,2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram;

--Q7.group the products into categories like low, medum, bulk?
SELECT DISTINCT name, weightInGms, 
CASE WHEN weightInGms < 1000 THEN 'Low'
	when weightInGms < 5000 THEN 'Medium'
	ELSE 'Bulk'
	END AS weight_category
FROM zepto;

--Q8.what is the total inventory weight per category?
SELECT category, SUM(weightInGms*availableQuantity) AS total_weight
FROM zepto
GROUP BY category
ORDER BY total_weight;

--Q9.which products are being sold at a loss(selling price>MRP after discount error)?
SELECT name, mrp, discountedSellingPrice
FROM zepto 
WHERE discountedSellingPrice > mrp;

--Q10.what is the average discount difference between in-stock and out-of-stock products?
SELECT outOfStock, ROUND(AVG(discountPercent),2) AS avg_discount
FROM zepto
GROUP BY outOfStock;

--Q11. Identify products where discount percentage is high but sales volume is low (possible demand issue)?
SELECT name, discountPercent, availableQuantity
FROM zepto
WHERE discountPercent > 30 AND availableQuantity < 10
ORDER BY discountPercent DESC;

--Q12. Which categories are at risk of stock-out (low total available quantity)?
SELECT category, SUM(availableQuantity) AS total_quantity
FROM zepto
GROUP BY category
HAVING SUM(availableQuantity) < 50
ORDER BY total_quantity;

--Q13. Which products are marked out of stock but still have available quantity?
SELECT name, availableQuantity, outOfStock
FROM zepto
WHERE outOfStock = TRUE AND availableQuantity > 0;

--Q14. What percentage contribution does each category make to total revenue?
SELECT category,
       ROUND(
         SUM(discountedSellingPrice * availableQuantity) * 100.0 /
         (SELECT SUM(discountedSellingPrice * availableQuantity) FROM zepto),
       2) AS revenue_percentage
FROM zepto
GROUP BY category
ORDER BY revenue_percentage DESC;

--Q15. Find the top 5 products generating the highest revenue?
SELECT name,
       SUM(discountedSellingPrice * availableQuantity) AS revenue
FROM zepto
GROUP BY name
ORDER BY revenue DESC
LIMIT 5;

