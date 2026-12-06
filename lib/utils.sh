# !/usr/bin/env bash

APP_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
PARENT_DIR="$(dirname -- "$APP_DIR")"
DATABASE="${DATABASE:-$PARENT_DIR/data/db.csv}"

clear_screen() {
    [[ -t 1 ]] || return 0

    if command -v clear >/dev/null 2>&1; then
        clear 2>/dev/null || printf '\033[2J\033[H'
    else
        printf '\033[2J\033[H'
    fi
}

require_database() {
    if [[ ! -f "$DATABASE" ]]; then
        printf 'Error: database not found: %s\n' "$DATABASE" >&2
        return 1
    fi
}

display_query() {
    awk -F: '{
        sub(/\r$/, "", $3)
        print "Name  : " $1
        print "Phone : " $2
        print "Email : " $3
        print ""
    }'
}

search_menu() {
    clear_screen
    printf 'Search Addressbook\n'
    printf '%s\n' "------------------"
}

search() {
    require_database || return 1

    search_menu
    while read -r -p "Enter search query (leave empty to cancel): " QUERY; do
        if [[ -z "$QUERY" ]]; then
            return 0
        elif grep -iqF -- "$QUERY" "$DATABASE"; then
            search_menu
            printf "Found matching records with '%s':\n\n" "$QUERY"
            grep -iF -- "$QUERY" "$DATABASE" | display_query
        else
            search_menu
            printf "No matching records found for '%s'.\n\n" "$QUERY"
        fi
    done
}

remove_edit_menu() {
    clear_screen
    printf 'Remove/Edit Existing Record\n'
    printf '%s\n' "---------------------------"
}

remove_record() {
    local record="$1"
    local temp_file

    require_database || return 1
    temp_file="$(mktemp "${DATABASE}.tmp.XXXXXX")" || return 1

    if ! awk -v record="$record" '
        sub(/\r$/, "", $0)
        $0 != record
    ' "$DATABASE" > "$temp_file"; then
        rm -f -- "$temp_file"
        return 1
    fi
    mv -f -- "$temp_file" "$DATABASE"
}

replace_record() {
    local old_record="$1"
    local new_record="$2"
    local temp_file
    local replaced=0

    require_database || return 1
    temp_file="$(mktemp "${DATABASE}.tmp.XXXXXX")" || return 1

    if ! awk -v old="$old_record" -v new="$new_record" '
        sub(/\r$/, "", $0)
        $0 == old && !replaced {
            print new
            replaced = 1
            next
        }
        { print }
        END { if (!replaced) exit 1 }
    ' "$DATABASE" > "$temp_file"; then
        rm -f -- "$temp_file"
        return 1
    fi
    mv -f -- "$temp_file" "$DATABASE"
}

remove_edit_options() {
    while :; do
        printf 'Selected record: %s | %s | %s\n\n' "$NAME" "$PHONE" "$EMAIL"
        printf 'Options:\n'
        printf '1. Remove\n2. Edit\n3. Cancel\n\n'
        if ! read -r -p "Select an option (1-3): " OPTION; then
            return 1
        fi

        case "$OPTION" in
            1)
                while read -r -p "Are you sure you want to remove this record? (y/n): " CONFIRM; do
                    case "${CONFIRM,,}" in
                        y)
                            remove_record "$RECORD" || return 1
                            remove_edit_menu
                            printf 'Record removed successfully.\n\n'
                            return 2
                            ;;
                        n)
                            return 0
                            ;;
                        *)
                            printf 'Invalid option. Please select y/n.\n\n'
                            ;;
                    esac
                done
                return 1
                ;;
            2)
                read -r -p "Enter new name (leave empty to keep current): " NEW_NAME || return 1
                read -r -p "Enter new phone number (leave empty to keep current): " NEW_PHONE || return 1
                read -r -p "Enter new email (leave empty to keep current): " NEW_EMAIL || return 1

                NEW_NAME="${NEW_NAME:-$NAME}"
                NEW_PHONE="${NEW_PHONE:-$PHONE}"
                NEW_EMAIL="${NEW_EMAIL:-$EMAIL}"
                if [[ "$NEW_NAME" == *:* || "$NEW_PHONE" == *:* || "$NEW_EMAIL" == *:* ]]; then
                    remove_edit_menu
                    printf 'Invalid record: fields cannot contain ":".\n\n' >&2
                    return 1
                fi

                NEW_RECORD="$NEW_NAME:$NEW_PHONE:$NEW_EMAIL"
                replace_record "$RECORD" "$NEW_RECORD" || return 1
                remove_edit_menu
                printf 'Record updated successfully.\n\n'
                return 0
                ;;
            3)
                return 0
                ;;
            *)
                remove_edit_menu
                printf 'Invalid option. Please select 1, 2, or 3.\n\n'
                ;;
        esac
    done
}

