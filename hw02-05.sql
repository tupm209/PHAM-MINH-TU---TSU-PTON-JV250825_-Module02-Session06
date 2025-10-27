CREATE SCHEMA ss6_hw02;
USE ss6_hw02;

CREATE TABLE Customers(
	`customerId` INT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(50) NOT NULL
);

CREATE TABLE Orders(
	`orderId` INT PRIMARY KEY,
    `customerId` INT NOT NULL,
    `orderDate` DATE NOT NULL,
    FOREIGN KEY (customerId) REFERENCES Customers(customerId)
);

CREATE TABLE OrderDetails(
	`orderDetailId` INT PRIMARY KEY,
	`orderId` INT NOT NULL,
    `productId` INT NOT NULL,
    `quantity` INT NOT NULL,
    `price` FLOAT NOT NULL,
    FOREIGN KEY (orderId) REFERENCES Orders(orderId),
    FOREIGN KEY (productId) REFERENCES Products(productId)
);

CREATE TABLE Products(
	`productId` INT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `price` FLOAT NOT NULL,
    `categoryId` INT NOT NULL,
    FOREIGN KEY (categoryId) REFERENCES Categories(categoryId)
);

CREATE TABLE Categories(
	`categoryId` INT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL
);

INSERT INTO Customers VALUES (1, "Nguyen Van A", "nva@gmail.com");
INSERT INTO Customers VALUES (2, "Tran Van B", "tvb@gmail.com");

-- Bài 2-------------------------------------------------------------------------------------
-- Liệt kê những khách hàng đã có ít nhất một đơn hàng.
SELECT
	c.customerId,
    c.name,
    COUNT(orderId)
FROM Customers c
JOIN Orders o ON c.customerId = o.customerId
GROUP BY o.orderId
HAVING orderId > 0;

-- Tìm những khách hàng chưa từng đặt đơn hàng nào.
SELECT
	c.customerId,
	c.name
FROM Customers c
LEFT JOIN  Orders o ON c.customerId = o.customerId
WHERE o.orderId IS NULL;

-- Tính toán tổng doanh thu mà mỗi khách hàng đã mang lại.
SELECT
	c.customerId AS "Mã khách hàng",
    c.name AS "Tên khách hàng",
	o.orderId AS "Mã đơn hàng",
    SUM(price) AS "Tổng doanh thu"
FROM Customers c
LEFT JOIN Orders o ON c.customerId = o.customerId
LEFT JOIN OrderDetails od ON o.orderId = od.orderId
GROUP BY c.customerId, c.name, o.orderId
ORDER BY c.customerId ASC;

-- Xác định khách hàng đã mua sản phẩm có giá cao nhất.
SELECT
	c.customerId AS "Mã khách hàng",
    c.name AS "Tên khách hàng",
    p.name AS "Tên sản phẩm",
    p.price AS "Giá sản phẩm"
FROM Customers c
JOIN Orders o ON c.customerId = o.customerId
JOIN OrderDetails od ON o.orderId = od.orderId
JOIN Products p ON p.productId = od.productId
WHERE p.price = (
	SELECT MAX(price) FROM Products
);

-- Bài 3-------------------------------------------------------------------------------------
-- Tìm các sản phẩm có giá nằm trong một khoảng cụ thể.
SELECT
	productId,
    name,
    price
FROM Products
WHERE price BETWEEN 2000 and 10000;

-- Tìm các sản phẩm có tên chứa một chuỗi ký tự nhất định.
SELECT
	productId,
    name
FROM Products
WHERE name LIKE "May%";

-- Tính giá trung bình của sản phẩm cho mỗi danh mục.
SELECT
	ca.categoryId AS "Mã danh mục",
    ca.name AS "Tên danh mục",
    AVG(price) AS "Giá trung bình"
FROM Categories ca
JOIN Products p ON ca.categoryId = p.categoryId
GROUP BY ca.categoryId
ORDER BY ca.categoryId ASC;

-- Tìm những sản phẩm có giá cao hơn mức giá trung bình của toàn bộ sản phẩm.
SELECT
	productId AS "Mã sản phẩm",
    name AS "Tên sản phẩm",
    price AS "Giá sản phẩm"
FROM Products
WHERE price > (
	SELECT AVG(price) FROM Products
);

-- Tìm sản phẩm có giá thấp nhất cho từng danh mục.
SELECT
	ca.categoryId AS "Mã danh mục",
    ca.name AS "Tên danh mục",
    p.name AS "Tên sản phẩm",
    p.price AS "Giá sản phẩm"
