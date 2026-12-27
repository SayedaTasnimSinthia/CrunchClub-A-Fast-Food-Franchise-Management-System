-- Project: CrunchClub : Fast-Food Franchise Management System
-- Group: G09

DROP DATABASE IF EXISTS CrunchClubDB;
CREATE DATABASE CrunchClubDB;
USE CrunchClubDB;





-- CREATE TABLES

CREATE TABLE G09_Franchisee (
    FranchiseeID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    NIDNumber VARCHAR(20) NOT NULL UNIQUE,
    City VARCHAR(50) NOT NULL,
    JoinDate DATE NOT NULL
);



CREATE TABLE G09_Branch (
    BranchID INT AUTO_INCREMENT PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Address VARCHAR(150) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    OpeningDate DATE NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active' CHECK (Status IN ('Active', 'Inactive', 'Closed')),
    FranchiseeID INT NOT NULL,
    FOREIGN KEY (FranchiseeID) REFERENCES G09_Franchisee(FranchiseeID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Franchise_Agreement (
    AgreementID INT AUTO_INCREMENT PRIMARY KEY,
    BranchID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    InitialFee DECIMAL(12,2) NOT NULL CHECK (InitialFee > 0),
    RoyaltyRate DECIMAL(5,2) NOT NULL CHECK (RoyaltyRate > 0 AND RoyaltyRate <= 30),
    AgreementStatus VARCHAR(20) NOT NULL DEFAULT 'Active' 
    CHECK (AgreementStatus IN ('Active', 'Expired', 'Terminated')),
    CHECK (EndDate > StartDate),
    CHECK (DAY(StartDate) = 1),
    CHECK (EndDate = LAST_DAY(EndDate)),
    FOREIGN KEY (BranchID) REFERENCES G09_Branch(BranchID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Employee (
    EmpID INT AUTO_INCREMENT PRIMARY KEY,
    BranchID INT NOT NULL,
    EmpName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL CHECK (Role IN ('Branch Manager', 'Head Chef', 'Kitchen Staff', 'Cashier', 'Delivery Rider')),
    Salary DECIMAL(10,2) NOT NULL CHECK (Salary >= 12000),
    Bonus DECIMAL(10,2) CHECK (Bonus IS NULL OR Bonus >= 0),
    HireDate DATE NOT NULL,
    FOREIGN KEY (BranchID) REFERENCES G09_Branch(BranchID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Supplier (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    ContactPerson VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    City VARCHAR(50) NOT NULL,
    Category VARCHAR(50) NOT NULL
);



CREATE TABLE G09_Product (
    ProductID INT AUTO_INCREMENT PRIMARY KEY,
    SupplierID INT NOT NULL,
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(50) NOT NULL,
    Unit VARCHAR(30) NOT NULL,
    SupplyPrice DECIMAL(10,2) NOT NULL CHECK (SupplyPrice > 0),
    RetailPrice DECIMAL(10,2) NOT NULL CHECK (RetailPrice > 0),
    ReorderLevel INT NOT NULL DEFAULT 20 CHECK (ReorderLevel >= 0),
    FOREIGN KEY (SupplierID) REFERENCES G09_Supplier(SupplierID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Branch_Inventory (
    BranchID INT NOT NULL,
    ProductID INT NOT NULL,
    CurrentStock INT NOT NULL CHECK (CurrentStock >= 0),
    LastUpdated DATETIME NOT NULL,
    PRIMARY KEY (BranchID, ProductID),
    FOREIGN KEY (BranchID) REFERENCES G09_Branch(BranchID) ON DELETE RESTRICT ON UPDATE RESTRICT,
    FOREIGN KEY (ProductID) REFERENCES G09_Product(ProductID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Supply_Order (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    BranchID INT NOT NULL,
    OrderDate DATE NOT NULL,
    DeliveryDate DATE,
    OrderStatus VARCHAR(20) NOT NULL DEFAULT 'Pending'
    CHECK (OrderStatus IN ('Pending', 'Approved', 'Delivered', 'Cancelled')),
    CHECK (DeliveryDate IS NULL OR DeliveryDate >= OrderDate),
    UNIQUE (OrderID, BranchID),
    FOREIGN KEY (BranchID) REFERENCES G09_Branch(BranchID)
    ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Supply_Order_Item (
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice > 0),
    PRIMARY KEY (OrderID, ProductID),
    FOREIGN KEY (OrderID) REFERENCES G09_Supply_Order(OrderID) ON DELETE RESTRICT ON UPDATE RESTRICT,
    FOREIGN KEY (ProductID) REFERENCES G09_Product(ProductID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Inventory_Transaction (
    TransactionID INT AUTO_INCREMENT PRIMARY KEY,
    BranchID INT NOT NULL,
    ProductID INT NOT NULL,
    OrderID INT,
    TransactionType VARCHAR(20) NOT NULL
    CHECK (TransactionType IN ('Received', 'Used', 'Damaged', 'Adjusted')),
    Quantity INT NOT NULL CHECK (Quantity <> 0),
    TransactionDate DATETIME NOT NULL,
    Remarks VARCHAR(200),
    UNIQUE (OrderID, ProductID, TransactionType),
    CHECK ((TransactionType = 'Received' AND OrderID IS NOT NULL AND Quantity > 0)
        OR (TransactionType IN ('Used', 'Damaged') AND OrderID IS NULL AND Quantity < 0)
        OR (TransactionType = 'Adjusted' AND OrderID IS NULL)),
    FOREIGN KEY (BranchID, ProductID) REFERENCES G09_Branch_Inventory(BranchID, ProductID) ON DELETE RESTRICT ON UPDATE RESTRICT,
    FOREIGN KEY (OrderID, ProductID) REFERENCES G09_Supply_Order_Item(OrderID, ProductID) ON DELETE RESTRICT ON UPDATE RESTRICT,
    FOREIGN KEY (OrderID, BranchID) REFERENCES G09_Supply_Order(OrderID, BranchID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Monthly_Sales (
    SaleID INT AUTO_INCREMENT PRIMARY KEY,
    BranchID INT NOT NULL,
    SaleMonth INT NOT NULL CHECK (SaleMonth BETWEEN 1 AND 12),
    SaleYear INT NOT NULL CHECK (SaleYear >= 2020),
    TotalRevenue DECIMAL(12,2) NOT NULL CHECK (TotalRevenue >= 0),
    TotalOrders INT NOT NULL CHECK (TotalOrders >= 0),
    UNIQUE (BranchID, SaleMonth, SaleYear),
    FOREIGN KEY (BranchID) REFERENCES G09_Branch(BranchID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Royalty_Payment (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    AgreementID INT NOT NULL,
    BillingMonth INT NOT NULL CHECK (BillingMonth BETWEEN 1 AND 12),
    BillingYear INT NOT NULL CHECK (BillingYear >= 2020),
    DueDate DATE NOT NULL,
    AmountDue DECIMAL(12,2) NOT NULL CHECK (AmountDue > 0),
    AmountPaid DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (AmountPaid >= 0),
    PaymentDate DATE,
    PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'Unpaid'
    CHECK (PaymentStatus IN ('Unpaid', 'Partially Paid', 'Paid')),
    CHECK (AmountPaid <= AmountDue),
    CHECK ((PaymentStatus = 'Unpaid' AND AmountPaid = 0 AND PaymentDate IS NULL)
           OR (PaymentStatus = 'Partially Paid' AND AmountPaid > 0 AND AmountPaid < AmountDue AND PaymentDate IS NOT NULL)
           OR (PaymentStatus = 'Paid' AND AmountPaid = AmountDue AND PaymentDate IS NOT NULL)),
    UNIQUE (AgreementID, BillingMonth, BillingYear),
    FOREIGN KEY (AgreementID) REFERENCES G09_Franchise_Agreement(AgreementID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Quality_Audit (
    AuditID INT AUTO_INCREMENT PRIMARY KEY,
    BranchID INT NOT NULL,
    AuditDate DATE NOT NULL,
    InspectorName VARCHAR(100) NOT NULL,
    HygieneScore INT NOT NULL CHECK (HygieneScore BETWEEN 0 AND 100),
    AuditResult VARCHAR(20) NOT NULL CHECK (AuditResult IN ('Pass', 'Warning', 'Fail')),
    Remarks VARCHAR(200),
    FOREIGN KEY (BranchID) REFERENCES G09_Branch(BranchID) ON DELETE RESTRICT ON UPDATE RESTRICT
);



CREATE TABLE G09_Support_Ticket (
    TicketID INT AUTO_INCREMENT PRIMARY KEY,
    BranchID INT NOT NULL,
    IssueCategory VARCHAR(50) NOT NULL,
    Priority VARCHAR(20) NOT NULL DEFAULT 'Medium'
    CHECK (Priority IN ('Low', 'Medium', 'High', 'Critical')),
    CreatedDate DATETIME NOT NULL,
    ResolvedDate DATETIME,
    TicketStatus VARCHAR(20) NOT NULL DEFAULT 'Open'
    CHECK (TicketStatus IN ('Open', 'In Progress', 'Resolved', 'Closed')),
    CHECK (ResolvedDate IS NULL OR ResolvedDate >= CreatedDate),
    FOREIGN KEY (BranchID) REFERENCES G09_Branch(BranchID) ON DELETE RESTRICT ON UPDATE RESTRICT
);





-- SAMPLE DATA

INSERT INTO G09_Franchisee (FranchiseeID, FullName, Phone, Email, NIDNumber, City, JoinDate) VALUES
(1, 'Tariqul Islam', '01711-200101', 'tariq.islam@crunchclub.bd', '1985100001001', 'Dhaka', '2021-01-01'),
(2, 'Farhana Akter', '01711-200102', 'farhana.akter@crunchclub.bd', '1987100001002', 'Dhaka', '2021-06-15'),
(3, 'Mahmudul Hasan', '01711-200103', 'mahmud.hasan@crunchclub.bd', '1984100001003', 'Dhaka', '2022-03-10'),
(4, 'Nusrat Jahan', '01711-200104', 'nusrat.jahan@crunchclub.bd', '1990100001004', 'Dhaka', '2022-09-01'),
(5, 'Kamrul Ahsan', '01711-200105', 'kamrul.ahsan@crunchclub.bd', '1986100001005', 'Dhaka', '2023-01-12'),
(6, 'Shafiqur Rahman', '01819-300201', 'shafiq.rahman@crunchclub.bd', '1983100001006', 'Chattogram', '2022-05-20'),
(7, 'Tasnim Chowdhury', '01819-300202', 'tasnim.chy@crunchclub.bd', '1991100001007', 'Chattogram', '2023-04-05'),
(8, 'Rezaul Karim', '01819-300203', 'rezaul.karim@crunchclub.bd', '1988100001008', 'Chattogram', '2024-02-14'),
(9, 'Nabila Sultana', '01911-400301', 'nabila.sultana@crunchclub.bd', '1989100001009', 'Sylhet', '2023-07-01'),
(10, 'Imran Hossain', '01911-400302', 'imran.hossain@crunchclub.bd', '1992100001010', 'Sylhet', '2024-06-10'),
(11, 'Sajidul Haque', '01712-500401', 'sajid.haque@crunchclub.bd', '1985100001011', 'Rajshahi', '2023-11-01'),
(12, 'Mitu Khatun', '01712-500402', 'mitu.khatun@crunchclub.bd', '1993100001012', 'Khulna', '2024-08-15'),
(13, 'Ashraful Alam', '01715-600501', 'ashraf.alam@crunchclub.bd', '1982100001013', 'Barishal', '2024-11-20'),
(14, 'Rasheda Begum', '01715-600502', 'rasheda.begum@crunchclub.bd', '1980100001014', 'Cumilla', '2022-12-01'),
(15, 'Tanvir Ahmed', '01611-700601', 'tanvir.ahmed@crunchclub.bd', '1994100001015', 'Gazipur', '2026-01-15'),
(16, 'Sabrina Karim', '01713-800701', 'sabrina.karim@crunchclub.bd', '1991100001016', 'Dhaka', '2024-03-01'),
(17, 'Jahangir Alam', '01814-800702', 'jahangir.alam@crunchclub.bd', '1983100001017', 'Chattogram', '2024-05-12'),
(18, 'Farida Yasmin', '01915-800703', 'farida.yasmin@crunchclub.bd', '1988100001018', 'Sylhet', '2025-01-05'),
(19, 'Nazmul Huda', '01716-800704', 'nazmul.huda@crunchclub.bd', '1986100001019', 'Rangpur', '2025-03-10'),
(20, 'Rumana Akter', '01517-800705', 'rumana.akter@crunchclub.bd', '1995100001020', 'Mymensingh', '2025-06-01');



INSERT INTO G09_Branch (BranchID, BranchName, City, Address, Phone, OpeningDate, Status, FranchiseeID) VALUES
(1, 'Crunch Club Mirpur-10', 'Dhaka', 'Plot 14, Begum Rokeya Sarani, Mirpur-10', '02-58051001', '2021-01-01', 'Active', 1),
(2, 'Crunch Club Dhanmondi', 'Dhaka', 'House 45, Satmasjid Road, Dhanmondi', '02-58051002', '2021-01-01', 'Active', 1),
(3, 'Crunch Club Uttara Sec-7', 'Dhaka', 'Road 12, Sector 7, Uttara', '02-58051003', '2024-01-01', 'Active', 2),
(4, 'Crunch Club Gulshan-1', 'Dhaka', 'Plot 8, Gulshan Avenue, Gulshan-1', '02-58051004', '2024-01-01', 'Active', 2),
(5, 'Crunch Club Banani', 'Dhaka', 'Road 11, Block F, Banani', '02-58051005', '2024-07-01', 'Active', 3),
(6, 'Crunch Club Mohammadpur', 'Dhaka', 'Ring Road, Shyamoli Square', '02-58051006', '2024-01-01', 'Active', 4),
(7, 'Crunch Club Badda', 'Dhaka', 'Progoti Sarani, Middle Badda', '02-58051007', '2025-01-01', 'Active', 5),
(8, 'Crunch Club GEC Circle', 'Chattogram', 'CDA Avenue, GEC Circle', '031-2552001', '2024-01-01', 'Active', 6),
(9, 'Crunch Club Agrabad', 'Chattogram', 'Sheikh Mujib Road, Agrabad C/A', '031-2552002', '2024-01-01', 'Active', 7),
(10, 'Crunch Club Nasirabad', 'Chattogram', '2 No. Gate, Nasirabad', '031-2552003', '2025-01-01', 'Active', 8),
(11, 'Crunch Club Zindabazar', 'Sylhet', 'Blue Water Mall, Zindabazar', '0821-712001', '2024-01-01', 'Active', 9),
(12, 'Crunch Club Amberkhana', 'Sylhet', 'Airport Road, Amberkhana', '0821-712002', '2025-01-01', 'Active', 10),
(13, 'Crunch Club Shaheb Bazar', 'Rajshahi', 'Zero Point, Shaheb Bazar', '0721-772001', '2024-01-01', 'Active', 11),
(14, 'Crunch Club Shib Bari', 'Khulna', 'KDA Avenue, Shib Bari More', '041-722001', '2025-01-01', 'Active', 12),
(15, 'Crunch Club Sadar Road', 'Barishal', 'Bibir Pukur Par, Sadar Road', '0431-62001', '2025-01-01', 'Inactive', 13),
(16, 'Crunch Club Kandirpar', 'Cumilla', 'Pubali Chattar, Kandirpar', '081-65001', '2023-01-01', 'Closed', 14),
(17, 'Crunch Club Bailey Road', 'Dhaka', 'House 22, Bailey Road, Ramna', '02-58051008', '2024-04-01', 'Active', 16),
(18, 'Crunch Club Halishahar', 'Chattogram', 'Block B, Halishahar Housing', '031-2552004', '2024-06-01', 'Active', 17),
(19, 'Crunch Club Uposhohor', 'Sylhet', 'Main Road, Block D, Uposhohor', '0821-712003', '2025-02-01', 'Active', 18),
(20, 'Crunch Club Station Road', 'Rangpur', 'Jahaj Company More, Station Road', '0521-63001', '2025-04-01', 'Active', 19);



INSERT INTO G09_Franchise_Agreement (AgreementID, BranchID, StartDate, EndDate, InitialFee, RoyaltyRate, AgreementStatus) VALUES
(1, 1, '2021-01-01', '2023-12-31', 1200000.00, 5.00, 'Expired'),
(2, 1, '2024-01-01', '2028-12-31', 1500000.00, 6.00, 'Active'),
(3, 2, '2021-01-01', '2023-12-31', 1300000.00, 5.00, 'Expired'),
(4, 2, '2024-01-01', '2028-12-31', 1600000.00, 6.00, 'Active'),
(5, 3, '2024-01-01', '2028-12-31', 1400000.00, 5.00, 'Active'),
(6, 4, '2024-01-01', '2028-12-31', 2000000.00, 8.00, 'Active'),
(7, 5, '2024-07-01', '2029-06-30', 2000000.00, 8.00, 'Active'),
(8, 6, '2024-01-01', '2028-12-31', 1200000.00, 5.00, 'Active'),
(9, 7, '2025-01-01', '2029-12-31', 1100000.00, 5.00, 'Active'),
(10, 8, '2024-01-01', '2028-12-31', 1450000.00, 6.00, 'Active'),
(11, 9, '2024-01-01', '2028-12-31', 1400000.00, 6.00, 'Active'),
(12, 10, '2025-01-01', '2029-12-31', 1200000.00, 5.00, 'Active'),
(13, 11, '2024-01-01', '2028-12-31', 1350000.00, 6.00, 'Active'),
(14, 12, '2025-01-01', '2029-12-31', 1150000.00, 5.00, 'Active'),
(15, 13, '2024-01-01', '2028-12-31', 1100000.00, 5.00, 'Active'),
(16, 14, '2025-01-01', '2029-12-31', 1100000.00, 5.00, 'Active'),
(17, 15, '2025-01-01', '2027-12-31', 1000000.00, 5.00, 'Terminated'),
(18, 16, '2023-01-01', '2025-12-31', 1000000.00, 5.00, 'Terminated'),
(19, 17, '2024-04-01', '2029-03-31', 1500000.00, 6.00, 'Active'),
(20, 18, '2024-06-01', '2029-05-31', 1300000.00, 5.00, 'Active'),
(21, 19, '2025-02-01', '2030-01-31', 1200000.00, 5.00, 'Active'),
(22, 20, '2025-04-01', '2030-03-31', 1100000.00, 5.00, 'Active');



INSERT INTO G09_Employee (EmpID, BranchID, EmpName, Role, Salary, Bonus, HireDate) VALUES
(1, 1, 'Ariful Haque', 'Branch Manager', 45000.00, 5000.00, '2022-02-01'),
(2, 1, 'Suman Mia', 'Head Chef', 32000.00, 3000.00, '2022-03-15'),
(3, 1, 'Rina Akter', 'Cashier', 18000.00, NULL, '2024-05-01'),
(4, 2, 'Nila Chowdhury', 'Branch Manager', 48000.00, 6000.00, '2021-08-01'),
(5, 2, 'Jamil Uddin', 'Kitchen Staff', 16500.00, 1500.00, '2023-11-10'),
(6, 3, 'Shakib Al Hasan', 'Branch Manager', 42000.00, 4000.00, '2024-01-15'),
(7, 3, 'Rakibul Islam', 'Delivery Rider', 15000.00, NULL, '2024-06-01'),
(8, 4, 'Mehedi Hasan', 'Branch Manager', 55000.00, 8000.00, '2024-01-05'),
(9, 4, 'Sadia Afrin', 'Head Chef', 36000.00, 3500.00, '2024-02-01'),
(10, 5, 'Fahim Shahriar', 'Branch Manager', 52000.00, 7000.00, '2024-07-01'),
(11, 5, 'Laila Yasmin', 'Cashier', 20000.00, 2000.00, '2024-08-10'),
(12, 6, 'Karim Ullah', 'Head Chef', 29000.00, NULL, '2024-02-15'),
(13, 7, 'Tanjina Sultana', 'Cashier', 17500.00, 1000.00, '2025-01-10'),
(14, 8, 'Morshed Alam', 'Branch Manager', 44000.00, 4500.00, '2024-01-10'),
(15, 8, 'Bipul Barua', 'Kitchen Staff', 16000.00, NULL, '2024-04-20'),
(16, 9, 'Nasrin Jahan', 'Head Chef', 31000.00, 2500.00, '2024-03-01'),
(17, 10, 'Sajib Das', 'Delivery Rider', 14500.00, NULL, '2025-02-01'),
(18, 11, 'Rifat Ahmed', 'Branch Manager', 40000.00, 3500.00, '2024-01-20'),
(19, 12, 'Mitu Begum', 'Kitchen Staff', 15500.00, 1000.00, '2025-01-15'),
(20, 13, 'Hasibul Islam', 'Branch Manager', 38000.00, 3000.00, '2024-02-01');



INSERT INTO G09_Supplier (SupplierID, SupplierName, ContactPerson, Phone, City, Category) VALUES
(1, 'Bengal Meats Agro', 'Anwar Hossain', '01710-111001', 'Dhaka', 'Frozen Meat'),
(2, 'Kazi Farms Kitchen', 'Salma Begum', '01710-111002', 'Gazipur', 'Frozen Meat'),
(3, 'Golden Oven Bakery', 'Rafiqul Islam', '01710-111003', 'Dhaka', 'Bakery'),
(4, 'Banoful Bread Co.', 'Nasir Uddin', '01810-111004', 'Chattogram', 'Bakery'),
(5, 'SpiceCraft BD', 'Mizanur Rahman', '01710-111005', 'Dhaka', 'Sauces & Spices'),
(6, 'PRAN Foods Wholesale', 'Faruk Ahmed', '01710-111006', 'Narsingdi', 'Sauces & Spices'),
(7, 'Aarong Dairy Supply', 'Shirin Akter', '01710-111007', 'Dhaka', 'Dairy'),
(8, 'Fresh Agro Potatoes', 'Habibur Rahman', '01710-111008', 'Munshiganj', 'Frozen Produce'),
(9, 'Teer Edible Oils', 'Sohel Rana', '01710-111009', 'Narayanganj', 'Cooking Oil'),
(10, 'Transcom Beverages', 'Nayeem Islam', '01710-111010', 'Dhaka', 'Beverages'),
(11, 'EcoPack Containers', 'Lubna Yasmin', '01710-111011', 'Dhaka', 'Packaging'),
(12, 'Padma Paper & Cups', 'Jasim Uddin', '01810-111012', 'Chattogram', 'Packaging'),
(13, 'Bashundhara Tissue Dist.', 'Zahid Hasan', '01710-111013', 'Dhaka', 'Hygiene Supplies'),
(14, 'Sylhet Spice Mills', 'Tarek Aziz', '01910-111014', 'Sylhet', 'Sauces & Spices'),
(15, 'Rajshahi Cold Storage', 'Babul Mia', '01710-111015', 'Rajshahi', 'Frozen Produce'),
(16, 'Akij Food Supply', 'Kamal Pasha', '01710-111016', 'Dhaka', 'Beverages'),
(17, 'Rupchanda Oil Mills', 'Monirul Islam', '01710-111017', 'Narayanganj', 'Cooking Oil'),
(18, 'Khulna Agro Dairy', 'Delwar Hossain', '01710-111018', 'Khulna', 'Dairy'),
(19, 'Barishal Pack BD', 'Rokonuzzaman', '01710-111019', 'Barishal', 'Packaging'),
(20, 'Rangpur Spice Hub', 'Shahin Alam', '01710-111020', 'Rangpur', 'Sauces & Spices');



INSERT INTO G09_Product (ProductID, SupplierID, ProductName, Category, Unit, SupplyPrice, RetailPrice, ReorderLevel) VALUES
(1, 1, 'Crispy Chicken Patty', 'Frozen Meat', 'Pack (20 pcs)', 1200.00, 2200.00, 30),
(2, 1, 'Smoky Beef Patty', 'Frozen Meat', 'Pack (20 pcs)', 1650.00, 3000.00, 25),
(3, 2, 'Spicy Chicken Wings', 'Frozen Meat', 'Pack (2 kg)', 950.00, 1800.00, 25),
(4, 3, 'Sesame Burger Buns', 'Bakery', 'Pack (24 pcs)', 450.00, 900.00, 40),
(5, 4, 'Tortilla Wrap Sheets', 'Bakery', 'Pack (30 pcs)', 520.00, 1050.00, 20),
(6, 8, 'Frozen French Fries', 'Frozen Produce', 'Bag (2.5 kg)', 680.00, 1400.00, 25),
(7, 7, 'Cheddar Cheese Slices', 'Dairy', 'Pack (50 pcs)', 820.00, 1500.00, 25),
(8, 5, 'Signature Garlic Mayo', 'Sauces & Spices', 'Jar (2 L)', 380.00, 750.00, 20),
(9, 6, 'Smoky BBQ Sauce', 'Sauces & Spices', 'Jar (2 L)', 410.00, 800.00, 20),
(10, 14, 'Peri-Peri Spice Mix', 'Sauces & Spices', 'Tin (1 kg)', 620.00, 1200.00, 15),
(11, 9, 'Refined Soybean Oil', 'Cooking Oil', 'Can (5 L)', 890.00, 1300.00, 20),
(12, 10, 'Cola Fountain Syrup', 'Beverages', 'Box (10 L)', 1450.00, 3200.00, 15),
(13, 11, 'Branded Burger Boxes', 'Packaging', 'Bundle (100)', 550.00, 900.00, 50),
(14, 12, 'Cold Drink Paper Cups', 'Packaging', 'Bundle (100)', 420.00, 750.00, 40),
(15, 13, 'Printed Napkin Packs', 'Hygiene Supplies', 'Carton (20)', 600.00, 950.00, 30),
(16, 2, 'Frozen Chicken Nuggets', 'Frozen Meat', 'Pack (2 kg)', 980.00, 1900.00, 25),
(17, 16, 'Lemon Soda Syrup', 'Beverages', 'Box (10 L)', 1350.00, 2900.00, 15),
(18, 17, 'Sunflower Frying Oil', 'Cooking Oil', 'Can (5 L)', 960.00, 1450.00, 20),
(19, 18, 'Mozzarella Shreds', 'Dairy', 'Pack (2 kg)', 1100.00, 2000.00, 20),
(20, 19, 'Delivery Carry Bags', 'Packaging', 'Bundle (100)', 480.00, 850.00, 40);



INSERT INTO G09_Branch_Inventory (BranchID, ProductID, CurrentStock, LastUpdated) VALUES
(1, 1, 45, '2026-03-20 18:30:00'),
(1, 4, 18, '2026-03-21 14:15:00'),
(1, 11, 12, '2026-03-21 16:00:00'),
(2, 1, 50, '2026-03-20 19:00:00'),
(2, 6, 15, '2026-03-22 11:30:00'),
(3, 2, 28, '2026-03-19 17:45:00'),
(3, 8, 10, '2026-03-22 15:20:00'),
(4, 1, 70, '2026-03-23 10:00:00'),
(4, 7, 42, '2026-03-23 10:05:00'),
(5, 3, 16, '2026-03-22 20:10:00'),
(6, 4, 65, '2026-03-20 13:00:00'),
(7, 11, 8, '2026-03-23 12:40:00'),
(8, 1, 48, '2026-03-21 18:00:00'),
(8, 13, 95, '2026-03-21 18:05:00'),
(9, 5, 32, '2026-03-19 16:30:00'),
(10, 9, 14, '2026-03-22 14:00:00'),
(11, 1, 38, '2026-03-20 17:00:00'),
(11, 12, 10, '2026-03-20 17:05:00'),
(12, 14, 25, '2026-03-23 09:30:00'),
(13, 15, 60, '2026-03-21 15:00:00'),
(14, 16, 22, '2026-03-22 19:15:00');



INSERT INTO G09_Supply_Order (OrderID, BranchID, OrderDate, DeliveryDate, OrderStatus) VALUES
(1, 1, '2026-01-05', '2026-01-07', 'Delivered'),
(2, 2, '2026-01-06', '2026-01-08', 'Delivered'),
(3, 3, '2026-01-08', '2026-01-10', 'Delivered'),
(4, 4, '2026-01-10', '2026-01-12', 'Delivered'),
(5, 5, '2026-01-12', '2026-01-14', 'Delivered'),
(6, 6, '2026-01-15', '2026-01-17', 'Delivered'),
(7, 7, '2026-01-18', '2026-01-20', 'Delivered'),
(8, 8, '2026-01-20', '2026-01-22', 'Delivered'),
(9, 9, '2026-01-22', '2026-01-24', 'Delivered'),
(10, 10, '2026-01-25', '2026-01-27', 'Delivered'),
(11, 11, '2026-03-18', NULL, 'Approved'),
(12, 12, '2026-03-20', NULL, 'Approved'),
(13, 1, '2026-03-24', NULL, 'Pending'),
(14, 7, '2026-03-25', NULL, 'Pending'),
(15, 13, '2026-03-10', NULL, 'Cancelled'),
(16, 17, '2026-03-01', '2026-03-03', 'Delivered'),
(17, 18, '2026-03-04', '2026-03-06', 'Delivered'),
(18, 19, '2026-03-07', NULL, 'Approved'),
(19, 20, '2026-03-12', NULL, 'Pending'),
(20, 14, '2026-03-14', NULL, 'Cancelled');



INSERT INTO G09_Supply_Order_Item (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1, 50, 1200.00),
(1, 4, 80, 450.00),
(2, 1, 60, 1180.00),
(2, 6, 40, 680.00),
(3, 2, 35, 1650.00),
(3, 8, 25, 380.00),
(4, 1, 80, 1150.00),
(4, 7, 50, 820.00),
(5, 3, 45, 950.00),
(6, 4, 70, 450.00),
(7, 11, 30, 890.00),
(8, 1, 55, 1200.00),
(8, 13, 100, 550.00),
(9, 5, 40, 520.00),
(10, 9, 30, 410.00),
(11, 1, 45, 1200.00),
(11, 12, 10, 1450.00),
(12, 14, 60, 420.00),
(13, 4, 60, 450.00),
(13, 11, 25, 890.00),
(14, 11, 30, 890.00),
(15, 15, 40, 600.00),
(16, 17, 25, 1350.00),
(17, 18, 30, 960.00),
(18, 19, 20, 1100.00);



INSERT INTO G09_Inventory_Transaction (TransactionID, BranchID, ProductID, OrderID, TransactionType, Quantity, TransactionDate, Remarks) VALUES
(1, 1, 1, 1, 'Received', 50, '2026-01-07 10:15:00', 'Delivered via Order 1'),
(2, 1, 4, 1, 'Received', 80, '2026-01-07 10:15:00', 'Delivered via Order 1'),
(3, 2, 1, 2, 'Received', 60, '2026-01-08 11:00:00', 'Delivered via Order 2'),
(4, 2, 6, 2, 'Received', 40, '2026-01-08 11:00:00', 'Delivered via Order 2'),
(5, 3, 2, 3, 'Received', 35, '2026-01-10 09:30:00', 'Delivered via Order 3'),
(6, 4, 1, 4, 'Received', 80, '2026-01-12 14:20:00', 'Delivered via Order 4'),
(7, 5, 3, 5, 'Received', 45, '2026-01-14 12:00:00', 'Delivered via Order 5'),
(8, 8, 1, 8, 'Received', 55, '2026-01-22 15:45:00', 'Delivered via Order 8'),
(9, 1, 1, NULL, 'Used', -20, '2026-01-15 22:00:00', 'Weekly kitchen usage'),
(10, 1, 4, NULL, 'Used', -45, '2026-01-18 22:00:00', 'Weekly burger bun usage'),
(11, 2, 6, NULL, 'Used', -25, '2026-01-20 22:00:00', 'Weekend fries usage'),
(12, 4, 1, NULL, 'Used', -30, '2026-01-22 22:00:00', 'High lunch and dinner sales'),
(13, 5, 3, NULL, 'Used', -29, '2026-01-25 22:00:00', 'Wings combo usage'),
(14, 1, 4, NULL, 'Damaged', -12, '2026-01-19 09:00:00', 'Spoiled in storage'),
(15, 3, 8, NULL, 'Damaged', -5, '2026-01-23 13:10:00', 'Broken mayo jars'),
(16, 7, 11, NULL, 'Damaged', -4, '2026-01-26 16:40:00', 'Leaking oil cans'),
(17, 2, 1, NULL, 'Adjusted', 5, '2026-02-01 10:00:00', 'Monthly stock recount surplus'),
(18, 10, 9, NULL, 'Adjusted', -3, '2026-02-02 10:30:00', 'Monthly stock recount shortage'),
(19, 3, 8, 3, 'Received', 25, '2026-01-10 09:30:00', 'Delivered via Order 3'),
(20, 4, 7, 4, 'Received', 50, '2026-01-12 14:20:00', 'Delivered via Order 4'),
(21, 6, 4, 6, 'Received', 70, '2026-01-17 10:00:00', 'Delivered via Order 6'),
(22, 7, 11, 7, 'Received', 30, '2026-01-20 10:00:00', 'Delivered via Order 7'),
(23, 8, 13, 8, 'Received', 100, '2026-01-22 15:45:00', 'Delivered via Order 8'),
(24, 9, 5, 9, 'Received', 40, '2026-01-24 10:00:00', 'Delivered via Order 9'),
(25, 10, 9, 10, 'Received', 30, '2026-01-27 10:00:00', 'Delivered via Order 10'),
(26, 1, 1, NULL, 'Adjusted', 15, '2025-12-31 23:00:00', 'Opening stock'),
(27, 1, 4, NULL, 'Used', -5, '2026-02-28 22:00:00', 'Kitchen usage'),
(28, 1, 11, NULL, 'Adjusted', 12, '2025-12-31 23:00:00', 'Opening stock'),
(29, 2, 1, NULL, 'Used', -15, '2026-02-28 22:00:00', 'Kitchen usage'),
(30, 3, 2, NULL, 'Used', -7, '2026-02-28 22:00:00', 'Kitchen usage'),
(31, 3, 8, NULL, 'Used', -10, '2026-02-28 22:00:00', 'Kitchen usage'),
(32, 4, 1, NULL, 'Adjusted', 20, '2025-12-31 23:00:00', 'Opening stock'),
(33, 4, 7, NULL, 'Used', -8, '2026-02-28 22:00:00', 'Kitchen usage'),
(34, 6, 4, NULL, 'Used', -5, '2026-02-28 22:00:00', 'Kitchen usage'),
(35, 7, 11, NULL, 'Used', -18, '2026-02-28 22:00:00', 'Kitchen usage'),
(36, 8, 1, NULL, 'Used', -7, '2026-02-28 22:00:00', 'Kitchen usage'),
(37, 8, 13, NULL, 'Used', -5, '2026-02-28 22:00:00', 'Kitchen usage'),
(38, 9, 5, NULL, 'Used', -8, '2026-02-28 22:00:00', 'Kitchen usage'),
(39, 10, 9, NULL, 'Used', -13, '2026-02-28 22:00:00', 'Kitchen usage'),
(40, 11, 1, NULL, 'Adjusted', 38, '2025-12-31 23:00:00', 'Opening stock'),
(41, 11, 12, NULL, 'Adjusted', 10, '2025-12-31 23:00:00', 'Opening stock'),
(42, 12, 14, NULL, 'Adjusted', 25, '2025-12-31 23:00:00', 'Opening stock'),
(43, 13, 15, NULL, 'Adjusted', 60, '2025-12-31 23:00:00', 'Opening stock'),
(44, 14, 16, NULL, 'Adjusted', 22, '2025-12-31 23:00:00', 'Opening stock');



INSERT INTO G09_Monthly_Sales (SaleID, BranchID, SaleMonth, SaleYear, TotalRevenue, TotalOrders) VALUES
(1, 1, 1, 2026, 650000.00, 2100),
(2, 2, 1, 2026, 700000.00, 2350),
(3, 3, 1, 2026, 520000.00, 1780),
(4, 4, 1, 2026, 900000.00, 2800),
(5, 5, 1, 2026, 850000.00, 2650),
(6, 6, 1, 2026, 440000.00, 1500),
(7, 7, 1, 2026, 380000.00, 1310),
(8, 8, 1, 2026, 600000.00, 1950),
(9, 9, 1, 2026, 550000.00, 1820),
(10, 10, 1, 2026, 400000.00, 1380),
(11, 11, 2, 2026, 500000.00, 1690),
(12, 12, 2, 2026, 360000.00, 1240),
(13, 13, 2, 2026, 420000.00, 1450),
(14, 14, 2, 2026, 460000.00, 1580),
(15, 1, 2, 2026, 720000.00, 2400),
(16, 2, 2, 2026, 750000.00, 2520),
(17, 4, 11, 2026, 950000.00, 3010),
(18, 15, 2, 2026, 0.00, 0),
(19, 17, 2, 2026, 600000.00, 1980),
(20, 18, 2, 2026, 480000.00, 1600);



INSERT INTO G09_Royalty_Payment (PaymentID, AgreementID, BillingMonth, BillingYear, DueDate, AmountDue, AmountPaid, PaymentDate, PaymentStatus) VALUES
(1, 2, 1, 2026, '2026-02-10', 39000.00, 39000.00, '2026-02-05', 'Paid'),
(2, 4, 1, 2026, '2026-02-10', 42000.00, 42000.00, '2026-02-08', 'Paid'),
(3, 5, 1, 2026, '2026-02-10', 26000.00, 15000.00, '2026-02-09', 'Partially Paid'),
(4, 6, 1, 2026, '2026-02-10', 72000.00, 72000.00, '2026-02-04', 'Paid'),
(5, 7, 1, 2026, '2026-02-10', 68000.00, 0.00, NULL, 'Unpaid'),
(6, 8, 1, 2026, '2026-02-10', 22000.00, 22000.00, '2026-02-07', 'Paid'),
(7, 9, 1, 2026, '2026-02-10', 19000.00, 10000.00, '2026-02-12', 'Partially Paid'),
(8, 10, 1, 2026, '2026-02-10', 36000.00, 36000.00, '2026-02-06', 'Paid'),
(9, 11, 1, 2026, '2026-02-10', 33000.00, 0.00, NULL, 'Unpaid'),
(10, 12, 1, 2026, '2026-02-10', 20000.00, 20000.00, '2026-02-09', 'Paid'),
(11, 13, 2, 2026, '2026-03-10', 30000.00, 30000.00, '2026-03-06', 'Paid'),
(12, 14, 2, 2026, '2026-03-10', 18000.00, 0.00, NULL, 'Unpaid'),
(13, 15, 2, 2026, '2026-03-10', 21000.00, 12000.00, '2026-03-09', 'Partially Paid'),
(14, 16, 2, 2026, '2026-03-10', 23000.00, 23000.00, '2026-03-08', 'Paid'),
(15, 2, 2, 2026, '2026-03-10', 43200.00, 43200.00, '2026-03-05', 'Paid'),
(16, 4, 2, 2026, '2026-03-10', 45000.00, 25000.00, '2026-03-09', 'Partially Paid'),
(17, 6, 11, 2026, '2027-01-31', 76000.00, 0.00, NULL, 'Unpaid'),
(18, 19, 2, 2026, '2026-03-10', 36000.00, 36000.00, '2026-03-07', 'Paid'),
(19, 20, 2, 2026, '2026-03-10', 24000.00, 12000.00, '2026-03-09', 'Partially Paid'),
(20, 5, 2, 2026, '2026-03-10', 26000.00, 26000.00, '2026-03-06', 'Paid');



INSERT INTO G09_Quality_Audit (AuditID, BranchID, AuditDate, InspectorName, HygieneScore, AuditResult, Remarks) VALUES
(1, 1, '2026-01-15', 'Dr. Farhana Kabir', 92, 'Pass', 'Clean fryers and proper freezer temperature'),
(2, 2, '2026-01-18', 'Dr. Farhana Kabir', 88, 'Pass', 'Good kitchen sanitation'),
(3, 3, '2026-01-20', 'Engr. Sajjad Khan', 74, 'Warning', 'Exhaust hood needs cleaning'),
(4, 4, '2026-01-22', 'Dr. Farhana Kabir', 96, 'Pass', 'Excellent hygiene standard'),
(5, 5, '2026-01-25', 'Dr. Farhana Kabir', 94, 'Pass', 'Good cold storage maintenance'),
(6, 6, '2026-02-02', 'Engr. Sajjad Khan', 68, 'Warning', 'Dry storage shelves overcrowded'),
(7, 7, '2026-02-05', 'Engr. Sajjad Khan', 52, 'Fail', 'Expired sauce bottles found'),
(8, 8, '2026-02-08', 'M. A. Salam', 85, 'Pass', 'Clean counters and staff uniforms'),
(9, 9, '2026-02-10', 'M. A. Salam', 78, 'Warning', 'Handwash station soap empty'),
(10, 10, '2026-02-12', 'M. A. Salam', 82, 'Pass', NULL),
(11, 11, '2026-02-15', 'Nusrat Rahman', 90, 'Pass', 'Well maintained freezer logs'),
(12, 12, '2026-02-18', 'Nusrat Rahman', 58, 'Fail', 'Drainage blockage near kitchen sink'),
(13, 13, '2026-02-20', 'Engr. Sajjad Khan', 86, 'Pass', 'All food safety rules followed'),
(14, 14, '2026-02-22', 'Engr. Sajjad Khan', 81, 'Pass', NULL),
(15, 7, '2026-03-05', 'Dr. Farhana Kabir', 84, 'Pass', 'Follow-up audit passed'),
(16, 12, '2026-03-10', 'Nusrat Rahman', 79, 'Warning', 'Drainage fixed, floor mats pending'),
(17, 17, '2026-03-12', 'Dr. Farhana Kabir', 91, 'Pass', 'Clean prep station'),
(18, 18, '2026-03-14', 'M. A. Salam', 83, 'Pass', 'Proper cold-chain records'),
(19, 19, '2026-03-16', 'Nusrat Rahman', 76, 'Warning', 'Minor sink splash guard needed'),
(20, 20, '2026-03-18', 'Engr. Sajjad Khan', 87, 'Pass', 'Compliant with QSR standards');



INSERT INTO G09_Support_Ticket (TicketID, BranchID, IssueCategory, Priority, CreatedDate, ResolvedDate, TicketStatus) VALUES
(1, 1, 'POS Software', 'High', '2026-02-02 10:00:00', '2026-02-02 14:30:00', 'Resolved'),
(2, 2, 'Kitchen Equipment', 'Critical', '2026-02-05 12:15:00', '2026-02-05 18:00:00', 'Closed'),
(3, 3, 'Supply Delay', 'Medium', '2026-02-07 09:40:00', '2026-02-08 11:00:00', 'Resolved'),
(4, 4, 'POS Software', 'Low', '2026-02-10 15:20:00', '2026-02-11 10:00:00', 'Closed'),
(5, 5, 'HVAC / AC', 'High', '2026-02-12 13:00:00', '2026-02-14 16:45:00', 'Resolved'),
(6, 6, 'Kitchen Equipment', 'Critical', '2026-02-16 11:30:00', '2026-02-17 09:15:00', 'Closed'),
(7, 7, 'Staff Training', 'Medium', '2026-02-18 10:00:00', '2026-02-21 17:00:00', 'Resolved'),
(8, 8, 'POS Software', 'High', '2026-02-22 14:10:00', '2026-02-22 19:00:00', 'Closed'),
(9, 9, 'Freezer Fault', 'Critical', '2026-02-25 08:30:00', '2026-02-25 16:20:00', 'Resolved'),
(10, 10, 'Supply Delay', 'Low', '2026-03-01 11:00:00', '2026-03-03 13:00:00', 'Closed'),
(11, 11, 'Kitchen Equipment', 'High', '2026-03-10 16:00:00', '2026-03-12 12:30:00', 'Resolved'),
(12, 12, 'Plumbing', 'High', '2026-03-15 09:00:00', NULL, 'In Progress'),
(13, 1, 'Freezer Fault', 'Critical', '2026-03-22 13:45:00', NULL, 'In Progress'),
(14, 3, 'POS Software', 'Medium', '2026-03-24 10:20:00', NULL, 'Open'),
(15, 7, 'Kitchen Equipment', 'High', '2026-03-25 17:00:00', NULL, 'Open'),
(16, 15, 'Renovation Permit', 'Low', '2026-03-20 11:30:00', NULL, 'Open'),
(17, 17, 'POS Software', 'Low', '2026-03-11 09:30:00', '2026-03-11 11:00:00', 'Closed'),
(18, 18, 'HVAC / AC', 'Medium', '2026-03-13 14:00:00', '2026-03-14 10:00:00', 'Resolved'),
(19, 19, 'Supply Delay', 'Medium', '2026-03-17 16:15:00', NULL, 'Open'),
(20, 20, 'Kitchen Equipment', 'High', '2026-03-19 12:00:00', NULL, 'In Progress');





-- EXAMPLES OF INSERT, UPDATE, DELETE 

START TRANSACTION;



INSERT INTO G09_Franchisee (FranchiseeID, FullName, Phone, Email, NIDNumber, City, JoinDate) VALUES
(21, 'Mahfuzur Rahman', '01718-900801', 'mahfuz.rahman@crunchclub.bd', '1989100001021', 'Dhaka', '2026-03-26');



UPDATE G09_Employee
SET Salary = 19500.00, Bonus = 1500.00
WHERE EmpID = 3;



INSERT INTO G09_Support_Ticket (TicketID, BranchID, IssueCategory, Priority, CreatedDate, ResolvedDate, TicketStatus) VALUES
(21, 4, 'POS Printer Jam', 'Medium', '2026-03-26 11:00:00', NULL, 'Open');



DELETE FROM G09_Franchisee
WHERE FranchiseeID = 21;



UPDATE G09_Branch_Inventory
SET CurrentStock = CurrentStock + 45, LastUpdated = '2026-03-26 15:00:00'
WHERE BranchID = 11 AND ProductID = 1;



INSERT INTO G09_Quality_Audit (AuditID, BranchID, AuditDate, InspectorName, HygieneScore, AuditResult, Remarks) VALUES
(21, 1, '2026-03-26', 'Dr. Farhana Kabir', 95, 'Pass', 'Quarterly re-inspection passed');



UPDATE G09_Royalty_Payment
SET AmountPaid = 30000.00, PaymentDate = '2026-03-26', PaymentStatus = 'Partially Paid'
WHERE PaymentID = 5;



DELETE FROM G09_Quality_Audit
WHERE AuditID = 21;



INSERT INTO G09_Supply_Order (OrderID, BranchID, OrderDate, DeliveryDate, OrderStatus) VALUES
(21, 11, '2026-03-26', NULL, 'Pending');



UPDATE G09_Support_Ticket
SET TicketStatus = 'Resolved', ResolvedDate = '2026-03-26 16:00:00'
WHERE TicketID = 21;



DELETE FROM G09_Support_Ticket
WHERE TicketID = 21;



DELETE FROM G09_Supply_Order
WHERE OrderID = 21;



ROLLBACK;





-- SQL QUERIES

-- Q1. Show the name, address and phone of all active branches in Dhaka.
SELECT BranchName, Address, Phone
FROM G09_Branch
WHERE City = 'Dhaka' AND Status = 'Active';



-- Q2. Find employees whose salary is greater than 35,000 Tk, sorted highest to lowest.
SELECT EmpName, Role, Salary
FROM G09_Employee
WHERE Salary > 35000
ORDER BY Salary DESC;



-- Q3. Find products whose names start with 'C' or 'S', sorted alphabetically.
SELECT ProductName, Category, SupplyPrice, RetailPrice
FROM G09_Product
WHERE ProductName LIKE 'C%' OR ProductName LIKE 'S%'
ORDER BY ProductName ASC;



-- Q4. Show quality audits with result 'Fail' or 'Warning', sorted by lowest score first.
SELECT AuditID, BranchID, AuditDate, HygieneScore, AuditResult, Remarks
FROM G09_Quality_Audit
WHERE AuditResult = 'Fail' OR AuditResult = 'Warning'
ORDER BY HygieneScore ASC;



-- Q5. Find products with a supply price between 400 and 1,000 Tk.
SELECT ProductName, Unit, SupplyPrice
FROM G09_Product
WHERE SupplyPrice BETWEEN 400 AND 1000;



-- Q6. Find branches located in Chattogram, Sylhet, or Rajshahi.
SELECT BranchID, BranchName, City, Status
FROM G09_Branch
WHERE City IN ('Chattogram', 'Sylhet', 'Rajshahi');



-- Q7. Find employees who have a NULL bonus.
SELECT EmpID, EmpName, Role, Salary, Bonus
FROM G09_Employee
WHERE Bonus IS NULL;



-- Q8. Show the top 5 highest monthly sales records.
SELECT SaleID, BranchID, SaleMonth, SaleYear, TotalRevenue
FROM G09_Monthly_Sales
ORDER BY TotalRevenue DESC
LIMIT 5;



-- Q9. Find quality audits whose hygiene score is NOT between 75 and 95.
SELECT AuditID, BranchID, HygieneScore, AuditResult
FROM G09_Quality_Audit
WHERE HygieneScore NOT BETWEEN 75 AND 95;



-- Q10. Find support tickets whose priority is NOT Low or Medium.
SELECT TicketID, BranchID, IssueCategory, Priority, TicketStatus
FROM G09_Support_Ticket
WHERE Priority NOT IN ('Low', 'Medium');



-- Q11. Find total employees, total salary, average salary, lowest salary and highest salary.
SELECT COUNT(EmpID) AS Total_Emp, SUM(Salary) AS Total_Salary, AVG(Salary) AS Avg_Salary, MIN(Salary) AS Min_Salary, MAX(Salary) AS Max_Salary
FROM G09_Employee;



-- Q12. Count how many branches are in each city.
SELECT City, COUNT(BranchID) AS Branch_Count
FROM G09_Branch
GROUP BY City;



-- Q13. Find the total revenue of each branch and show only branches above 700,000 Tk.
SELECT BranchID, SUM(TotalRevenue) AS Total_Rev
FROM G09_Monthly_Sales
GROUP BY BranchID
HAVING SUM(TotalRevenue) > 700000;



-- Q14. Find the average hygiene score of each branch and display those averaging below 80.
SELECT BranchID, AVG(HygieneScore) AS Avg_Score
FROM G09_Quality_Audit
GROUP BY BranchID
HAVING AVG(HygieneScore) < 80;



-- Q15. Find the total damaged quantity of each product.
SELECT p.ProductName, SUM(ABS(it.Quantity)) AS Total_Damaged
FROM G09_Inventory_Transaction it
JOIN G09_Product p ON it.ProductID = p.ProductID
WHERE it.TransactionType = 'Damaged'
GROUP BY p.ProductID, p.ProductName;



-- Q16. Show all branches with their franchisee names and phones using an INNER JOIN.
SELECT b.BranchName, b.City, f.FullName, f.Phone
FROM G09_Branch b
INNER JOIN G09_Franchisee f ON b.FranchiseeID = f.FranchiseeID;



-- Q17. Find all branches that have no support tickets using a LEFT JOIN.
SELECT b.BranchID, b.BranchName, b.City
FROM G09_Branch b
LEFT JOIN G09_Support_Ticket st ON b.BranchID = st.BranchID
WHERE st.TicketID IS NULL;



-- Q18. Show all franchisees and their branches, including franchisees with no branch, using a RIGHT JOIN.
SELECT f.FranchiseeID, f.FullName, b.BranchName, b.Status
FROM G09_Branch b
RIGHT JOIN G09_Franchisee f ON b.FranchiseeID = f.FranchiseeID;



-- Q19. Show all franchisees and all branches.
SELECT f.FranchiseeID, f.FullName, b.BranchName
FROM G09_Franchisee f
LEFT JOIN G09_Branch b ON f.FranchiseeID = b.FranchiseeID
UNION
SELECT f.FranchiseeID, f.FullName, b.BranchName
FROM G09_Franchisee f
RIGHT JOIN G09_Branch b ON f.FranchiseeID = b.FranchiseeID;



-- Q20. Find the total invoice amount of each Delivered supply order with the branch name.
SELECT so.OrderID, b.BranchName, so.OrderDate, SUM(soi.Quantity * soi.UnitPrice) AS Order_Total
FROM G09_Supply_Order so
JOIN G09_Branch b ON so.BranchID = b.BranchID
JOIN G09_Supply_Order_Item soi ON so.OrderID = soi.OrderID
WHERE so.OrderStatus = 'Delivered'
GROUP BY so.OrderID, b.BranchName, so.OrderDate;



-- Q21. Find branches that have at least one employee.
SELECT BranchID, BranchName
FROM G09_Branch b
WHERE EXISTS (SELECT 1 FROM G09_Employee e WHERE e.BranchID = b.BranchID);


-- Q22. Find employees who earn more than the overall average salary.
SELECT EmpName, Role, Salary
FROM G09_Employee
WHERE Salary > (SELECT AVG(Salary) FROM G09_Employee WHERE Salary IS NOT NULL);



-- Q23. Find branches that failed at least one quality audit.
SELECT BranchID, BranchName, City
FROM G09_Branch
WHERE BranchID IN (SELECT BranchID FROM G09_Quality_Audit WHERE AuditResult = 'Fail');



-- Q24. Find employees whose salary is greater than ANY salary in Branch 2.
SELECT EmpName, Salary, BranchID
FROM G09_Employee
WHERE Salary > ANY (SELECT Salary FROM G09_Employee WHERE BranchID = 2);



-- Q25. Find employees whose salary is greater than ALL salaries in Branch 3.
SELECT EmpName, Salary, BranchID
FROM G09_Employee
WHERE Salary > ALL (SELECT Salary FROM G09_Employee WHERE BranchID = 3);



-- Q26. List all distinct cities that have either a branch or a supplier.
SELECT City FROM G09_Branch
UNION
SELECT City FROM G09_Supplier;



-- Q27. Show a combined directory of all franchisees and suppliers with their phones.
SELECT FullName AS Name, Phone, City, 'Franchisee' AS Type
FROM G09_Franchisee
UNION ALL
SELECT SupplierName AS Name, Phone, City, 'Supplier' AS Type
FROM G09_Supplier;



-- Q28. Which branches have overdue royalty payments with more than 10,000 Tk still unpaid?
CREATE OR REPLACE VIEW G09_Overdue_Royalties_View AS
SELECT rp.PaymentID, b.BranchName, b.City, (rp.AmountDue - rp.AmountPaid) AS BalanceDue
FROM G09_Royalty_Payment rp
JOIN G09_Franchise_Agreement fa ON rp.AgreementID = fa.AgreementID
JOIN G09_Branch b ON fa.BranchID = b.BranchID
WHERE rp.DueDate < CURDATE() AND rp.AmountPaid < rp.AmountDue;

SELECT * FROM G09_Overdue_Royalties_View WHERE BalanceDue > 10000;



-- Q29. Which branch inventory items are at or below their reorder level, ordered from largest shortage to smallest?
CREATE OR REPLACE VIEW G09_Low_Stock_Alert_View AS
SELECT b.BranchName, p.ProductName, bi.CurrentStock, p.ReorderLevel, (p.ReorderLevel - bi.CurrentStock) AS Shortage
FROM G09_Branch_Inventory bi
JOIN G09_Branch b ON bi.BranchID = b.BranchID
JOIN G09_Product p ON bi.ProductID = p.ProductID
WHERE bi.CurrentStock <= p.ReorderLevel;

SELECT * FROM G09_Low_Stock_Alert_View ORDER BY Shortage DESC;



-- Q30. Summarize total overdue balances per city.
SELECT City, COUNT(*) AS Overdue_Invoices, SUM(BalanceDue) AS Total_Overdue_Tk
FROM G09_Overdue_Royalties_View
GROUP BY City
ORDER BY Total_Overdue_Tk DESC;