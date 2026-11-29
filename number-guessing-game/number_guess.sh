#!/bin/bash

# Initialising PSQL variable 
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Setting the secret number 
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# User login 
user_select() {
  # Prompt for username
  echo "Enter your username:"
  read USERNAME
  # Check if username exists in db 
  CHECK_USER=$($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'")
  if [[ ! -z $CHECK_USER ]]
  then
    welcome_back
  elif [[ -z $CHECK_USER ]] 
  then
    new_user
  fi 
}

# Welcome back 
welcome_back () {
  IFS="|" read GAME_COUNT BEST_GAME <<< "$($PSQL "SELECT COUNT(game_id), MIN(guesses_to_win) FROM users JOIN games USING(user_id) WHERE name = '$USERNAME';")"
  echo "Welcome back, $USERNAME! You have played $GAME_COUNT games, and your best game took $BEST_GAME guesses." 
}

# Welcoming new user 
new_user() {
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER=$($PSQL "INSERT INTO users(name) VALUES('$USERNAME')")
}

user_win() {
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE name = '$USERNAME'")
  UPDATE_GAMES=$($PSQL "INSERT INTO games(user_id, guesses_to_win) VALUES($USER_ID, $GUESS_COUNT)")
  echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
  exit 0
}

# Game logic
play_game() {
  GUESS_COUNT=0
  echo "Guess the secret number between 1 and 1000:"
  while read USER_GUESS
  do
    if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
    then
      echo "That is not an integer, guess again:"
    elif [[ $USER_GUESS -gt $SECRET_NUMBER ]]
    then
      (( GUESS_COUNT++ ))
      echo "It's lower than that, guess again:"
    elif [[ $USER_GUESS -lt $SECRET_NUMBER ]]
    then
      (( GUESS_COUNT++ ))
      echo "It's higher than that, guess again:"
    elif [[ $USER_GUESS -eq $SECRET_NUMBER ]]
    then 
      (( GUESS_COUNT++ ))
      user_win
    fi
  done
}


## MAIN BODY OF PROGRAM ## 
user_select
play_game
