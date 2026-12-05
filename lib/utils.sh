SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")")"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
DATABASE="$PARENT_DIR/data/db.csv"

search_menu()
{
    clear
    echo "Search Addressbook"
    echo "------------------"
}

display_query()
{
    awk -F: '{
        print "Name  : " $1
        print "Phone : " $2
        print "Email : " $3
        print ""
    }'
}

search()
{
    search_menu
    while read -rp "Enter search query (leave empty to cancel): " QUERY
    do
        if [ -z "$QUERY" ]; then
            return
        elif grep -iq "$QUERY" "$DATABASE"; then
            search_menu
            echo "Found matching records with '$QUERY':"
            echo
            grep -i "$QUERY" "$DATABASE" | display_query
        else
            search_menu
            echo "No matching records found for '$QUERY'."
            echo
        fi
    done
}

remove_edit_menu()
{
    clear
    echo "Remove/Edit Existing Record"
    echo "---------------------------"
}

remove_edit_options()
{
    echo "Options:"
    echo "1. Remove"
    echo "2. Edit"
    echo "3. Cancel"
    echo
    read -rp "Select an option (1-3): " OPTION
    case $OPTION in
        1)
            read -rp "Are you sure you want to remove this record? (y/n): " CONFIRM
            case $CONFIRM in
                y)
                    grep -iv "$RECORD" "$DATABASE" > temp.csv && mv temp.csv "$DATABASE"
                    remove_edit_menu
                    echo "Record removed successfully."
                    echo
                    ;;
                n)
                    return 1
                    ;;
                *)
                    remove_edit_menu
                    echo "Invalid option. Please select y/n."
                    echo
                    ;;
            esac
            ;;
        2)
            read -rp "Enter new name (leave empty to keep current): " NEW_NAME
            read -rp "Enter new phone number (leave empty to keep current): " NEW_PHONE
            read -rp "Enter new email (leave empty to keep current): " NEW_EMAIL
            NEW_RECORD="${NEW_NAME:-$NAME}:${NEW_PHONE:-$PHONE}:${NEW_EMAIL:-$EMAIL}"
            grep -iv "$RECORD" "$DATABASE" > temp.csv && mv temp.csv "$DATABASE"
            echo "$NEW_RECORD" >> "$DATABASE"
            remove_edit_menu
            echo "Record updated successfully."
            echo
            ;;
        3)
            return 1
            ;;
        *)
            remove_edit_menu
            echo "Invalid option. Please select 1, 2, or 3."
            echo
            ;;
    esac
}

remove_edit()
{
    remove_edit_menu
    while read -rp "Enter search query to find record to remove/edit (leave empty to cancel): " QUERY
    do
        if [ -z "$QUERY" ]; then
            return
        elif grep -iq "$QUERY" "$DATABASE"; then
            remove_edit_menu
            echo "Found matching records with '$QUERY':"
            echo
            mapfile -t MATCHES < <(grep -iF -- "$QUERY" "$DATABASE")

            for i in "${!MATCHES[@]}"
            do
                IFS=: read -r NAME PHONE EMAIL <<< "${MATCHES[$i]}"
                printf '%d) %s | %s | %s\n' "$((i + 1))" "$NAME" "$PHONE" "$EMAIL"
            done

            echo
            while read -rp "Select a record number to remove/edit (leave empty to cancel): " CHOICE
            do
                if [[ -z "$CHOICE" ]]; then
                    return
                elif [[ "$CHOICE" =~ ^[1-9][0-9]*$ ]] && (( CHOICE <= ${#MATCHES[@]} )); then
                    RECORD="${MATCHES[$((CHOICE - 1))]}"
                    break
                else
                    echo "Invalid selection."
                    echo
                fi
            done

            if [ -z "$RECORD" ]; then
                return
            else grep -iq "$RECORD" "$DATABASE"
                remove_edit_menu
                IFS=: read -r NAME PHONE EMAIL <<< "$RECORD"
                while echo "Selected record: $NAME | $PHONE | $EMAIL"
                do
                    echo
                    if ! remove_edit_options; then
                        return
                    fi
                done
            fi
        else
            remove_edit_menu
            echo "No matching records found for '$QUERY'."
            echo
        fi
    done
}

add_menu()
{
    clear
    echo "Add New Record"
    echo "--------------"
}

add()
{
    add_menu
    while :
    do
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
        elif grep -iq "$NAME:$PHONE:$EMAIL" "$DATABASE"; then
            add_menu
            echo "Record already exists:"
            echo
            while grep -i "$NAME:$PHONE:$EMAIL" "$DATABASE" | display_query
            read -rp "Do you want to edit the existing record instead? (y/n): " CONFIRM
            do
                case $CONFIRM in
                    y)
                        remove_edit_menu
                        while :
                        do
                            echo "Selected record: $NAME | $PHONE | $EMAIL"
                            echo
                            if ! remove_edit_options; then
                                return
                            fi
                        done
                        ;;
                    n)
                        return
                        ;;
                    *)
                        remove_edit_menu
                        echo "Invalid option. Please select y/n."
                        echo
                        ;;
                esac
            done
        else
            add_menu
            echo "$NAME:$PHONE:$EMAIL" >> "$DATABASE"
            echo "Record added successfully."
            echo
        fi
    done
}