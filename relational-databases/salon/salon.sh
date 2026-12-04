#!/bin/bash
DB_USER="freecodecamp"
DB_NAME="salon"
PSQL="psql --username=freecodecamp --dbname=salon -c"

# echo -e "\n\n~~~~ Salon ~~~~\n\n"

MAIN_MENU(){
  until [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ && $SERVICE_ID == $SERVICE_ID_SELECTED ]]
  do
    SERVICES

    # pick a service
    echo -e "\nWhich service would you like to attend?"
    read SERVICE_ID_SELECTED

    if [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
    then
      # get service_id
      SERVICE_ID=$(psql -U "$DB_USER" -d "$DB_NAME" -t -A -c \
      "SELECT SERVICE_ID FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
    fi
  done

  # get customer phone
  echo -e "\nWhat is your phone number?"
  read CUSTOMER_PHONE

  # get customer name
  CUSTOMER_NAME=$(psql -U "$DB_USER" -d "$DB_NAME" -t -A -c \
  "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE';")

  # if customer name empty
  if [[ -z $CUSTOMER_NAME ]]
  then
    # get customer name
    echo -e "\nWhat is your name?"
    read CUSTOMER_NAME
  fi

  # create customer
  CREATE_CUSTOMER_RESULT=$(psql -U "$DB_USER" -d "$DB_NAME" -t -A -c \
  "INSERT INTO customers(name,phone) VALUES ('$CUSTOMER_NAME','$CUSTOMER_PHONE');")

  # pick SERVICE_TIME
  echo -e "\nWhich time would you like your appointment?"
  read SERVICE_TIME
}

SERVICES() {
  RESULTS=$(psql -U "$DB_USER" -d "$DB_NAME" -t -A -c \
  "SELECT * FROM services ORDER BY service_id LIMIT 3;")

  echo -e "\n$RESULTS" | sed 's/|/) /'
}

MAIN_MENU