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
from database.manage_kitchen import (get_inventory, 
                                     export_inventory,
                                     import_inventory,
                                     save_inventory_changes)
from styles.page_config import (PAGES, 
                                setup_page_defaults, 
                                create_button, 
                                create_page_header,
                                create_no_records_container,
                                fill_no_records_container,
                                create_subheader,
                                render_list)

# Connect to database
conn = get_connection()

# Read in dataframe
df = get_inventory(conn=conn)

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

# If data exists, add export and import section
else:
    
    with st.container(key='info_card_import_export'):
     with st.expander(label="Instructions"):
          st.write("Data can be exported and modified in Excel.  The same "\
                   "exported data file can be re-uploaded to update "\
                    "the table.  You cannot update the table with blank rows.")


     uploaded_file = st.file_uploader(
          label="Upload data changes",
          accept_multiple_files=False,
          type='csv',
          width=400)
     
     if uploaded_file is not None:
          # Show data preview
          with st.container(key='info_card_upload'):
               create_subheader(text='Preview', align='left')
               result = import_inventory(conn=conn, file=uploaded_file)
               st.write(result)

               # Save changes
               if create_button(name='save_changes'):
                    save_inventory_changes(conn=conn, df=result)
                    st.toast("Changes saved successfully!")
                    st.write("Changes saved successfully!")
                    st.rerun()
              
    with st.container(key="info_card_inventory"):
         create_subheader(text='Kitchen Inventory', align='left')
         st.write(df)

         st.download_button(
             label='Export',
             data=export_inventory(df),
             file_name='kitchen_inventory.csv',
             mime='text/csv',
             icon=":material/download:"
             )



    
    
