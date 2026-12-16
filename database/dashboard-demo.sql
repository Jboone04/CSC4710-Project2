-- Synthetic fixtures for the dedicated FlooringBusinessDemo database only.
INSERT INTO Client (client_id, first_name, last_name, address, phone, email) VALUES
    (1, 'Alice', 'Oak', '1 Demo Way', '555-0101', 'alice@example.test'),
    (2, 'Bob', 'Pine', '2 Demo Way', '555-0102', 'bob@example.test'),
    (3, 'Cara', 'Reed', '3 Demo Way', '555-0103', 'cara@example.test'),
    (4, 'Dan', 'Vale', '4 Demo Way', '555-0104', 'dan@example.test'),
    (5, 'Erin', 'Lane', '5 Demo Way', '555-0105', 'erin@example.test'),
    (6, 'Finn', 'Brook', '6 Demo Way', '555-0106', 'finn@example.test'),
    (7, 'Grace', 'Stone', '7 Demo Way', '555-0107', 'grace@example.test'),
    (8, 'Hank', 'Ash', '8 Demo Way', '555-0108', 'hank@example.test');

INSERT INTO FlooringProduct
    (product_id, product_name, category, brand, material, color, unit_price, pricing_unit)
VALUES
    (1, 'Solid Oak', 'Hardwood', 'Demo Flooring', 'Oak', 'Natural', 4.00, 'sq. ft.'),
    (2, 'Waterproof Plank', 'Vinyl', 'Demo Flooring', 'Vinyl', 'Gray', 3.00, 'sq. ft.'),
    (3, 'White Porcelain', 'Tile', 'Demo Flooring', 'Porcelain', 'White', 5.00, 'sq. ft.');

INSERT INTO FlooringRequest
    (request_id, client_id, service_address, status, request_date)
VALUES
    (1, 1, '1 Demo Way', 'Accepted', '2026-02-01'),
    (2, 2, '2 Demo Way', 'Accepted', '2026-02-01'),
    (3, 2, '2 Demo Way', 'Accepted', '2026-02-03'),
    (4, 7, '7 Demo Way', 'Accepted', '2026-02-01'),
    (5, 3, '3 Demo Way', 'Submitted', '2026-02-01'),
    (6, 3, '3 Demo Way', 'Submitted', '2026-02-02'),
    (7, 4, '4 Demo Way', 'Submitted', '2026-02-01'),
    (8, 4, '4 Demo Way', 'Submitted', '2026-02-02'),
    (9, 4, '4 Demo Way', 'Submitted', '2026-02-03'),
    (20, 8, '8 Demo Way', 'Accepted', '2026-04-01'),
    (21, 8, '8 Demo Way', 'Accepted', '2026-04-02');

INSERT INTO RequestArea
    (area_id, request_id, area_name, square_footage, product_id, removal_required)
VALUES
    (1, 1, 'Living room', 500, 1, FALSE),
    (2, 2, 'Basement', 600, 2, FALSE),
    (3, 3, 'Bedroom', 120, 1, FALSE),
    (4, 4, 'Hallway', 140, 1, FALSE),
    (5, 5, 'Kitchen', 100, 3, FALSE),
    (6, 6, 'Bathroom', 75, 3, FALSE),
    (7, 7, 'Living room', 180, 2, FALSE),
    (8, 8, 'Bedroom', 140, 2, FALSE),
    (9, 9, 'Bathroom', 70, 3, FALSE),
    (20, 20, 'Closet', 30, 1, FALSE),
    (21, 21, 'Hallway', 50, 1, FALSE);

INSERT INTO Quote
    (quote_id, request_id, version_number, quote_date, material_cost, labor_cost,
     total_price, proposed_installation_date, status)
VALUES
    (1, 1, 1, '2026-02-10', 2200, 300, 2500, '2026-03-20', 'Accepted'),
    (2, 2, 1, '2026-02-10', 990, 60, 1050, '2026-03-21', 'Accepted'),
    (3, 3, 1, '2026-02-10', 520, 80, 600, '2026-03-22', 'Accepted'),
    (4, 4, 1, '2026-02-10', 600, 400, 1000, '2026-03-23', 'Accepted'),
    (20, 20, 1, '2026-04-02', 150, 30, 180, '2026-04-20', 'Accepted'),
    (21, 21, 1, '2026-04-03', 220, 100, 320, '2026-04-21', 'Accepted');

INSERT INTO FlooringOrder
    (order_id, accepted_quote_id, agreed_total, status, accepted_at,
     scheduled_installation_date, actual_installation_date, completion_date)
