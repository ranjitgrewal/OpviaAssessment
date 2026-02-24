
1. Dataset Source

URL:
https://www.machinio.com/construction?conditions%5B%5D=used&currency=INR&sortby=price_asc

2. How to Run the Scraper

Navigate to the scraper directory:

cd scraper


(Recommended) Create a virtual environment if you don’t already have one:

python -m venv myenv


Activate the virtual environment:

Windows (Command Prompt):

.\myenv\Scripts\activate


macOS / Linux (Bash):

source myenv/bin/activate


Install required dependencies:

pip install -r requirements.txt


Run the scraper to collect data and save it to raw_data.json:

python scrape.py

3. How to Create and Load Snowflake Tables-need Snowflake account setup and basic understanding

The following SQL files are  provided here:

sql/01_create_tables.sql → Creates Snowflake tables

sql/02_load_data.sql → Loads scraped data into tables

Execute these files using the Snowflake CLI or Snowflake UI.

4. How to Run dbt Models

Navigate to the dbt project directory:

cd dbt_project


Run all dbt models:

dbt run

5. How to Run the Frontend Application

Navigate to the app directory:

cd app


Start the FastAPI app on port 8001:

uvicorn app:app --reload --port 8001


Open your browser and go to:

http://localhost:8001/ui/