#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# Functions 
add_team() {
  INSERT_TEAM=$($PSQL "INSERT INTO teams(name) VALUES('$1')")
}

add_game() {
  INSERT_GAME=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($1, '$2', $3, $4, $5, $6)")
}


# Clear db 
$PSQL "TRUNCATE TABLE teams, games RESTART IDENTITY"

# Import CSV and assign variables
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != 'year' ]]
  then
    # For each row in the CSV data 
    
    # 1. Add teams to teams table
    # 1.1 Find the winner and opponent IDs
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    # 1.2 If ID does not exist 
    if [[ -z $WINNER_ID ]]
    then
      # 1.2.1 Add winning team to teams table 
      add_team "$WINNER"
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    fi
    if [[ -z $OPPONENT_ID ]]
    then
      # 1.2.2 Add opponent team to teams table 
      add_team "$OPPONENT"
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
    fi
    
    # 2. Insert game data 
    add_game "$YEAR" "$ROUND" "$WINNER_ID" "$OPPONENT_ID" "$WINNER_GOALS" "$OPPONENT_GOALS"
    
  fi
done