VALUES
    (1, 1, 2500, 'Completed', '2026-03-04 10:00:00', '2026-03-20',
     CURRENT_DATE - INTERVAL 26 DAY, CURRENT_DATE - INTERVAL 25 DAY),
    (2, 2, 1050, 'Completed', '2026-03-05 10:00:00', '2026-03-21',
     CURRENT_DATE - INTERVAL 21 DAY, CURRENT_DATE - INTERVAL 20 DAY),
    (3, 3, 600, 'Completed', '2026-03-06 10:00:00', '2026-03-22',
     CURRENT_DATE - INTERVAL 20 DAY, CURRENT_DATE - INTERVAL 19 DAY),
    (4, 4, 1000, 'Completed', '2026-03-07 10:00:00', '2026-03-23',
     CURRENT_DATE - INTERVAL 16 DAY, CURRENT_DATE - INTERVAL 15 DAY),
    (20, 20, 180, 'Completed', '2026-04-04 10:00:00', '2026-04-20',
     CURRENT_DATE - INTERVAL 31 DAY, CURRENT_DATE - INTERVAL 30 DAY),
    (21, 21, 320, 'Completed', '2026-04-05 10:00:00', '2026-04-21',
     CURRENT_DATE - INTERVAL 32 DAY, CURRENT_DATE - INTERVAL 31 DAY);

INSERT INTO OrderArea (order_area_id, order_id, area_name, square_footage) VALUES
    (1, 1, 'Living room', 500),
    (2, 2, 'Basement', 300),
    (3, 3, 'Bedroom', 120),
    (4, 4, 'Hallway', 140),
    (20, 20, 'Closet', 30),
    (21, 21, 'Hallway', 50);

INSERT INTO OrderMaterial
    (order_material_id, order_id, area_id, product_id, estimated_quantity,
     actual_quantity, estimated_unit_price, actual_unit_price)
VALUES
    (1, 1, 1, 1, 550, 620, 4.00, NULL),
    (2, 2, 2, 2, 330, 360, 3.00, 3.00),
    (3, 3, 3, 1, 130, 130, 4.00, 4.00),
    (4, 4, 4, 1, 150, 151, 4.00, 4.00),
    (20, 20, 20, 1, 34, 33, 4.00, 4.00),
    (21, 21, 21, 1, 55, 55, 4.00, 4.00);

INSERT INTO Bill (bill_id, order_id, bill_date, status) VALUES
    (1, 1, CURRENT_TIMESTAMP - INTERVAL 25 DAY, 'Paid'),
    (2, 2, CURRENT_TIMESTAMP - INTERVAL 20 DAY, 'Partially Paid'),
    (3, 3, CURRENT_TIMESTAMP - INTERVAL 19 DAY, 'Unpaid'),
    (4, 4, CURRENT_TIMESTAMP - INTERVAL 15 DAY, 'Paid'),
    (20, 20, CURRENT_TIMESTAMP - INTERVAL 30 DAY, 'Paid'),
    (21, 21, CURRENT_TIMESTAMP - INTERVAL 31 DAY, 'Paid');

INSERT INTO BillVersion (bill_version_id, bill_id, version_number, issue_date, total_amount, due_date)
SELECT bill_id, bill_id, 1, bill_date,
       CASE bill_id WHEN 1 THEN 2500 WHEN 2 THEN 1000 WHEN 3 THEN 600 WHEN 20 THEN 180 WHEN 21 THEN 320 ELSE 1000 END,
       DATE(bill_date + INTERVAL 7 DAY)
FROM Bill;

INSERT INTO BillVersion (bill_version_id, bill_id, version_number, issue_date, total_amount, due_date)
SELECT 5, bill_id, 2, bill_date + INTERVAL 2 DAY, 1050, DATE(bill_date + INTERVAL 7 DAY)
FROM Bill WHERE bill_id = 2;

INSERT INTO Payment (payment_id, bill_version_id, payment_date, amount_paid, payment_method)
SELECT bill_id, bill_id,
       CASE bill_id WHEN 1 THEN bill_date + INTERVAL 2 HOUR
                    WHEN 2 THEN bill_date + INTERVAL 1 DAY
                    WHEN 20 THEN bill_date + INTERVAL 20 DAY
                    WHEN 21 THEN bill_date + INTERVAL 22 DAY
                    ELSE bill_date + INTERVAL 23 HOUR END,
       CASE bill_id WHEN 1 THEN 2500 WHEN 2 THEN 100 WHEN 20 THEN 180 WHEN 21 THEN 320 ELSE 1000 END,
       'Demo'
FROM Bill WHERE bill_id IN (1, 2, 4, 20, 21);

CREATE TABLE DashboardDemoState (
    id INT PRIMARY KEY,
    scenario VARCHAR(10) NOT NULL
);
INSERT INTO DashboardDemoState (id, scenario) VALUES (1, 'before');
