# use bash executable to run the app
#!/usr/bin/env bash

# change to directory of the app (currently executing sourced script)
# and print the physical working directory
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# parent directory path of the app
PARENT_DIR="$(dirname "$APP_DIR")"

# source utils library file
. "$PARENT_DIR/lib/utils.lib"

main_menu() {
    clear
    printf 'ASApp — Addressbook in Shell App\n'
    # '%s' to avoid detecting '-' as flag/option
    # '\n' to add newline at the end of the string
    printf '%s\n' "--------------------------------"
    printf 'Options:\n'
    printf '1. Search\n2. Add\n3. Remove/Edit\n4. Exit\n\n'
}

init() {
    local OPTION
    while :; do
        main_menu
        # set raw input to disable backlash escaping
        # prompt user input without trailing newline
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
                clear
                # terminate test with successful exit status
                return 0
                ;;
        esac
    done
}

init
