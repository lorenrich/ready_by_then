'''
Prep work to build schedule and shopping list
'''
import math
import pandas as pd
from datetime import date
from io import BytesIO
import xlsxwriter
from xlsxwriter.utility import xl_col_to_name
from collections import defaultdict, Counter, OrderedDict
from datetime import datetime, timedelta
from database.database import to_minutes
from database.events import get_selected_event
from database.manage_kitchen import get_inventory_tuples
from database.menus import get_event_menus, get_menu_batches
from database.recipes import (PREP_LABELS, 
                              get_selected_recipe_ingredients, 
                              get_selected_recipe)
from database.food_and_drink import get_selected_menu_items_for_edit


def build_schedule_and_shopping_prep(conn, event_id):
    # Calculate number of guests including kids
    selected_event = get_selected_event(conn=conn, event_id=event_id)

    guest_count = int(selected_event['num_adults']) + \
        int(selected_event['num_kids'])

    # Pull event data
    event_menus = get_event_menus(conn=conn, event_id=event_id)

    menus = [x[0] for x in event_menus]

    # Pull recipes and batches
    menu_recipes = []
    for menu_id, name, _status in event_menus:
        for recipe_id, batches in get_menu_batches(conn=conn, menu_id=menu_id):
            menu_recipes.append((recipe_id, batches or 1.0))

    return guest_count, menu_recipes, menus


def build_shopping_list(conn, menu_recipes, guest_count, menus):

    unchecked = [x[0] for x in menu_recipes]
    batch_multiplier = [x[1] for x in menu_recipes]

    shopping_list = []
    checked_recipes = []

    # Recursively check for recipe components and ingredients
    def find_nested_components(unchecked, 
                               checked, 
                               batch_multiplier, 
                               shopping_list):
        # Base case
        if unchecked == []:
            return unchecked, checked, batch_multiplier, shopping_list

        # Build recipe ingredients
        recipe_ingredients = \
            get_selected_recipe_ingredients(conn=conn, 
                                            recipe_id=unchecked[0])

        checked.append(unchecked[0])

        for ingredient in recipe_ingredients:

            if ingredient[2] == 'Recipe':
                unchecked.append(ingredient[6])
                batch_multiplier.append(batch_multiplier[0])

            elif ingredient[2] == 'Ingredient':
                amount = ingredient[3]
                event_amount = amount * batch_multiplier[0] \
                    if amount is not None else 1
                shopping_list.append((ingredient[0], 
                                      event_amount, 
                                      ingredient[4]))

        del unchecked[0]
        del batch_multiplier[0]
        return find_nested_components(unchecked, 
                                      checked, 
                                      batch_multiplier, 
                                      shopping_list)


    # Build shopping list of recipe ingredients
    unchecked, checked, batch_multiplier, shopping_list = \
        find_nested_components(
            unchecked=unchecked,
            checked=checked_recipes,
            batch_multiplier=batch_multiplier,
            shopping_list=shopping_list)


    # Pull additional food and drink items from menu
    for menu in menus:
        menu_items = get_selected_menu_items_for_edit(conn=conn, menu_id=menu)

        # Scale with guest count
        for item in menu_items:
            if item[4] == 1:
                item_amount = item[2] * guest_count
            else:
                item_amount = item[2]
            shopping_list.append((item[0], item_amount, item[3]))


    # Convert shopping list to mutable list
    editable_shopping_list = [list(t) for t in shopping_list]

    # Clean up list
    for item in editable_shopping_list:
        if item[2] is not None:
            item[2] = item[2].strip().lower()
        item[0] = item[0].strip().lower()


    # Normalize amounts by converting US customary units to teaspoons
    TO_TSP = {"cup(s)": 48, "tbsp": 3, "tsp": 1}

    totals = {}
    no_amount = set()

    for name, amount, unit in editable_shopping_list:
        key_name = name.strip().lower()
        if amount is None:
            no_amount.add(key_name)
            continue
        factor = TO_TSP.get(unit or "")
        if factor:
            key = (key_name, "tsp")
            amount = amount * factor
        else:
            key = (key_name, unit)
        totals[key] = totals.get(key, 0) + amount


    # Summarize as top-most unit
    def round_to(value, step):
        return math.floor(value / step + 0.5) * step

    def tsp_to_display(total_tsp):
        if total_tsp >= 12:
            cups = round_to(total_tsp / 48, 0.125)
            return f"{cups:g} {'cup' if cups <= 1 else 'cups'}"
        if total_tsp >= 3:
            tbsp = round_to(total_tsp / 3, 0.5)
            return f"{tbsp:g} Tbsp"
        tsp = max(round_to(total_tsp, 0.25), 0.25)
        return f"{tsp:g} tsp"

    amounts_shopping_list = []
    for (name, unit), amount in totals.items():
        if unit == 'tsp':
            quantity = tsp_to_display(amount)
        else:
            quantity = f"{amount:g} {unit or ''}".strip()

        amounts_shopping_list.append([name, quantity])

    # Get the list of tuples of kitchen inventory
    inventory = get_inventory_tuples(conn=conn)

    def merge_with_dict(shopping_list, inventory_list, key_index=0):
        inventory_dict = {b[key_index]: b for b in inventory_list}

        # Combine the inventory data with existing shopping list
        result = []
        for a in shopping_list:
            a_key = a[key_index]
            if a_key in inventory_dict:
                merged_tuple = tuple(a) + inventory_dict[a_key][1:]
            else:
                # Retain shopping list items not found in inventory and keep 
                # the size of the full tuple
                merged_tuple = tuple(a) + (None,) * \
                    (len(next(iter(inventory_dict.values()))) - 1)
            result.append(merged_tuple)
        return result

    # Summarize shopping list where there are multiple entries
    def combine_like_entries(shopping_list):
        groups = OrderedDict()

        for i in shopping_list:
            key, val, *rest = i
            if key in groups:
                prev_key, prev_val, *prev_rest = groups[key]
                groups[key] = (key, f'{prev_val} plus {val}', *prev_rest)
            else:
                groups[key] = i

        result = list(groups.values())

        return result
    
    
    final_shopping_list = merge_with_dict(amounts_shopping_list,
                                          inventory,
                                          key_index=0)

    final_shopping_list = combine_like_entries(final_shopping_list)


    # Alphabetize the shopping list
    final_shopping_list.sort()

    return final_shopping_list, checked


