USE OrderManagementDB;
GO

-- Trigger to automatically calculate order item total price
CREATE TRIGGER dbo.TR_OrderItems_CalculateTotal
ON OrderItems
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    UPDATE oi
    SET TotalPrice = oi.Quantity * oi.UnitPrice
    FROM OrderItems oi
    INNER JOIN inserted i ON oi.OrderItemId = i.OrderItemId;
END;
GO

-- Trigger to update order total when order items change
CREATE TRIGGER dbo.TR_OrderItems_UpdateOrderTotal
ON OrderItems
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Update totals for affected orders
    WITH AffectedOrders AS (
        SELECT OrderId FROM inserted
        UNION
        SELECT OrderId FROM deleted
    )
    UPDATE o
    SET TotalAmount = ISNULL((
        SELECT SUM(TotalPrice)
        FROM OrderItems oi
        WHERE oi.OrderId = o.OrderId
    ), 0)
    FROM Orders o
    INNER JOIN AffectedOrders ao ON o.OrderId = ao.OrderId;
END;
GO

-- Trigger to log order status changes
CREATE TABLE OrderStatusLog (
    LogId INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    OldStatus INT,
    NewStatus INT NOT NULL,
    ChangedDate DATETIME2 DEFAULT GETUTCDATE(),
    FOREIGN KEY (OrderId) REFERENCES Orders(OrderId)
);
GO

CREATE TRIGGER dbo.TR_Orders_LogStatusChange
ON Orders
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO OrderStatusLog (OrderId, OldStatus, NewStatus)
    SELECT 
        i.OrderId,
        d.Status,
        i.Status
    FROM inserted i
    INNER JOIN deleted d ON i.OrderId = d.OrderId
    WHERE i.Status != d.Status;
END;
GO

-- Trigger to prevent negative stock
CREATE TRIGGER dbo.TR_Products_PreventNegativeStock
ON Products
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    IF EXISTS (SELECT 1 FROM inserted WHERE StockQuantity < 0)
    BEGIN
        RAISERROR('Stock quantity cannot be negative', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO