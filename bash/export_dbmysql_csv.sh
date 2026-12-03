#!/bin/bash

# Load .env
export $(grep -v '^#' .env | xargs)

mkdir -p "$OUTPUT_DIR"

tables=$(mysql -D"$DB_NAME" -Bse 'SHOW TABLES')

for table in $tables
do
    echo "Exporting $table..."

    mysql -D"$DB_NAME" \
    --batch --raw \
    -e "SELECT * FROM $table" \
    | awk '
    BEGIN {
        FS="\t"
        OFS=","
    }
    {
        for(i=1;i<=NF;i++) {

            # Escape quotes inside fields
            gsub(/"/, "\"\"", $i)

            # Wrap every field in quotes
            $i="\"" $i "\""
        }

        print
    }' \
    > "$OUTPUT_DIR/$table.csv"

done

echo "Done CSV files saved in: $OUTPUT_DIR"