def build_schedule(conn, menu_recipes, menus):

    unchecked = [x[0] for x in menu_recipes]
    checked = []

    # Recursively check for recipe components and add to unchecked recipes
    def find_nested_components_only(unchecked, checked):
        # Base case
        if unchecked == []:
            return unchecked, checked

        # Build recipe ingredients
        recipe_ingredients = \
            get_selected_recipe_ingredients(conn=conn, 
                                            recipe_id=unchecked[0])

        checked.append(unchecked[0])

        for ingredient in recipe_ingredients:

            if ingredient[2] == 'Recipe':
                unchecked.append(ingredient[6])

        del unchecked[0]
        return find_nested_components_only(unchecked, checked)


    # Build list of recipes
    unchecked, checked = find_nested_components_only(unchecked=unchecked, 
                                                     checked=checked)

    # Deduplicate list of recipes, preserving the original checked list
    checked_dict = dict.fromkeys(checked)

    # Get and keep the earliest prep_timing of a recipe
    component_floor = {}
    for parent_id in checked_dict:
        for row in get_selected_recipe_ingredients(conn=conn,
                                                    recipe_id=parent_id):
            if row[2] == 'Recipe' and row[5] is not None:
                comp_id = row[6]
                component_floor[comp_id] = max(component_floor.get(comp_id, 0), 
                                               row[5])

    # Set up dictionary of lists for groups
    groups = defaultdict(lambda: defaultdict(list))

    # Loop through recipes and group
    for recipe_id in checked_dict:

        # Get ingredients
        ingredients = get_selected_recipe_ingredients(conn=conn, 
                                                      recipe_id=recipe_id)

        # Group the tuples by prep_timing
        for i in ingredients:
            if i[2] != 'Ingredient':
                continue
            timing = i[5] if i[5] is not None else 1
            timing = max(timing, component_floor.get(recipe_id, 0))
            groups[recipe_id][timing].append(i)

  
    # Calculate time of prep time start
    day_of = {}    

    # Build labels
    schedule = defaultdict(list)

    for recipe_id, buckets in groups.items():
        name = get_selected_recipe(conn=conn, 
                                   recipe_id=recipe_id)["recipe_name"]

        if 1 in buckets:
            day_of[recipe_id] = (len(buckets) == 1)

        if len(buckets) == 1:
            timing = next(iter(buckets))
            schedule[timing].append({"row_key": f"{recipe_id}_{timing}", 
                                     "label": name})

        else:
            all_rows = [r for rows in groups[recipe_id].values() for r in rows]
            section_total = Counter(r[1] for r in all_rows)

            for timing, rows in buckets.items():
                bucket_count = Counter(r[1] for r in rows)
                parts = []
                for section in bucket_count:
                    if section is not None and \
                        bucket_count[section] == section_total[section]:
                        parts.append(section)
                    else:
                        parts.extend(r[0] for r in rows if r[1] == section)
                label = f"{name} ({', '.join(parts)})"
                schedule[timing].append({"row_key": f"{recipe_id}_{timing}", 
                                         "label": label})

    # Add in menu_items
    day_of_items = 0

    for menu in menus:
        menu_items = get_selected_menu_items_for_edit(conn=conn, menu_id=menu)

        for item in menu_items:
            timing = item[5] if item[5] is not None else 1
            schedule[timing].append({
                "row_key": f"item_{menu}_{item[6]}_{timing}", 
                "label": item[0]
                })

            if timing == 1:
                day_of_items += 1

    rows = []
    for t in sorted(schedule, reverse=True):
        for entry in sorted(schedule[t], key=lambda e: e["label"].lower()):
            rows.append({
                "When": PREP_LABELS[t], 
                "Task": entry["label"], 
                "row_key": entry["row_key"]
                })

    return rows, checked, day_of, day_of_items


