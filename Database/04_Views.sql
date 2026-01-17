USE OrderManagementDB;
GO

-- View for order summary
CREATE VIEW dbo.OrderSummaryView
AS
SELECT 
    o.OrderId,
    o.OrderDate,
    c.FirstName + ' ' + c.LastName as CustomerName,
    c.Email as CustomerEmail,
    o.TotalAmount,
    CASE o.Status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Processing'
        WHEN 3 THEN 'Shipped'
        WHEN 4 THEN 'Delivered'
        WHEN 5 THEN 'Cancelled'
    END as StatusName,
    COUNT(oi.OrderItemId) as ItemCount
FROM Orders o
INNER JOIN Customers c ON o.CustomerId = c.CustomerId
LEFT JOIN OrderItems oi ON o.OrderId = oi.OrderId
GROUP BY o.OrderId, o.OrderDate, c.FirstName, c.LastName, c.Email, o.TotalAmount, o.Status;
GO

-- View for product inventory status
CREATE VIEW dbo.ProductInventoryView
AS
SELECT 
    p.ProductId,
    p.Name as ProductName,
    c.Name as CategoryName,
    p.Price,
    p.StockQuantity,
    CASE 
        WHEN p.StockQuantity = 0 THEN 'Out of Stock'
        WHEN p.StockQuantity <= 10 THEN 'Low Stock'
        ELSE 'In Stock'
    END as StockStatus,
    ISNULL(SUM(oi.Quantity), 0) as TotalSold
FROM Products p
INNER JOIN Categories c ON p.CategoryId = c.CategoryId
LEFT JOIN OrderItems oi ON p.ProductId = oi.ProductId
LEFT JOIN Orders o ON oi.OrderId = o.OrderId AND o.Status != 5
GROUP BY p.ProductId, p.Name, c.Name, p.Price, p.StockQuantity;
GO

-- View for customer analytics
CREATE VIEW dbo.CustomerAnalyticsView
AS
SELECT 
    c.CustomerId,
    c.FirstName + ' ' + c.LastName as CustomerName,
    c.Email,
    c.CreatedDate,
    COUNT(o.OrderId) as TotalOrders,
    ISNULL(SUM(o.TotalAmount), 0) as TotalSpent,
    ISNULL(AVG(o.TotalAmount), 0) as AverageOrderValue,
    MAX(o.OrderDate) as LastOrderDate
FROM Customers c
LEFT JOIN Orders o ON c.CustomerId = o.CustomerId AND o.Status != 5
GROUP BY c.CustomerId, c.FirstName, c.LastName, c.Email, c.CreatedDate;
GO