#!/usr/bin/env bash

# change to directory of the app (currently executing sourced script)
# and print the physical working directory
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# parent directory path of the app
APP_ROOT="$(dirname "$APP_DIR")"

. "$APP_ROOT/lib/utils.sh"

main_menu() {
    clear_screen
    printf 'ASApp — Addressbook in Shell App\n'
    printf '%s\n' "--------------------------------"
    printf 'Options:\n'
    printf '1. Search\n2. Add\n3. Remove/Edit\n4. Exit\n\n'
}

init() {
    if [[ ! -f "$DATABASE" ]]; then
        printf 'Error: database not found: %s\n' "$DATABASE" >&2
        return 1
    fi

    local OPTION
    while :; do
        main_menu
        read -r -p "Select an option (1-4): " OPTION

        while :; do
            case "$OPTION" in
                1|2|3|4)
                    break
                    ;;
                *)
                    main_menu
                    read -r -p "Invalid option. Please select a valid option (1-4): " OPTION
                    ;;
            esac
        done

        case "$OPTION" in
            1)
                search
                ;;
            2)
                add
                ;;
            3)
                remove_edit
                ;;
            4)
                clear_screen
                return 0
                ;;
        esac
    done
}

init "$@"
