USE OrderManagementDB;
GO

-- Function to calculate order total
CREATE FUNCTION dbo.CalculateOrderTotal(@OrderId INT)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Total DECIMAL(18,2);
    
    SELECT @Total = SUM(TotalPrice)
    FROM OrderItems
    WHERE OrderId = @OrderId;
    
    RETURN ISNULL(@Total, 0);
END;
GO

-- Function to get customer order count
CREATE FUNCTION dbo.GetCustomerOrderCount(@CustomerId INT)
RETURNS INT
AS
BEGIN
    DECLARE @Count INT;
    
    SELECT @Count = COUNT(*)
    FROM Orders
    WHERE CustomerId = @CustomerId;
    
    RETURN ISNULL(@Count, 0);
END;
GO

-- Table-valued function to get top selling products
CREATE FUNCTION dbo.GetTopSellingProducts(@TopCount INT = 10)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (@TopCount)
        p.ProductId,
        p.Name,
        p.Price,
        SUM(oi.Quantity) as TotalSold,
        SUM(oi.TotalPrice) as TotalRevenue
    FROM Products p
    INNER JOIN OrderItems oi ON p.ProductId = oi.ProductId
    INNER JOIN Orders o ON oi.OrderId = o.OrderId
    WHERE o.Status != 5 -- Exclude cancelled orders
    GROUP BY p.ProductId, p.Name, p.Price
    ORDER BY SUM(oi.Quantity) DESC
);
GO

-- Function to check product availability
CREATE FUNCTION dbo.IsProductAvailable(@ProductId INT, @RequestedQuantity INT)
RETURNS BIT
AS
BEGIN
    DECLARE @Available BIT = 0;
    DECLARE @StockQuantity INT;
    
    SELECT @StockQuantity = StockQuantity
    FROM Products
    WHERE ProductId = @ProductId;
    
    IF @StockQuantity >= @RequestedQuantity
        SET @Available = 1;
    
    RETURN @Available;
END;
GO