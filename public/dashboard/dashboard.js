const form = document.querySelector("#report-form");
const reportSelect = document.querySelector("#report");
const monthField = document.querySelector("#month-field");
const month = document.querySelector("#month");
const run = document.querySelector("#run");
const demo = document.querySelector("#demo");
const scenarioStatus = document.querySelector("#scenario-status");
const demoButtons = [...demo.querySelectorAll("button")];
const status = document.querySelector("#status");
const heading = document.querySelector("#results-heading");
const table = document.querySelector("#results-table");
const sqlDetail = document.querySelector("#sql-detail");
const sql = document.querySelector("#sql");
const parameters = document.querySelector("#parameters");

const currency = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" });
const quantity = new Intl.NumberFormat("en-US", { maximumFractionDigits: 2 });
const columnLabels = {
  client_id: "Client ID",
  client_name: "Client",
  completed_projects: "Completed projects",
  request_count: "Requests",
  request_id: "Project request",
  service_address: "Service address",
  quote_id: "Quote",
  accepted_at: "Accepted on",
  quoted_amount: "Quoted amount",
  scheduled_installation_date: "Scheduled installation",
  email: "Email",
  order_id: "Order",
  total_square_footage: "Total sq. ft.",
  completion_date: "Completed on",
  total_project_price: "Total project price",
  product_id: "Product ID",
  product_name: "Product",
  material: "Material",
  installed_square_footage: "Installed sq. ft.",
  pricing_unit: "Unit",
  estimated_quantity: "Estimated quantity",
  actual_quantity: "Actual quantity",
  percentage_difference: "Quantity over estimate",
  additional_material_cost: "Additional material cost",
  bill_id: "Bill number",
  bill_date: "Bill generated",
  amount_due: "Amount due",
  days_outstanding: "Days outstanding",
  overdue_bills: "Overdue bills",
  number_of_bills: "Bills",
  total_paid: "Total paid",
  average_payment_hours: "Average payment time",
};
const moneyColumns = new Set([
  "total_paid", "quoted_amount", "total_project_price", "additional_material_cost", "amount_due",
]);
const quantityColumns = new Set([
  "total_square_footage", "installed_square_footage", "estimated_quantity", "actual_quantity",
]);

function formatValue(key, value) {
  if (value === null) return "—";
  if (moneyColumns.has(key)) return currency.format(value);
  if (quantityColumns.has(key)) return quantity.format(value);
  if (key === "percentage_difference") return `${quantity.format(value)}%`;
  if (key === "average_payment_hours") return `${quantity.format(value)} h`;
  return String(value);
}

async function api(path, options) {
  const response = await fetch(`/dashboard/api/${path}`, options);
  if (!response.ok) {
    const error = await response.json().catch(() => ({}));
    throw new Error(error.error || `Request failed (${response.status}).`);
  }
  return response.json();
}

function updateMonthField() {
  const showMonth = reportSelect.value === "3";
  monthField.hidden = !showMonth;
  month.required = showMonth;
}

function setBusy(busy) {
  for (const input of [reportSelect, month, run, ...demoButtons]) input.disabled = busy;
}

function renderTable(rows) {
  table.hidden = rows.length === 0;
  table.tHead.replaceChildren();
  table.tBodies[0].replaceChildren();
  if (table.hidden) return;
  const keys = Object.keys(rows[0]);
  const headers = table.tHead.insertRow();
  for (const key of keys) {
    const cell = document.createElement("th");
    cell.scope = "col";
    cell.textContent = columnLabels[key] || key;
    headers.append(cell);
  }
  for (const row of rows) {
    const tr = table.tBodies[0].insertRow();
    for (const key of keys) tr.insertCell().textContent = formatValue(key, row[key]);
  }
}

async function runReport() {
  const id = reportSelect.value;
  const suffix = id === "3" ? `?month=${encodeURIComponent(month.value)}` : "";
  heading.textContent = reportSelect.selectedOptions[0].textContent;
  status.textContent = "Running report…";
  table.hidden = true;
  sqlDetail.hidden = true;

  const report = await api(`reports/${id}${suffix}`);
  renderTable(report.rows);
  status.textContent = report.rows.length === 0
    ? "No matching records."
    : `${report.rows.length} ${report.rows.length === 1 ? "result" : "results"}`;
  sql.textContent = report.sql;
  parameters.hidden = report.parameters.length === 0;
  parameters.textContent = report.parameters.length
    ? `Bound dates: ${report.parameters[0]} (inclusive) to ${report.parameters[1]} (exclusive).`
    : "";
  sqlDetail.hidden = false;
}

function showError(error) {
  table.hidden = true;
  sqlDetail.hidden = true;
  status.textContent = error.message;
}

function showScenario(scenario) {
  scenarioStatus.textContent = scenario === "after" ? "After changes" : "Before changes";
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  setBusy(true);
  try {
    await runReport();
  } catch (error) {
    showError(error);
  } finally {
    setBusy(false);
  }
});

reportSelect.addEventListener("change", updateMonthField);

for (const button of demoButtons) {
  button.addEventListener("click", async () => {
    if (!form.reportValidity()) return;
    setBusy(true);
    status.textContent = "Updating demo data…";
    table.hidden = true;
    sqlDetail.hidden = true;
    try {
      const { scenario } = await api("demo", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ scenario: button.dataset.scenario }),
      });
      showScenario(scenario);
      await runReport();
    } catch (error) {
      showError(error);
    } finally {
      setBusy(false);
    }
  });
}

async function initialize() {
  const { reports, demoEnabled, demoMonth } = await api("reports");
  reportSelect.replaceChildren(...reports.map(({ id, title }) => new Option(`${id}. ${title}`, id)));
  const today = new Date();
  month.value = demoMonth || `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, "0")}`;
  updateMonthField();
  if (demoEnabled) {
    demo.hidden = false;
    try {
      const { scenario } = await api("demo");
      showScenario(scenario);
    } catch {
      scenarioStatus.textContent = "Run npm run demo:setup to populate the demo database.";
    }
  }
  try {
    await runReport();
  } finally {
    setBusy(false);
  }
}

initialize().catch(showError);