FROM Categories ca
JOIN Products p ON ca.categoryId = p.categoryId
WHERE p.price = (
	SELECT MIN(p2.price) 
    FROM Products p2
    WHERE p2.categoryId = ca.categoryId
)
ORDER BY ca.categoryId ASC;

-- Bài 4-------------------------------------------------------------------------------------
-- Thêm một đơn hàng mới vào bảng orders và chi tiết của đơn hàng đó vào bảng order_details.
INSERT INTO Orders VALUES (5, 4, "2025-04-01");
INSERT INTO OrderDetails VALUES (7, 5, 4, 2, 10000);

-- Tính tổng doanh thu của toàn bộ cửa hàng.
SELECT 
	SUM(price) AS "Tổng doanh thu"
FROM OrderDetails;

-- Tính doanh thu trung bình của mỗi đơn hàng.
SELECT
	o.orderId AS "Mã đơn hàng",
    AVG(price) AS "Doanh thu trung bình"
FROM Orders o
JOIN OrderDetails od ON o.orderId = od.orderId
GROUP BY od.orderId;

-- Tìm và hiển thị thông tin của đơn hàng có doanh thu cao nhất.
SELECT
	o.orderId AS "Mã đơn hàng",
    o.customerId "Mã khách hàng",
    c.name "Tên khách hàng",
    t.total AS "Doanh thu"
FROM Orders o
JOIN (
	SELECT orderId, SUM(price) AS total
    FROM OrderDetails
    GROUP BY orderId
    ORDER BY total DESC
    LIMIT 1) AS t ON o.orderId = t.orderId
JOIN Customers c ON c.customerId = o.customerId;

-- Tìm và hiển thị danh sách 3 sản phẩm bán chạy nhất dựa trên tổng số lượng đã bán.
SELECT
	p.productId AS "Mã sản phẩm",
    p.name AS "Tên sản phẩm",
    SUM(quantity) AS "Số lượng đã bán"
FROM Products p
JOIN OrderDetails od ON p.productId = od.productId
GROUP BY od.productId
ORDER BY SUM(quantity) DESC LIMIT 3;

-- Bài 5-------------------------------------------------------------------------------------
-- Liệt kê sản phẩm cùng với tên danh mục tương ứng.
SELECT
	p.productId AS "Mã sản phẩm",
    p.name AS "Tên sản phẩm",
    ca.name AS "Tên danh mục"
FROM Products p
JOIN Categories ca ON ca.categoryId = p.categoryId
GROUP BY p.productId;

-- Đếm số đơn hàng của từng khách hàng.
SELECT
	c.customerId AS "Mã khách hàng",
    c.name AS "Tên khách hàng",
    COUNT(orderId) AS "Số đơn hàng"
FROM Customers c
LEFT JOIN Orders o ON c.customerId = o.customerId
GROUP BY c.customerId;

-- Xác định 5 khách hàng có tổng doanh thu chi tiêu cao nhất.
SELECT
	c.customerId AS "Mã khách hàng",
    c.name AS "Tên khách hàng",
    t.total AS "Tổng doanh thu"
FROM Customers c
JOIN orders o ON o.customerId = c.customerId
JOIN (
	SELECT	
		o.orderId,
        SUM(price) AS total
	FROM Orders o
    JOIN OrderDetails od ON od.orderId = o.orderId
    GROUP BY o.orderId
) AS t ON o.orderId = t.orderId
ORDER BY t.total DESC LIMIT 5;

-- Xác định được sản phẩm chưa từng bán.
SELECT
	p.productId AS "Mã sản phẩm",
    p.name AS "Tên sản phẩm"
FROM Products p
LEFT JOIN OrderDetails od ON od.productId = p.productId
WHERE od.productId IS NULL
GROUP BY p.productId, p.name;

-- Tìm được khách hàng liên quan đến danh mục lớn nhất (có nhiều sản phẩm nhất).
SELECT DISTINCT
	c.customerId AS "Mã khách hàng",
    c.name AS "Tên khách hàng"
FROM Customers c
JOIN Orders o ON o.customerId = c.customerId
JOIN OrderDetails od ON od.orderId = o.orderId
JOIN Products p ON p.productId = od.productId
WHERE p.categoryId = (
	SELECT
		categoryId
	FROM Products
	GROUP BY categoryId
	ORDER BY COUNT(categoryId) DESC LIMIT 1
);
