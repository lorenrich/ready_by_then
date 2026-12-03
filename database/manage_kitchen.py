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
        SELECT name, l.kitchen_location, l.store_location, l.preferred_store
        FROM (
            SELECT DISTINCT LOWER(TRIM(ingredient_name)) AS name 
            FROM recipe_ingredients
            UNION
            SELECT LOWER(TRIM(item_name)) FROM food_and_drinks
        ) n
        LEFT JOIN item_locations l ON l.item_name = n.name
        ORDER BY name;
        """, conn)
    
    df = df.fillna('')
    
    return df


def get_inventory_tuples(conn):
    df = get_inventory(conn=conn)

    inventory_list = list(df.itertuples(index=False, name=None))

    return inventory_list


def export_inventory(df):
    df = pd.DataFrame(data=df)
    return df.to_csv().encode("utf-8")


def import_inventory(conn, file):
    df = pd.read_csv(file)

    df = df.rename(columns={'name': "item_name"})

    df = df.dropna()

    df = df.fillna('')

    df = df.drop(columns=['Unnamed: 0'])

    # Get the column names from the SQL table
    cursor = conn.cursor()

    cursor.execute("""PRAGMA table_info(item_locations);""")

    cols_info = cursor.fetchall()
    
    required_cols = [col for col in cols_info]

    for col in required_cols:
        if col not in df.columns:
            result = "One or more of the required columns was not found in "\
                "the file.  Start with a fresh export."
    else:
        return df


def save_inventory_changes(conn, df):
    cursor = conn.cursor()

    results = list(df.itertuples(index=False, name=None))

    cursor.executemany("""
    INSERT INTO item_locations (item_name, 
                                kitchen_location, 
                                store_location,
                                preferred_store)
    VALUES (?, ?, ?, ?)
    ON CONFLICT(item_name) DO UPDATE SET
        kitchen_location = excluded.kitchen_location,
        store_location = excluded.store_location,
        preferred_store = excluded.preferred_store;
    """, 
    results)
    conn.commit()

