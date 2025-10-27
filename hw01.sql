CREATE SCHEMA ss6_hw01;
USE ss6_hw01;

CREATE TABLE Products (
	`productId` INT PRIMARY KEY,
    `productName` VARCHAR(100) NOT NULL,
    `price` FLOAT NOT NULL,
    `categoryId` INT,
    FOREIGN KEY (categoryId) REFERENCES Categories(categoryId)
);

CREATE TABLE Categories (
	`categoryId` INT PRIMARY KEY,
    `categoryName` VARCHAR(100)
);

-- thêm 3 sản phẩm vào products 
INSERT INTO Products VALUES (1, "giày sneaker", 2000, 1);
INSERT INTO Products VALUES (2, "máy laptop", 10000, 2);
INSERT INTO Products VALUES (3, "dao", 200, 3);

UPDATE Products SET price = 9500 WHERE productId = 2;

DELETE FROM Products WHERE productId = 3;

SELECT * 
FROM Products 
ORDER BY price DESC;

SELECT
	c.categoryName AS "Danh mục",
    COUNT(productId) AS "Số lượng sản phẩm"
FROM Categories c
LEFT JOIN Products p ON c.categoryId = p.categoryId
GROUP BY c.categoryId;
