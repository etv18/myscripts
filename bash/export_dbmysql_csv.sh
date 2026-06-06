#This loads the .env file
export $(grep -v '^#' .env | xargs)

mkdir -p "$OUTPUT_DIR"

tables=$(mysql -D"$DB_NAME" -Bse 'SHOW TABLES')

for table in $tables
do

    echo "Exporting $table..."

    mysql -D"$DB_NAME" \
    -e "SELECT * FROM $table" \
    --batch --raw \
    | sed 's/\t/,/g' \
    > "$OUTPUT_DIR/$table.csv"

done

echo "Done CSV files saved in: $OUTPUT_DIR"