def estimate_day_of_start(conn, event_id, day_of, day_of_items):
    # Skip the work if there is nothing to process
    if not day_of and day_of_items == 0:
        return None

    selected_event = get_selected_event(conn=conn, 
                                        event_id=event_id)
    
    assumptions = []
    prep_total, preheat_max, cook_max = 0, 0, 0
    split_recipes = []


    for recipe_id, whole in day_of.items():
        recipe = get_selected_recipe(conn=conn, recipe_id=recipe_id)
        preheat_max = max(preheat_max, recipe["recipe_preheat_time"] or 0)
        cook_max = max(cook_max, recipe["recipe_cook_time"] or 0)

        if whole:
            prep = recipe['recipe_prep_time'] or 0
            if prep == 0:
                prep = 10  # Assumes ten minutes per recipe when data is missing
                assumptions.append(f"No prep time for {recipe['recipe_name']},"\
                                   " so 10 minutes was assumed.")
            prep_total += prep
        else:
            split_recipes.append(recipe['recipe_name'])

    prep_total += 5 * day_of_items  # Assumes 5 minutes per food/drink item

    # Strip the date from text object
    event_day = datetime.strptime(selected_event["event_date"][:10], 
                                  "%Y-%m-%d").date()

    # If no serve time, default it to event start or None
    serve_text = selected_event['event_serving_time']
    if not serve_text:
        serve_text = selected_event['event_time']
        assumptions.append(\
            "Serving time not set, so the event start time was used.")
    if not serve_text:
        return None

    # Get the serve datetime object
    serve_dt = datetime.combine(event_day, 
                                datetime.strptime(serve_text[:5], 
                                                  "%H:%M").time())

    # Calculate the actual start datetime
    start_dt = serve_dt - timedelta(minutes=\
                                    to_minutes(prep_total) + \
                                    to_minutes(preheat_max) + \
                                    to_minutes(cook_max))

    # Round to 5-min mark
    start_dt -= timedelta(minutes=start_dt.minute % 5)

    return {
        "start": start_dt,
        "too_early": start_dt.date() < serve_dt.date(),
        "prep": prep_total,
        "preheat": preheat_max,
        "cook": cook_max,
        "split_recipes": split_recipes,
        "assumptions": assumptions
    }



def summarize_time_estimate(time_in_minutes):
    if time_in_minutes == 60:
        result = '1 hour'
    elif time_in_minutes > 60:
        hours = time_in_minutes // 60
        minutes = time_in_minutes % 60
        result = f"{hours} hours, {minutes} minutes"
    else:
        result = f"{time_in_minutes} minutes"
    return result






def get_table_range(df, start_row):
    """
    Get table range and add in starting row
    """
    start_row += 1  # 0-indexed
    df_max_row = df.shape[0] + start_row
    df_max_col = df.shape[1] - 1

    df_table_range = \
        f"$A${start_row}:${xl_col_to_name(df_max_col)}${df_max_row}"

    return df_table_range, df_max_col


def get_column_headers(df):
    """
    When writing to Excel tables, columns headers will default to "Column1", 
    "Column2", etc.  This function will save the headers to pass to Excel 
    when the table is written
    """
    df_headers = [{'header': a} for a in df.columns.tolist()]
    return df_headers



