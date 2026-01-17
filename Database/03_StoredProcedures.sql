USE OrderManagementDB;
GO

-- Stored procedure to create a new order
CREATE PROCEDURE dbo.CreateOrder
    @CustomerId INT,
    @OrderItems NVARCHAR(MAX) -- JSON format: [{"ProductId":1,"Quantity":2}]
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        DECLARE @OrderId INT;
        DECLARE @TotalAmount DECIMAL(18,2) = 0;
        
        -- Create the order
        INSERT INTO Orders (CustomerId, OrderDate, TotalAmount, Status)
        VALUES (@CustomerId, GETUTCDATE(), 0, 1);
        
        SET @OrderId = SCOPE_IDENTITY();
        
        -- Parse JSON and insert order items
        INSERT INTO OrderItems (OrderId, ProductId, Quantity, UnitPrice, TotalPrice)
        SELECT 
            @OrderId,
            JSON_VALUE(value, '$.ProductId'),
            JSON_VALUE(value, '$.Quantity'),
            p.Price,
            p.Price * CAST(JSON_VALUE(value, '$.Quantity') AS INT)
        FROM OPENJSON(@OrderItems) 
        CROSS JOIN Products p
        WHERE p.ProductId = CAST(JSON_VALUE(value, '$.ProductId') AS INT)
        AND p.StockQuantity >= CAST(JSON_VALUE(value, '$.Quantity') AS INT);
        
        -- Update product stock
        UPDATE p
        SET StockQuantity = StockQuantity - CAST(JSON_VALUE(oi.value, '$.Quantity') AS INT)
        FROM Products p
        INNER JOIN OPENJSON(@OrderItems) oi ON p.ProductId = CAST(JSON_VALUE(oi.value, '$.ProductId') AS INT);
        
        -- Calculate and update total amount
        SELECT @TotalAmount = SUM(TotalPrice) FROM OrderItems WHERE OrderId = @OrderId;
        UPDATE Orders SET TotalAmount = @TotalAmount WHERE OrderId = @OrderId;
        
        COMMIT TRANSACTION;
        SELECT @OrderId as OrderId;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Stored procedure to update order status
CREATE PROCEDURE dbo.UpdateOrderStatus
    @OrderId INT,
    @NewStatus INT
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE Orders 
    SET Status = @NewStatus
    WHERE OrderId = @OrderId;
    
    SELECT @@ROWCOUNT as RowsAffected;
END;
GO

-- Stored procedure to get customer order history
CREATE PROCEDURE dbo.GetCustomerOrderHistory
    @CustomerId INT,
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        o.OrderId,
        o.OrderDate,
        o.TotalAmount,
        o.Status,
        oi.ProductId,
        p.Name as ProductName,
        oi.Quantity,
        oi.UnitPrice,
        oi.TotalPrice
    FROM Orders o
    INNER JOIN OrderItems oi ON o.OrderId = oi.OrderId
    INNER JOIN Products p ON oi.ProductId = p.ProductId
    WHERE o.CustomerId = @CustomerId
    AND (@StartDate IS NULL OR o.OrderDate >= @StartDate)
    AND (@EndDate IS NULL OR o.OrderDate <= @EndDate)
    ORDER BY o.OrderDate DESC;
END;
GO

-- Stored procedure for inventory management
CREATE PROCEDURE dbo.UpdateProductStock
    @ProductId INT,
    @QuantityChange INT -- Positive to add, negative to subtract
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        DECLARE @CurrentStock INT;
        
        SELECT @CurrentStock = StockQuantity 
        FROM Products 
        WHERE ProductId = @ProductId;
        
        IF @CurrentStock + @QuantityChange < 0
        BEGIN
            RAISERROR('Insufficient stock. Current stock: %d, Requested change: %d', 16, 1, @CurrentStock, @QuantityChange);
            RETURN;
        END
        
        UPDATE Products 
        SET StockQuantity = StockQuantity + @QuantityChange
        WHERE ProductId = @ProductId;
        
        COMMIT TRANSACTION;
        
        SELECT StockQuantity as NewStockQuantity 
        FROM Products 
        WHERE ProductId = @ProductId;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO