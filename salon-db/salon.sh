#!/bin/bash

# PSQL alias 
PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"

# Functions 
service_menu () {
  # Printing the list of services and accepting a response
  echo -e "\n$1"
  echo -e "\nHere is a list of our services:\n"
  echo "$($PSQL "SELECT service_id, name FROM services")" | while read SERVICE_ID BAR SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  echo -e "\nPlease select a service by entering its corresponding number:"
  read SERVICE_ID_SELECTED
  
  # Input validation 
  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    service_menu "Sorry, that isn't a number." 
    return
  fi 
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  if [[ -z $SERVICE_NAME ]]
  then 
    service_menu "Sorry, that is not a valid service number."
    return
  fi  
}

accept_phone() {
# Accepting a phone number as input
echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE
}

add_customer() {
  echo -e "\nWhat's your name?"
  read CUSTOMER_NAME
  INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
}

accept_time() {
  echo -e "\nWhat time would you like your $(echo $SERVICE_NAME | sed -E 's/^ +| +$//g'), $(echo $CUSTOMER_NAME | sed -E 's/^ +| +$//g')?"
  read SERVICE_TIME
}

add_appointment() {
  INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
  echo -e "\nI have put you down for a $(echo $SERVICE_NAME | sed -E 's/^ +| +$//g') at $SERVICE_TIME, $(echo $CUSTOMER_NAME | sed -E 's/^ +| +$//g')."
}


# Welcome Menu
echo -e "\n~~~~~ MY SALON ~~~~~"
echo -e "\nWelcome to My Salon, how can I help you?\n"
service_menu
accept_phone
# Checking if customer already exists
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
if [[ -z $CUSTOMER_NAME ]]
then 
add_customer
fi
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
accept_time
add_appointment
exit