remove_edit() {
    require_database || return 1

    remove_edit_menu
    while read -r -p "Enter search query to find record to remove/edit (leave empty to cancel): " QUERY; do
        if [[ -z "$QUERY" ]]; then
            return 0
        elif ! grep -iqF -- "$QUERY" "$DATABASE"; then
            remove_edit_menu
            printf "No matching records found for '%s'.\n\n" "$QUERY"
            continue
        fi

        remove_edit_menu
        printf "Found matching records with '%s':\n\n" "$QUERY"
        mapfile -t MATCHES < <(grep -iF -- "$QUERY" "$DATABASE")

        local i
        for i in "${!MATCHES[@]}"; do
            IFS=: read -r NAME PHONE EMAIL <<< "${MATCHES[$i]}"
            EMAIL="${EMAIL%$'\r'}"
            printf '%d) %s | %s | %s\n' "$((i + 1))" "$NAME" "$PHONE" "$EMAIL"
        done

        printf '\n'
        while read -r -p "Select a record number to remove/edit (leave empty to cancel): " CHOICE; do
            if [[ -z "$CHOICE" ]]; then
                return 0
            elif [[ "$CHOICE" =~ ^[1-9][0-9]*$ ]] && (( CHOICE <= ${#MATCHES[@]} )); then
                RECORD="${MATCHES[$((CHOICE - 1))]}"
                RECORD="${RECORD%$'\r'}"
                break
            else
                printf 'Invalid selection.\n\n'
            fi
        done

        if [[ -z "${RECORD:-}" ]]; then
            return 0
        fi

        IFS=: read -r NAME PHONE EMAIL <<< "$RECORD"
        EMAIL="${EMAIL%$'\r'}"
        remove_edit_menu
        local options_status=0
        remove_edit_options || options_status=$?
        case "$options_status" in
            0|2)
                continue
                ;;
            *)
                return "$options_status"
                ;;
        esac
    done
}

add_menu() {
    clear_screen
    printf 'Add New Record\n'
    printf '%s\n' "--------------"
}

add_record() {
    local record="$1"
    local temp_file

    require_database || return 1
    temp_file="$(mktemp "${DATABASE}.tmp.XXXXXX")" || return 1
    if ! cat "$DATABASE" > "$temp_file"; then
        rm -f -- "$temp_file"
        return 1
    fi
    printf '%s\n' "$record" >> "$temp_file"
    mv -f -- "$temp_file" "$DATABASE"
}

add() {
    require_database || return 1

    add_menu
    while :; do
        read -r -p "Enter name (leave empty to cancel): " NAME
        if [[ -z "$NAME" ]]; then
            clear_screen
            return 0
        fi

        read -r -p "Enter phone number (leave empty to cancel): " PHONE
        if [[ -z "$PHONE" ]]; then
            clear_screen
            return 0
        fi

        read -r -p "Enter email (leave empty to cancel): " EMAIL
        if [[ -z "$EMAIL" ]]; then
            clear_screen
            return 0
        fi

        if [[ "$NAME" == *:* || "$PHONE" == *:* || "$EMAIL" == *:* ]]; then
            add_menu
            printf 'Invalid record: fields cannot contain ":".\n\n' >&2
            continue
        fi

        NEW_RECORD="$NAME:$PHONE:$EMAIL"
        if grep -Fxq -- "$NEW_RECORD" "$DATABASE"; then
            add_menu
            printf 'Record already exists:\n\n'
            printf '%s\n' "$NEW_RECORD" | display_query
            while read -r -p "Do you want to edit the existing record instead? (y/n): " CONFIRM; do
                case "${CONFIRM,,}" in
                    y)
                        RECORD="$NEW_RECORD"
                        remove_edit_menu
                        local options_status=0
                        remove_edit_options || options_status=$?
                        if (( options_status != 0 && options_status != 2 )); then
                            return "$options_status"
                        fi
                        break
                        ;;
                    n)
                        return 0
                        ;;
                    *)
                        printf 'Invalid option. Please select y/n.\n\n'
                        ;;
                esac
            done
        else
            add_record "$NEW_RECORD" || return 1
            add_menu
            printf 'Record added successfully.\n\n'
        fi
    done
}
