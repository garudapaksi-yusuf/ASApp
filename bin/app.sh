. ./lib/tasks.lib

clear
while :
do
    menu
    case $OPTION in
        1)
            search
            ;;
        2)
            add
            ;;
    esac
done