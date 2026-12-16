const afterStatements = [
  `INSERT INTO FlooringRequest
      (request_id, client_id, service_address, status, request_date) VALUES
      (10, 3, '3 Demo Way', 'Submitted', CURRENT_TIMESTAMP),
      (11, 6, '6 Demo Way', 'Submitted', CURRENT_TIMESTAMP),
      (12, 1, '1 Demo Way', 'Accepted', '2026-03-08 09:00:00')`,
  `INSERT INTO RequestArea
      (area_id, request_id, area_name, square_footage, product_id, removal_required) VALUES
      (10, 10, 'Bedroom', 120, 1, FALSE),
      (11, 11, 'Hallway', 80, 2, FALSE),
      (12, 12, 'Kitchen', 200, 3, FALSE)`,
  `INSERT INTO Quote
      (quote_id, request_id, version_number, quote_date, material_cost, labor_cost,
       total_price, proposed_installation_date, status)
    VALUES (5, 12, 1, '2026-03-09 09:00:00', 1000, 200, 1200, '2026-03-24', 'Accepted')`,
  `INSERT INTO FlooringOrder
      (order_id, accepted_quote_id, agreed_total, status, accepted_at,
       scheduled_installation_date, actual_installation_date, completion_date)
    VALUES (5, 5, 1200, 'Completed', '2026-03-10 09:00:00',
            '2026-03-24', CURRENT_DATE, CURRENT_DATE)`,
  "UPDATE OrderArea SET square_footage = 500 WHERE order_area_id = 2",
  "UPDATE OrderMaterial SET actual_quantity = 550 WHERE order_material_id = 2",
  `INSERT INTO OrderArea (order_area_id, order_id, area_name, square_footage)
    VALUES (5, 5, 'Kitchen', 200)`,
  `INSERT INTO OrderMaterial
      (order_material_id, order_id, area_id, product_id, estimated_quantity,
       actual_quantity, estimated_unit_price, actual_unit_price)
    VALUES (5, 5, 5, 3, 200, 210, 5.00, 5.00)`,
  "INSERT INTO Bill (bill_id, order_id, bill_date, status) VALUES (5, 5, CURRENT_TIMESTAMP, 'Unpaid')",
  `INSERT INTO BillVersion (bill_version_id, bill_id, version_number, issue_date, total_amount, due_date)
    SELECT 6, bill_id, 1, bill_date, 1200, DATE(bill_date + INTERVAL 7 DAY)
      FROM Bill WHERE bill_id = 5`,
  `INSERT INTO Payment (payment_id, bill_version_id, payment_date, amount_paid, payment_method)
    SELECT 5, 5, bill_date + INTERVAL 10 DAY, 950, 'Demo' FROM Bill WHERE bill_id = 2`,
  "UPDATE Bill SET status = 'Paid' WHERE bill_id = 2",
];

const beforeStatements = [
  "UPDATE Bill SET status = 'Partially Paid' WHERE bill_id = 2",
  "DELETE FROM Payment WHERE payment_id = 5",
  "DELETE FROM BillVersion WHERE bill_version_id = 6",
  "DELETE FROM Bill WHERE bill_id = 5",
  "DELETE FROM OrderMaterial WHERE order_material_id = 5",
  "DELETE FROM OrderArea WHERE order_area_id = 5",
  "UPDATE OrderArea SET square_footage = 300 WHERE order_area_id = 2",
  "UPDATE OrderMaterial SET actual_quantity = 360 WHERE order_material_id = 2",
  "DELETE FROM FlooringOrder WHERE order_id = 5",
  "DELETE FROM Quote WHERE quote_id = 5",
  "DELETE FROM RequestArea WHERE area_id IN (10, 11, 12)",
  "DELETE FROM FlooringRequest WHERE request_id IN (10, 11, 12)",
];

export async function setDemoScenario(pool, scenario) {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();
    const [[state]] = await connection.query("SELECT scenario FROM DashboardDemoState WHERE id = 1 FOR UPDATE");
    if (!state) throw new Error("Dashboard demo data is missing. Run npm run demo:setup.");
    if (state.scenario !== scenario) {
      const statements = scenario === "after" ? afterStatements : beforeStatements;
      for (const sql of statements) await connection.query(sql);
      await connection.execute("UPDATE DashboardDemoState SET scenario = ? WHERE id = 1", [scenario]);
    }
    await connection.commit();
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}
