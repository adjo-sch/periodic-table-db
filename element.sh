#!/bin/bash

# Datenbankverbindung
PSQL="psql --username=freecodecamp --dbname=periodic_table -t -A -c"

# Überprüfen, ob ein Argument übergeben wurde
if [[ -z $1 ]]; then
    echo "Please provide an element as an argument."
    exit
fi

# Argument in einer Variable speichern
ARGUMENT=$1

# Abfrage, um das Element über atomic_number, symbol oder name zu finden
QUERY_RESULT=$($PSQL "
    SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
    FROM elements e
    JOIN properties p ON e.atomic_number = p.atomic_number
    JOIN types t ON p.type_id = t.type_id
    WHERE e.atomic_number::TEXT = '$ARGUMENT'
       OR e.symbol = '$ARGUMENT'
       OR e.name = '$ARGUMENT';
")

# Überprüfen, ob das Element gefunden wurde
if [[ -z $QUERY_RESULT ]]; then
    echo "I could not find that element in the database."
else
    # Variablen aus der Abfrage extrahieren
    echo "$QUERY_RESULT" | while IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL TYPE ATOMIC_MASS MELTING_POINT BOILING_POINT; do
        # Leerzeichen entfernen
        ATOMIC_NUMBER=$(echo "$ATOMIC_NUMBER" | xargs)
        NAME=$(echo "$NAME" | xargs)
        SYMBOL=$(echo "$SYMBOL" | xargs)
        TYPE=$(echo "$TYPE" | xargs)
        ATOMIC_MASS=$(echo "$ATOMIC_MASS" | xargs)
        MELTING_POINT=$(echo "$MELTING_POINT" | xargs)
        BOILING_POINT=$(echo "$BOILING_POINT" | xargs)

        # Ausgabe formatieren
        echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
    done
fi