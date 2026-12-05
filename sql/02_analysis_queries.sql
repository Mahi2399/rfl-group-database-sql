-- RFL Management System: 10 business analysis queries
-- Run 01_schema_and_data.sql first.

USE RFL_Management_System;

-- Query 1: Payment Method Revenue Analysis
SELECT 
    PaymentMethod,
    COUNT(*) as TotalTransactions,
    SUM(TotalAmount) as TotalRevenue,
    AVG(TotalAmount) as AverageOrderValue,
    SUM(DiscountAmount) as TotalDiscounts,
    SUM(TotalAmount - DiscountAmount) as NetRevenue
FROM Sales
GROUP BY PaymentMethod
ORDER BY TotalRevenue DESC;

-- Query 2: Membership Level Sales Summary
SELECT 
    c.MembershipLevel,
    COUNT(DISTINCT c.CustomerID) as TotalCustomers,
    COUNT(s.SaleID) as TotalTransactions,
    SUM(s.TotalAmount) as TotalRevenue,
    AVG(s.TotalAmount) as AverageOrderValue
FROM Customers c
LEFT JOIN Sales s ON c.CustomerID = s.CustomerID
GROUP BY c.MembershipLevel
ORDER BY TotalRevenue DESC;

-- Query 3: Inventory Location Stock Summary
SELECT 
    i.Location,
    COUNT(*) as TotalProducts,
    SUM(i.QuantityInStock) as TotalStock,
    SUM(CASE WHEN i.QuantityInStock <= i.ReorderLevel THEN 1 ELSE 0 END) as ItemsNeedingReorder,
    AVG(i.QuantityInStock) as AverageStock
FROM Inventory i
GROUP BY i.Location
ORDER BY TotalStock DESC;

-- Query 4: Machinery Production Cost Analysis
SELECT 
    p.MachineryUsed,
    COUNT(*) as TotalBatches,
    SUM(p.QuantityProduced) as TotalProduction,
    AVG(p.ProductionCost) as AverageBatchCost,
    SUM(p.ProductionCost)/SUM(p.QuantityProduced) as CostPerUnit
FROM Production p
GROUP BY p.MachineryUsed
ORDER BY TotalProduction DESC;

-- Query 5: Quality Control Inspector Performance
SELECT 
    qc.Inspector_Name,
    COUNT(*) as TotalInspections,
    SUM(CASE WHEN qc.TestResults = 'Pass' THEN 1 ELSE 0 END) as PassedTests,
    SUM(CASE WHEN qc.TestResults = 'Fail' THEN 1 ELSE 0 END) as FailedTests,
    AVG(qc.DefectRate) as AverageDefectRate,
    COUNT(CASE WHEN qc.ReTestRequired = 1 THEN 1 END) as RetestsRequired
FROM Quality_Control qc
GROUP BY qc.Inspector_Name
ORDER BY TotalInspections DESC;

-- Query 6: City-Based Customer Revenue
SELECT 
    c.City,
    COUNT(*) as TotalCustomers,
    SUM(s.TotalAmount) as TotalRevenue,
    AVG(s.TotalAmount) as AverageOrderValue
FROM Customers c
LEFT JOIN Sales s ON c.CustomerID = s.CustomerID
GROUP BY c.City
HAVING COUNT(*) > 0
ORDER BY TotalRevenue DESC;

-- Query 7: Supplier Product Count
SELECT 
    s.CompanyName,
    s.Rating,
    s.PaymentTerms,
    COUNT(p.ProductID) as ProductsSupplied
FROM Suppliers s
LEFT JOIN Products p ON s.SupplierID = p.SupplierID
GROUP BY s.CompanyName, s.Rating, s.PaymentTerms
ORDER BY ProductsSupplied DESC;

-- Query 8: Marketing Channel Performance
SELECT 
    Channel,
    COUNT(*) as TotalCampaigns,
    AVG(Budget) as AverageBudget,
    AVG(ROI) as AverageROI,
    SUM(Budget) as TotalInvestment,
    SUM(Budget * (ROI/100)) as EstimatedReturn
FROM Marketing
GROUP BY Channel
ORDER BY AverageROI DESC;

-- Query 9: Delivery Status Revenue Summary
SELECT 
    DeliveryStatus,
    COUNT(*) as TotalOrders,
    SUM(TotalAmount) as TotalValue,
    AVG(TotalAmount) as AverageOrderValue
FROM Sales
GROUP BY DeliveryStatus
ORDER BY TotalOrders DESC;

-- Query 10: Employee Sales Performance
SELECT 
    e.EmployeeID,
    CONCAT(e.FirstName, ' ', e.LastName) as EmployeeName,
    COUNT(s.SaleID) as TotalSales,
    SUM(s.TotalAmount) as TotalRevenue,
    AVG(s.TotalAmount) as AverageOrderValue,
    SUM(s.DiscountAmount) as TotalDiscounts
FROM Employees e
LEFT JOIN Sales s ON e.EmployeeID = s.SalesPersonID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
HAVING COUNT(s.SaleID) > 0
ORDER BY TotalRevenue DESC;

