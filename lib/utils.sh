SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")")"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
DATABASE="$PARENT_DIR/data/db.csv"

main_menu()
{
    clear
    echo "ASApp — Addressbook in Shell App"
    echo "--------------------------------"
    echo "Options:"
    echo "1. Search"
    echo "2. Add"
    echo "3. Remove/Edit"
    echo 
    read -rp "Select an option (1-3): " OPTION
}

search()
{
    search_menu()
    {
        clear
        echo "Search Addressbook"
        echo "------------------"
    }

    search_menu
    while :
    do
        read -rp "Enter search query (leave empty to cancel): " QUERY
        if [ -z "$QUERY" ]; then
            return
        elif grep -iq "$QUERY" "$DATABASE"; then
            search_menu
            echo "Found matching records with '$QUERY':"
            grep -i "$QUERY" "$DATABASE"
            echo
        else
            search_menu
            echo "No matching records found for '$QUERY'."
            echo
        fi
    done
}

add()
{
    add_menu()
    {
        clear
        echo "Add New Record"
        echo "--------------"
    }
    
    add_menu
    while :
    do
        read -rp "Enter surname (leave empty to cancel): " SURNAME
        if [ -z "$SURNAME" ]; then
            clear
            return
        fi
        read -rp "Enter name (leave empty to cancel): " NAME
        if [ -z "$NAME" ]; then
            clear
            return
        fi
        read -rp "Enter phone number (leave empty to cancel): " PHONE
        if [ -z "$PHONE" ]; then
            clear
            return
        fi
        read -rp "Enter email (leave empty to cancel): " EMAIL
        if [ -z "$EMAIL" ]; then
            clear
            return
        elif grep -iq "$SURNAME,$NAME,$PHONE,$EMAIL" "$DATABASE"; then
            add_menu
            echo "Record already exists:"
            grep -i "$SURNAME,$NAME,$PHONE,$EMAIL" "$DATABASE"
            echo
        else
            add_menu
            echo "$SURNAME,$NAME,$PHONE,$EMAIL" >> "$DATABASE"
            echo "Record added successfully."
            echo
        fi
    done
}

remove_edit()
{
    remove_edit_menu()
    {
        clear
        echo "Remove/Edit Record"
        echo "------------------"
    }

    remove_edit_menu
    while :
    do
        read -rp "Enter search query to find record to remove/edit (leave empty to cancel): " QUERY
        if [ -z "$QUERY" ]; then
            return
        elif grep -iq "$QUERY" "$DATABASE"; then
            remove_edit_menu
            echo "Found matching records with '$QUERY':"
            grep -i "$QUERY" "$DATABASE"
            echo
            read -rp "Enter the exact record to remove/edit (leave empty to cancel): " RECORD
            if [ -z "$RECORD" ]; then
                clear
                return
            elif grep -iq "$RECORD" "$DATABASE"; then
                read -rp "Are you sure you want to remove this record? (y/n): " CONFIRM
                if [[ "$CONFIRM" =~ ^[y]$ ]]; then
                    grep -iv "$RECORD" "$DATABASE" > temp.csv && mv temp.csv "$DATABASE"
                    remove_edit_menu
                    echo "Record removed successfully."
                    echo
                else
                    remove_edit_menu
                    echo "Operation cancelled."
                    echo
                fi
            else
                remove_edit_menu
                echo "No matching record found for '$RECORD'."
                echo
            fi
        else
            remove_edit_menu
            echo "No matching records found for '$QUERY'."
            echo
        fi
    done
}