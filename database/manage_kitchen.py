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


def export_inventory(df):
    df = pd.DataFrame(data=df)
    return df.to_csv().encode("utf-8")


def import_inventory(file):
    df = pd.read_csv(file)
    df = df.fillna('')
    #result = list(df.itertuples(index=False, name=None))
    return df


def save_inventory_changes(df):
    conn.execute("""
    INSERT INTO item_locations (item_name, kitchen_location, store_location)
    VALUES (?, ?, ?)
    ON CONFLICT(item_name) DO UPDATE SET
        kitchen_location = excluded.kitchen_location,
        store_location = excluded.store_location;
    """)
    conn.commit()

