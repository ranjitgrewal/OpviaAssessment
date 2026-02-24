import json
from playwright.sync_api import sync_playwright
from bs4 import BeautifulSoup
import csv
import re as reg


"This function scrapes the urls for used construction equipment data from Machinio, processes it, and  saves the raw data in a csv file ."
def scrape_machinio():
    results = []
    base_url = "https://www.machinio.com/construction?conditions%5B%5D=used&currency=INR&sortby=price_asc"
    page_num = 1
    with sync_playwright() as p:
        browser = p.chromium.launch(
            headless=False,
            args=["--disable-blink-features=AutomationControlled"]
        )

        page = browser.new_page(
            user_agent="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120"
        )
        while page_num <= 50:  #the max pages on this website is 50, so we can set a limit to avoid infinite loop
            if page_num==1:        
                url = base_url
            else:
                url ="https://www.machinio.com/construction?conditions%5B%5D=used&currency=INR&page={}&sortby=price_asc".format(page_num)   
            print(f"Scraping page {url}")
            page.goto(url, wait_until="domcontentloaded", timeout=30000)
            page.wait_for_timeout(5000)
            soup = BeautifulSoup(page.content(), "lxml")
            items = soup.select("ul[class='offer-listing__list'] li")
            if not items:
                break  # no more pages

            for item in items:
                prod_name = item.find("h4")
                price = item.find("div", class_="c-listing-card__price")
                location = item.find("div", class_="c-card__text-light c-listing-card__location")
                with open("data.csv", "a", newline="", encoding="utf-8") as f:
                        writer = csv.writer(f)                        
                        if "Click to Request Price" not in item.get_text(strip=True):  # only write non-empty items
                            if prod_name and price and location:
                                writer.writerow(["URL", url])
                                writer.writerow(["TIMESTAMP", page.evaluate("() => new Date().toISOString()")])
                                writer.writerow(["PRODUCT", prod_name.get_text(strip=True)] if prod_name else ["PRODUCT", "N/A"])
                                writer.writerow(["PRICE", price.get_text(strip=True)] if price else ["PRICE", "N/A"])
                                writer.writerow(["LOCATION", location.get_text(strip=True)] if location else ["LOCATION", "N/A"])
                                results.append(item.get_text(strip=True))
            page_num += 1
        browser.close()
    return results

# The function reads the raw data from the csv file, processes it to extract the required information, and returns a list of dictionaries. It also handles cases where some information might be missing or not in the expected format."
def data_to_dict_to_output(file_name):
    list_of_dicts = []
    with open(file_name, "r", encoding="utf-8") as f:
        reader = csv.reader(f)
        data_dict = {}
        for row in reader:
            if "PRODUCT" in row:
                if row[1].startswith("||"):
                    row[1] = row[1].replace("||", "", 1)  # Remove leading "||"
                parts = reg.split(r"\s+|\|\|", row[1])  # assuming product name is in the second column (index 1)
                if parts[0].isnumeric() and int(parts[0]) > 1900 and int(parts[0]) < 2100:  # simple check to see if the first part is a year
                    data_dict["year"] = parts[0]  # using first part as year if it's numeric
                    prod = " ".join(parts[1:]) if len(parts) > 1 else ""
                    data_dict["product"] = prod.strip() if prod else None  # using remaining parts as model, if any

            elif "PRICE" in row:  # skip empty rows
                data_dict["price_INR"] = row[1].split("₹")[1].strip() if len(row) > 1 else None  # assuming price is in the second column (index 1)
            elif "LOCATION" in row:
                    data_dict["location"] = row[1] if len(row) > 1 else None  # assuming location is in the second column (index 1)
            elif "URL" in row:
                data_dict["url"] = row[1] if len(row) > 1 else None  # assuming url is in the second column (index 1)
            else:
                if "TIMESTAMP" in row:
                    data_dict["timestamp"] = row[1] if len(row) > 1 else None  # assuming timestamp is in the second column (index 1)
            data_dict["category"] = "construction"  # adding category key with value "construction"
            required = ["year", "product", "price_INR", "location", "url","category",]  # define required keys
            if all(k in data_dict for k in required):
                list_of_dicts.append(data_dict.copy())  # append a copy of the dictionary to the list
                data_dict = {}
    return list_of_dicts    
if __name__ == "__main__":           
    results=(scrape_machinio())
    list_of_dicts= data_to_dict_to_output("data.csv" )
    #write the list of dictionaries to a json file
    with open("raw_data.json", "w", encoding="utf-8") as f:
        json.dump(list_of_dicts, f, indent=2)
        
