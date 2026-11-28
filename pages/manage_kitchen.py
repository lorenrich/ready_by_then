# Import
import sys
import os

# Walk up path to root directory
sys.path.insert(0, 
                os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

# Continue import statements after locating root
import streamlit as st
import pandas as pd
from database.database import get_connection
from database.food_and_drink import get_items_for_display
from database.manage_kitchen import get_inventory
from styles.page_config import (PAGES, 
                                setup_page_defaults, 
                                create_button, 
                                create_page_header,
                                create_no_records_container,
                                fill_no_records_container,
                                render_list)

# Connect to database
conn = get_connection()

# Read in dataframe
df = get_items_for_display(conn=conn)

# Set up page
setup_page_defaults()

# Page header
st.html(create_page_header('kitchen_page_header', '#DCE8EF'))

header_container = st.container(key='kitchen_page_header')

with header_container:
     icon_calendar = ''
     st.write(':material/chef_hat: Kitchen')

# The default section/page for the kitchen is recipes
button_container = st.container(horizontal=True)
with button_container:
    if create_button(name='recipes_secondary'):
         st.switch_page(PAGES['recipes'])

    if create_button(name='food_and_drink_secondary'):
         st.switch_page(PAGES['food_and_drink'])

    if create_button(name='menus_secondary'):
         st.switch_page(PAGES['menus'])

    if create_button(name='manage_kitchen'):
        st.switch_page(PAGES['manage_kitchen'])

# No inventory
if df.empty:

    st.html(create_no_records_container('no_inventory'))
    blank_container = st.container(height=250, 
                                   key='no_inventory', 
                                   horizontal_alignment='center')

    fill_no_records_container(container=blank_container,
                            icon_name='food_and_drink',
                            header_val='There are no items in your inventory',
                            caption_val="Add a food or drink item or a new "\
                                "recipe to manage where it lives in your "\
                                    "kitchen",
                            button_name='add_food_and_drink',
                            page_redirect='create_food_and_drink') 

# List inventory    
else:
    df = get_inventory(conn=conn)
    st.write(df)

    def export_inventory(df):
        df = pd.DataFrame(data=df)
        return df.to_csv().encode("utf-8")


    st.download_button(
         label='Export inventory',
         data=export_inventory(df),
         file_name='kitchen_inventory.csv',
         mime='text/csv',
         icon=":material/download:")
    
