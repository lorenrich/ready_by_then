'''
Data work for managing kitchen inventory
'''
import pandas as pd
from database.database import get_connection


# Connect to database
conn = get_connection()


def get_inventory(conn):
    df = pd.read_sql_query(
        """
        SELECT name, l.kitchen_location, l.store_location
        FROM (
            SELECT DISTINCT LOWER(TRIM(ingredient_name)) AS name 
            FROM recipe_ingredients
            UNION
            SELECT LOWER(TRIM(item_name)) FROM food_and_drinks
        ) n
        LEFT JOIN item_locations l ON l.item_name = n.name
        ORDER BY name;
        """, conn)
    return df



