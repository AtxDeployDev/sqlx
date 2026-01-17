USE OrderManagementDB;
GO

-- Insert sample categories
INSERT INTO Categories (Name, Description) VALUES
('Electronics', 'Electronic devices and accessories'),
('Clothing', 'Apparel and fashion items'),
('Books', 'Books and educational materials'),
('Home & Garden', 'Home improvement and gardening supplies');

-- Insert sample customers
INSERT INTO Customers (FirstName, LastName, Email, Phone) VALUES
('John', 'Doe', 'john.doe@email.com', '555-0101'),
('Jane', 'Smith', 'jane.smith@email.com', '555-0102'),
('Bob', 'Johnson', 'bob.johnson@email.com', '555-0103'),
('Alice', 'Williams', 'alice.williams@email.com', '555-0104');

-- Insert sample products
INSERT INTO Products (Name, Description, Price, StockQuantity, CategoryId) VALUES
('Laptop Computer', 'High-performance laptop for work and gaming', 999.99, 50, 1),
('Wireless Mouse', 'Ergonomic wireless mouse with long battery life', 29.99, 100, 1),
('T-Shirt', 'Comfortable cotton t-shirt in various colors', 19.99, 200, 2),
('Jeans', 'Classic denim jeans with modern fit', 59.99, 75, 2),
('Programming Book', 'Learn advanced programming concepts', 49.99, 30, 3),
('Garden Hose', '50ft expandable garden hose', 39.99, 25, 4);

-- Insert sample orders using the stored procedure
EXEC dbo.CreateOrder 
    @CustomerId = 1, 
    @OrderItems = '[{"ProductId":1,"Quantity":1},{"ProductId":2,"Quantity":2}]';

EXEC dbo.CreateOrder 
    @CustomerId = 2, 
    @OrderItems = '[{"ProductId":3,"Quantity":3},{"ProductId":4,"Quantity":1}]';

EXEC dbo.CreateOrder 
    @CustomerId = 3, 
    @OrderItems = '[{"ProductId":5,"Quantity":2}]';

-- Update some order statuses
EXEC dbo.UpdateOrderStatus @OrderId = 1, @NewStatus = 2; -- Processing
EXEC dbo.UpdateOrderStatus @OrderId = 2, @NewStatus = 3; -- Shipped