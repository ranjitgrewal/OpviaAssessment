from fastapi import FastAPI, Query
from fastapi.staticfiles import StaticFiles
from typing import Optional
import json

app = FastAPI()

# Serve frontend
app.mount("/ui", StaticFiles(directory="static", html=True), name="static")

@app.get("/app/query")
def run_query(
    category: Optional[str] = None,
    country: Optional[str] = None,
    min_price: Optional[float] = Query(None, ge=0)
):
    print(f"Received query with category={category}, country={country}, min_price={min_price}")
    # TEMP MOCK DATA from raw_data.son  (replace with Snowflake)
    with open(".././scraper/raw_data.json", "r", encoding="utf-8") as f:
        data = json.load(f)
        print(type(data))  # dict or list
    # Apply filters
    results = [
        row for row in data
        if (not category or row["category"] == category)
        and (not country or row["location"] == country)
        and (not country or row["timestamp"] == country)
        and (not country or row["location"] == country)
        and (min_price is None or int(row["price_INR"]) >= min_price)
    ]
    return {"data": results[:20]}
