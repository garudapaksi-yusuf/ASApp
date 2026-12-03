. ./lib/utils.sh

clear
while :
do
    main_menu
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
    esac
done