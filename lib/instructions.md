We're going to create the following.
1- Home Screen:
    a. App Bar with search with Drawer(Procedures, Settings).
    b. in the body we will have a (dropdown_search) that will search in a list of model<Meter>
    c. When the user search for a Meter the data will fill the body.
        I. "رقم العداد" , Meter number in a row
        II. "اسم المشترك", Meter Name
        III. "العنوان"
        IV. "القراءة", Reading
        V. a table with 2 columns.
            1- "رقم العداد"
            2- "الإجراء"
        VI. Save button
        the ability to add a new row to the table.
        the ability to delete a row from the table.
        the ability to edit a row from the table.
        the ability to edit all fields in this form and save it to the database.
    (Meter table {id, meter_number, meter_name, address, reading})
    (MeterProcedure table {id, meter_id, procedure_id})

2- Procedures Page:
    a. a list of current procedures with the ability to edit or delete them.
    b. a button to add a new procedure.
    (Procedures table {id, procedure})

* Use Sqflite for database or hive as you see fit.
* Use Bloc for state management.
* Use go_router for navigation.
* Light Theme and dark theme.
* Main language for the app is Arabic.
  