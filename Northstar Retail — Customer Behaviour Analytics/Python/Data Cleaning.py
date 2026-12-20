
import pandas as pd

# ============================================================
# PROJECT: NSR-001 | Retail Sales Data Audit
# PURPOSE: Data Inspection, Cleaning and Export
# TOOLS: Python, Pandas
# ============================================================


# 1. LOAD DATASETS
customers = pd.read_csv("customers.csv")
orders = pd.read_csv("orders_raw.csv")
products = pd.read_csv("products.csv")
returns = pd.read_csv("returns.csv")


# 2. INITIAL DATA INSPECTION
datasets = {
    "Customers": customers,
    "Orders": orders,
    "Products": products,
    "Returns": returns
}

print("\n========== INITIAL DATA INSPECTION ==========")

for name, df in datasets.items():
    print(f"\n--- {name} ---")
    print("Shape:", df.shape)
    print("Columns:", df.columns.tolist())
    print("Data Types:\n", df.dtypes)
    print("Missing Values:\n", df.isnull().sum())
    print("Exact Duplicate Rows:", df.duplicated().sum())


# 3. ADDITIONAL DATA VALIDATION
print("\n========== DATA VALIDATION ==========")

print(
    "Duplicate Order IDs:",
    orders.duplicated(subset="order_id", keep=False).sum()
)

print(
    "Return Order IDs Matching Orders:",
    returns["order_id"].isin(orders["order_id"]).sum()
)

print(
    "Invalid Product Selling Prices:",
    (products["selling_price"] < 0).sum()
)


# 4. DATA TYPE STANDARDIZATION
customers["signup_date"] = pd.to_datetime(
    customers["signup_date"], errors="coerce"
)

orders["order_date"] = pd.to_datetime(
    orders["order_date"], errors="coerce"
)

returns["return_date"] = pd.to_datetime(
    returns["return_date"], errors="coerce"
)


# 5. REMOVE EXACT DUPLICATE ROWS
orders = orders.drop_duplicates().copy()
returns = returns.drop_duplicates().copy()


# 6. STANDARDIZE ORDER STATUS
orders["order_status"] = (
    orders["order_status"]
    .astype("string")
    .str.strip()
    .str.title()
)


# 7. VALIDATE ORDER QUANTITY
orders["quantity_issue"] = (
    orders["quantity"]
    .gt(0)
    .map({True: "Valid", False: "Invalid"})
)


# 8. VALIDATE DISCOUNT PERCENTAGE
orders["discount_issue"] = (
    orders["discount_pct"]
    .between(0, 1)
    .map({True: "Valid", False: "Invalid"})
)


# 9. EXPORT CLEANED DATASETS
customers.to_csv("customers1.csv", index=False)
orders.to_csv("orders1.csv", index=False)
products.to_csv("product1.csv", index=False)
returns.to_csv("returns1.csv", index=False)


# 10. FINAL CLEANING SUMMARY
print("\n========== CLEANING COMPLETED ==========")

for name, df in {
    "Customers": customers,
    "Orders": orders,
    "Products": products,
    "Returns": returns
}.items():
    print(f"{name}: {df.shape[0]} rows, {df.shape[1]} columns")

print("\nAll cleaned datasets exported successfully.")
