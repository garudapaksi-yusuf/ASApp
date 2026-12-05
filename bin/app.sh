. ./lib/utils.sh

init()
{
    main_menu()
    {
        clear
        echo "ASApp — Addressbook in Shell App"
        echo "--------------------------------"
        echo "Options:"
        echo "1. Search"
        echo "2. Add"
        echo "3. Remove/Edit"
        echo "4. Exit"
        echo
    }

    OPTION=""
    while :
    do
        main_menu
        read -rp "Select an option (1-4): " OPTION
        while :
        do
            case $OPTION in
                1|2|3|4)
                    break
                    ;;
                *)
                    main_menu
                    read -rp "Invalid option. Please select a valid option (1-4): " OPTION
                    ;;
            esac
        done

        case $OPTION in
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
                # clear
                echo "Exiting..."
                sleep 1
                clear
                exit 0
                ;;
        esac
    done
}

init