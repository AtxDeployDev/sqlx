# Order Management System

A .NET Core 8 Web API application with SQL Server database for order management.

## Project Structure

```
C:\sqlatx\
├── OrderManagement\          # .NET Core 8 Web API
│   ├── Controllers\          # API Controllers
│   ├── Models\              # Entity Models
│   ├── Services\            # Business Logic
│   ├── Data\                # Entity Framework Context
│   └── Program.cs           # Application Entry Point
└── Database\                # SQL Server Scripts
    ├── 01_CreateDatabase.sql    # Tables and Schema
    ├── 02_Functions.sql         # SQL Functions
    ├── 03_StoredProcedures.sql  # Stored Procedures
    ├── 04_Views.sql             # Database Views
    ├── 05_Triggers.sql          # Database Triggers
    ├── 06_SampleData.sql        # Test Data
    └── RunAll.sql               # Master Setup Script
```

## Database Components

### Tables
- **Customers**: Customer information
- **Categories**: Product categories
- **Products**: Product catalog with inventory
- **Orders**: Order headers
- **OrderItems**: Order line items
- **OrderStatusLog**: Audit trail for order status changes

### Functions
- `CalculateOrderTotal()`: Calculate order total amount
- `GetCustomerOrderCount()`: Get customer's order count
- `GetTopSellingProducts()`: Table-valued function for sales analytics
- `IsProductAvailable()`: Check product stock availability

### Stored Procedures
- `CreateOrder`: Create new order with JSON input
- `UpdateOrderStatus`: Update order status
- `GetCustomerOrderHistory`: Retrieve customer order history
- `UpdateProductStock`: Manage inventory levels

### Views
- `OrderSummaryView`: Order overview with customer details
- `ProductInventoryView`: Product stock status
- `CustomerAnalyticsView`: Customer purchase analytics

### Triggers
- Auto-calculate order item totals
- Update order totals when items change
- Log order status changes
- Prevent negative stock quantities

## Setup Instructions

### Database Setup
1. Open SQL Server Management Studio
2. Run `Database\RunAll.sql` to create the complete database
3. Or run scripts individually in order (01-06)

### Application Setup
1. Ensure .NET 8 SDK is installed
2. Update connection string in `appsettings.json` if needed
3. Run: `dotnet restore` (if dotnet CLI available)
4. Run: `dotnet run` (if dotnet CLI available)

## API Endpoints

- `GET /api/products` - List all products
- `GET /api/products/{id}` - Get product by ID
- `POST /api/products` - Create new product
- `POST /api/orders` - Create new order
- `GET /api/orders/customer/{customerId}` - Get customer orders

## Migration Preparation

This application is designed to test migration from SQL Server to PostgreSQL. Key components that will need attention during migration:

1. **Data Types**: DECIMAL, NVARCHAR, DATETIME2
2. **Identity Columns**: SQL Server IDENTITY vs PostgreSQL SERIAL
3. **JSON Functions**: OPENJSON vs PostgreSQL JSON functions
4. **Stored Procedures**: T-SQL syntax differences
5. **Triggers**: Syntax and behavior differences
6. **Functions**: Scalar and table-valued function syntax

## Testing the Application

Use the sample data provided or create new records through the API endpoints. The Swagger UI will be available at `/swagger` when running in development mode.