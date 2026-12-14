# ASApp

ASApp (Addressbook in Shell script App) is a small, interactive address book written in Bash. 
It stores records in a local CSV-style text file and provides menus for searching,
adding, removing, and editing contacts.

## Features

- Search records by name, phone number, or email address
- Add a new contact
- Remove an existing contact
- Edit a contact's name, phone number, or email address
- Detect duplicate records before adding them
- Store contact data in a plain-text file

## Project structure

```text
ASApp/
├── bin/
│   └── app.sh       # Interactive application entry point
├── data/
│   └── db.csv       # Addressbook database
└── lib/
    └── utils.lib    # Menus and addressbook operations
```
## Notes

- The database is updated directly in `data/db.csv`.
- Search is case-insensitive and matches text in any field.
- The application uses temporary files when updating the database to reduce
  the risk of truncating the original file.
  
## To-do list

- Input validation for names, phone numbers, and email addresses
- Backup and restore workflow for `data/db.csv`
- Improve handling of malformed or empty database records
- Option to export contacts
- Automated tests for search, add, edit, and remove operations