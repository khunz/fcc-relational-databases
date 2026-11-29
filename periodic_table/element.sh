#!/bin/bash 
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Input validation 
validate_input() { 
  # If multiple arguments are provided 
  if [[ $# -gt 1 ]]
  then 
    echo "Please provide exactly one argument."
    exit 0
  # If no arguments are provided
  elif [[ -z $1 ]] 
  then
    echo "Please provide an element as an argument."
    exit 0
  # If the argument contains only numerals
  elif [[ "$1" =~ ^[0-9]+$ ]]
  then
    extract_data "$1"
  # If the argument contains only text characters
  elif [[ "$1" =~ ^[[:alpha:]]+$ ]]
  then
    extract_data "$1"
  # If the argument is of any other kind 
  else 
    echo -e "\nInput invalid. Please either enter an atomic number, symbol, or element name."
    exit 0
  fi
}

# Extract data
extract_data() {
  IFS='|' read -r ATOMIC_NUMBER ELEMENT_NAME ELEMENT_SYMBOL ELEMENT_TYPE ATOMIC_MASS MELTING_POINT BOILING_POINT <<< "$($PSQL "SELECT  atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE atomic_number::text = '$1' OR symbol = '$1' OR name ILIKE '$1'")"
  
  # If the element isn't found 
  if [[ -z $ELEMENT_NAME ]]
  then
    not_found
  fi
}

# If the attempt to find the element is unsuccessful 
not_found() {
  echo "I could not find that element in the database."
  exit 0 
}

# Printing the result 
print_result() {
  echo "The element with atomic number $ATOMIC_NUMBER is $ELEMENT_NAME ($ELEMENT_SYMBOL). It's a $ELEMENT_TYPE, with a mass of $ATOMIC_MASS amu. $ELEMENT_NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
}

validate_input "$@"
print_result

# Sample output: The element with atomic number 1 is Hydrogen (H). It's a nonmetal, with a mass of 1.008 amu. Hydrogen has a melting point of -259.1 celsius and a boiling point of -252.9 celsius.