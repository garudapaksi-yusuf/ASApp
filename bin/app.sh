echo
echo ASApp — Addressbook in Shell App
echo
echo Options:
echo 1. Search
echo 2. Add
echo 3. Remove/Edit
echo
read -n 1 -rp "Select option number: " OPTION
sleep 1
while :
do
    case $OPTION in
        1)
            clear
            echo $OPTION
            break
            ;;
    esac
done