# Import
import sys
import os

# Walk up path to root directory
sys.path.insert(0,
                 os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

# Continue import statements after locating root
import streamlit as st
import html
import pandas as pd
from datetime import date
from database.database import get_connection
from database.events import get_selected_event
from database.recipes import get_selected_recipe
from database.schedule_and_shopping import (build_schedule_and_shopping_prep, 
                                            build_shopping_list,
                                            export_file)
from styles.page_config import (PAGES,
                                setup_page_defaults,
                                create_page_header,
                                create_button,
                                render_list,
                                create_no_records_container,
                                fill_no_records_container,
                                badge)

# Create the connection to the database
conn = get_connection()

# Set up page
setup_page_defaults()

event_id = st.session_state.get('selected_event_id')
today = date.today()

# Call functions to build shopping list
selected_event = get_selected_event(conn=conn, 
                                    event_id=event_id)
guest_count, menu_recipes, menus = build_schedule_and_shopping_prep(conn, 
                                                                    event_id)
final_shopping_list, checked = build_shopping_list(conn, menu_recipes, 
                                                   guest_count, menus)


# Render data to the page
# Page header
st.html(create_page_header('events_page_header', '#DCE8EF'))

header_container = st.container(key='events_page_header')

with header_container:
     icon_calendar = ''
     st.write(':material/shopping_bag: Events')

title_col, action_col = st.columns([5, 3], vertical_alignment='center')
with title_col:
    title_col.markdown(
        f"""<h2 style='margin:0'>{
            html.escape(selected_event['event_name'])} 
            {badge(selected_event['event_status'])}</h2>""", 
        unsafe_allow_html=True,
        )

with action_col:
    button_container = st.container(horizontal=True)
    with button_container:
        if create_button('back_to_details'):
            st.switch_page(PAGES['event_details'])

        if menus:
            # Only show download button if there is a menu
            st.download_button(
                label='Export Shopping List',
                data=export_file(conn=conn,
                                 data=final_shopping_list,
                                 event_id=event_id,
                                 export_type='Shopping List'),
                file_name=f'{selected_event['event_name']} {today}.xlsx',
                mime="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                icon=":material/download:"
                )

            if create_button('manage_kitchen'):
                st.switch_page(PAGES['manage_kitchen'])

# Alert the user if there is no shopping list to build
if not menus:
    st.html(create_no_records_container('no_menu'))
    blank_container = st.container(height=250, 
                                   key='no_menu', 
                                   horizontal_alignment='center')

    fill_no_records_container(container=blank_container,
                              icon_name='menus',
                              header_val='Add a menu',
                              caption_val="Looks like you don't have any menu "\
                                "for your event.  Click below to get started",
                              button_name='add_menu_to_event',
                              page_redirect='event_menus')

else:
    with st.expander("Instructions"):
        st.write('The shopping list will compile all recipe ingredients, '\
                'food, and drinks for the menus tagges to your event.  You can '\
                'manage the locations of your items in your kitchen, where '\
                'you prefer to buy them, and where you find them in the store '\
                'in the "Manage Kitchen" section.'\
                '\n\nExport your list organized by your kitchen location for '\
                'faster checking of which items you already have in stock.'\
                '\n\nReupload your shopping list with what needs to be '\
                'purchased, and grab a new export organized by your store '\
                'locations for smoother shopping experience.')

    # If event has recipes or nested recipes which are incomplete, alert the user 
    # and guide them to fix it
    incomplete = {}

    for recipe_id in dict.fromkeys(checked):
        recipe = get_selected_recipe(conn=conn, recipe_id=recipe_id)
        if recipe is not None and recipe["recipe_status"] == "Incomplete":
            incomplete[recipe_id] = recipe["recipe_name"]


    if incomplete:
        rows = [{"Name": name, "Status": "Incomplete", "id": rid, "row_key": rid}
                for rid, name in incomplete.items()]

        columns = [
                ("Name", "Name", 5, "link"),
                ("Status", "Status", 2, "badge")
                ]
        
        def open_entry(row):
            st.session_state["selected_recipe_id"] = int(row["id"])
            st.switch_page(PAGES['edit_recipe'])

        render_list(rows=rows, 
                    columns=columns, 
                    id_field="row_key",
                    on_open=open_entry, 
                    prefix='incomplete_recipe',
                    title="Wait, you have incomplete recipes",
                    subtext="Click below to review. Recipes listed may be "\
                        "nested in other recipes (e.g. a dressing recipe "\
                            "nested in a salad recipe).")


    # Render shopping list
    rows = [{"Item": name.title(), 
             "Amount": quantity, 
             'Kitchen Location': kitchen_location.title(),
             'Store Location': store_location.title(),
             'Preferred Store': preferred_store.title(),
             "row_key": i}
            for i, (name, 
                    quantity,
                    kitchen_location,
                    store_location,
                    preferred_store) in enumerate(final_shopping_list)]

    columns = [
        ("Item", "Item", 2, "string"),
        ("Amount", "Amount", 1, "string"),
        ("Kitchen Location", "Kitchen Location", 1, "string"),
        ("Store Location", "Store Location", 1, "string"),
        ("Preferred Store", "Preferred Store", 1, "string")
        ]

    render_list(rows=rows, 
                columns=columns, 
                id_field="row_key",
                prefix='shopping',
                title='Shopping List')