def export_file(conn,
                data,
                event_id,
                export_type):
    """
    Builds page headers, footers, color scheme, and event info for exported
    files
    """
    output = BytesIO()

    # Convert shopping list to dataframe
    df = pd.DataFrame.from_records(data,
                                   columns=[
                                       'Item', 
                                       'Amount',
                                       'Kitchen Location',
                                       'Store Location',
                                       'Preferred Store'
                                   ])

    df['Need to Purchase'] = 'Yes'

    # Create variables
    selected_event = get_selected_event(conn=conn, 
                                        event_id=event_id)

    event_name = selected_event['event_name']

    event_date = pd.to_datetime(selected_event['event_date'])
    event_date = event_date.strftime("%m/%d/%Y")

    event_time = pd.to_datetime(selected_event['event_time'])
    event_time = event_time.strftime('%I:%M %p')

    event_serve_time = pd.to_datetime(selected_event['event_serving_time'])
    event_serve_time = event_serve_time.strftime('%I:%M %p')
    
    today = date.today()

    # Set column merge ranges based on file being exported
    if export_type == 'Prep Schedule':
        start_row = 9
        header_col_end = 'B'
    else:
        start_row = 6
        header_col_end = 'F'

    # Write dataframe to workbook
    writer = pd.ExcelWriter(output, engine='xlsxwriter')
    df.to_excel(writer, sheet_name='Sheet1', startrow=start_row, index=False)

    # Format the workbook
    workbook = writer.book
    sheet = writer.sheets['Sheet1']

    # Set up formatting rules
    primary = '#527A9B'
    secondary = '#8FAFC4'
    tertiary = '#DCE8EF'
    accent = '#FFAD94'

    header_row1_format = workbook.add_format({'font_size': 16,
                                            'bg_color': tertiary})
    header_row2_format = workbook.add_format({'font_size': 24,
                                            'bg_color': tertiary})
    header_divider_format = workbook.add_format({'bg_color': accent})

    
    divider1_format = workbook.add_format({'bg_color': primary})
    divider2_format = workbook.add_format({'bg_color': secondary})
    divider3_format = workbook.add_format({'bg_color': tertiary})

    wrap_format = workbook.add_format({'text_wrap': True})

    small_text_format = workbook.add_format({'font_size': 9})

    # Create page headers
    sheet.merge_range(f'A1:{header_col_end}1', 
                      'Ready by Then', 
                      header_row1_format)

    sheet.merge_range(f'A2:{header_col_end}2', 
                      f"{event_name} {export_type}", 
                      header_row2_format)

    sheet.merge_range(f'A3:{header_col_end}3', "", header_divider_format)
    sheet.set_row(2, 6)

    sheet.write('A4', f'Event Start: {event_date} {event_time}')

    sheet.write('A5', f'Food Served: {event_serve_time}')

    # Config for data based on file being exported
    if export_type == 'Shopping List':

        shopping_table_range, max_table_col = \
            get_table_range(df, start_row=start_row)

        shopping_columns = get_column_headers(df)

        sheet.add_table(shopping_table_range,
                        {'autofilter': True,
                         'style': 'Table Style Light 9',
                         'columns': shopping_columns})

        # Customize the table colors
        for i in range(0, max_table_col + 1):
            col_letter = xlsxwriter.utility.xl_col_to_name(i)
            sheet.write(f'{col_letter}{start_row + 1}', 
                        f'{df.columns[i]}', 
                        divider1_format)

        sheet.autofit()
        sheet.freeze_panes(0, 6)

    # Configure page setup
    sheet.repeat_rows(0, 6)

    end_row = start_row + len(df)

    sheet.fit_to_pages(1, 0)

    sheet.set_print_scale(75)

    # Create page footer
    sheet.set_footer(f'&LGenerated {today} &CReady by Then &R&P of &N')

    # Save and close
    writer.close()

    return output.getvalue()
    


'''
def export_schedule(event_name, 
                    event_start_time, 
                    event_serve_time,
                    day_before_total_time,
                    day_of_total_time,
                    at_serving_total_time):
    today = date.today()

    sheet.write('B4', f'Food Served: {event_serve_time}')
    
    # Write Day Before content
    sheet.write('A6' 'Day Before')
    sheet.write('A7', f'Estimated total time: '\
                f'{summarize_time_estimate(day_before_total_time)}')
    sheet.merge_range('A8:B8', divider1_format)
    sheet.set_row(7, 6)

    # Write Day Of content
    sheet.write('')  # TODO Need to determine new start row
'''