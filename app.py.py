import streamlit as st
import pandas as pd

st.set_page_config(
    page_title="olist E-commerce Dashboard",
    layout="wide"
)
st. title("olist E-commerce Analytics Dashboard")
st.header("Business Overview")
# Load all 9 cleaned datasets
customers = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_customers_dataset.csv"
)
geolocation = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_geolocation_dataset.csv"
)
orders = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_orders_dataset.csv"
)
order_items = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_order_items_dataset.csv"
)
payments = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_order_payments_dataset_.csv"
)
order_reviews = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_order_reviews_dataset.csv"
)

products = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_products_dataset.csv"
)
sellers = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\olist_sellers_dataset.csv"
)
category = pd.read_csv(
    r"C:\Users\poosh\OneDrive\Documents\project_1\product_category_name_translation_.csv"
)

st.success("All 9 datasets loaded successfully!")

# Dataset information
st.subheader("Dataset Overview")

dataset_info = pd.DataFrame({
    "Dataset": [
        "Customers", "Geolocation", "Orders",
        "Order Items", "Payments", "Reviews",
        "Products", "Sellers", "Category"
    ],
    "Rows": [
        len(customers), len(geolocation), len(orders),
        len(order_items), len(payments), len(order_reviews),
        len(products), len(sellers), len(category)
    ]
})

st.dataframe(dataset_info, use_container_width=True)

# Business Overview Metrics

st.subheader("Key Business Metrics")

total_customers = customers["customer_id"].nunique()
total_orders = orders["order_id"].nunique()
total_sellers = sellers["seller_id"].nunique()
total_products = products["product_id"].nunique()
total_revenue = payments["payment_value"].sum()

col1, col2, col3, col4, col5 = st.columns(5)

col1.metric("Total Customers", f"{total_customers:,}")
col2.metric("Total Orders", f"{total_orders:,}")
col3.metric("Total Sellers", f"{total_sellers:,}")
col4.metric("Total Products", f"{total_products:,}")
col5.metric("Total Revenue", f"R$ {total_revenue:,.2f}")

# Monthly Order Count

orders["order_purchase_timestamp"] = pd.to_datetime(
    orders["order_purchase_timestamp"]
)

monthly_orders = orders.groupby(
    orders["order_purchase_timestamp"].dt.to_period("M")
)["order_id"].nunique()

monthly_orders.index = monthly_orders.index.astype(str)

st.subheader("Monthly Orders")
st.bar_chart(monthly_orders)
st.header("Customer Analysis")

# Merge customer and order data
customer_orders = orders.merge(
    customers,
    on="customer_id",
    how="left"
)

# Customer order count
customer_order_count = customer_orders.groupby(
    "customer_unique_id"
)["order_id"].nunique()

# Repeat vs New Customers
repeat_customers = (customer_order_count > 1).sum()
new_customers = (customer_order_count == 1).sum()

col1, col2 = st.columns(2)

col1.metric("New Customers", f"{new_customers:,}")
col2.metric("Repeat Customers", f"{repeat_customers:,}")

# Customer Spending
customer_spending = orders.merge(
    customers,
    on="customer_id",
    how="left"
).merge(
    order_items,
    on="order_id",
    how="left"
)

spending = customer_spending.groupby(
    "customer_unique_id"
)["price"].sum().sort_values(ascending=False)

st.header("Seller & Product Analysis")

# Merge order items with sellers
seller_data = order_items.merge(
    sellers,
    on="seller_id",
    how="left"
)

# Top 10 Sellers by Revenue
seller_revenue = seller_data.groupby("seller_id")["price"].sum()
seller_revenue = seller_revenue.sort_values(ascending=False)

st.subheader("Top 10 Sellers by Revenue")
st.bar_chart(seller_revenue.head(10))

# Product Category Analysis
product_data = order_items.merge(
    products,
    on="product_id",
    how="left"
)

product_data = product_data.merge(
    category,
    on="product_category_name",
    how="left"
)

category_revenue = product_data.groupby(
    "product_category_name_english"
)["price"].sum().sort_values(ascending=False)

st.subheader("Top 10 Product Categories by Revenue")
st.bar_chart(category_revenue.head(10))

# Top Selling Products
product_sales = order_items.groupby(
    "product_id"
)["order_id"].nunique().sort_values(ascending=False)

st.subheader("Top 10 Selling Products")
st.bar_chart(product_sales.head(10))
st.header("Customer Analysis")

# Merge customers and orders
customer_data = orders.merge(
    customers,
    on="customer_id",
    how="left"
)

# Total unique customers
total_customers = customer_data["customer_unique_id"].nunique()

st.metric("Total Customers", f"{total_customers:,}")

# Customer Order Count
customer_order_count = customer_data.groupby(
    "customer_unique_id"
)["order_id"].nunique()
st.header("Seller & Product Analysis")

# Seller Revenue
seller_data = order_items.merge(
    sellers,
    on="seller_id",
    how="left"
)

seller_revenue = seller_data.groupby(
    "seller_id"
)["price"].sum().sort_values(ascending=False)

st.subheader("Top 10 Sellers by Revenue")
st.bar_chart(seller_revenue.head(10))

# Seller Order Count
seller_orders = order_items.groupby(
    "seller_id"
)["order_id"].nunique().sort_values(ascending=False)

st.subheader("Top 10 Sellers by Order Count")
st.bar_chart(seller_orders.head(10))

st.header("Delivery Analysis")

# Convert date columns
orders["order_purchase_timestamp"] = pd.to_datetime(
    orders["order_purchase_timestamp"],
    errors="coerce"
)

orders["order_delivered_customer_date"] = pd.to_datetime(
    orders["order_delivered_customer_date"],
    errors="coerce"
)

orders["order_estimated_delivery_date"] = pd.to_datetime(
    orders["order_estimated_delivery_date"],
    errors="coerce"
)
st.header("Customer Experience Analysis")

# 1. Review Score Distribution
st.subheader("Review Score Distribution")

review_counts = order_reviews["review_score"].value_counts().sort_index()

st.bar_chart(review_counts)

# 2. Average Review Score
average_rating = order_reviews["review_score"].mean()

st.metric("Average Customer Rating", f"{average_rating:.2f} / 5")

# 3. Reviews by Product Category
review_data = order_reviews.merge(
    orders[["order_id"]],
    on="order_id",
    how="left"
)

review_product = review_data.merge(
    order_items,
    on="order_id",
    how="left"
)

review_product = review_product.merge(
    products,
    on="product_id",
    how="left"
)

review_category = review_product.groupby(
    "product_category_name"
)["review_score"].mean().sort_values(ascending=False)
st.subheader("Delivery Delay vs Review Score")
delivery_review = pd.merge(
    orders[[
        "order_id",
        "order_delivered_customer_date",
        "order_estimated_delivery_date"
    ]],
    order_reviews[["order_id", "review_score"]],
    on="order_id",
    how="inner"
)

delivery_review["delivery_delay"] = (
    pd.to_datetime(delivery_review["order_delivered_customer_date"]) -
    pd.to_datetime(delivery_review["order_estimated_delivery_date"])
).dt.days

st.subheader("Average Review Score by Product Category")
st.subheader("delivery Delay vs Review Score")
st.scatter_chart(
    data= delivery_review,
    x="delivery_delay",
    y="review_score"
)

  