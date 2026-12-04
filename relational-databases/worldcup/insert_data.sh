#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
cat "games.csv" | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # if first line
  if [[ $YEAR != "year" ]]
  then
    # get winner_id
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    
    # if not exists
    if [[ -z $WINNER_ID ]]
    then
      # add team
      CREATE_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES ('$WINNER');")

      # print team
      if [[ $CREATE_TEAM_RESULT == "INSERT 0 1" ]]
      then
        echo "The team $WINNER is on the line!"
      fi

      # get winner_id
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER';")
    fi

    # get opponent_id
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT';")

    # if not exists
    if [[ -z $OPPONENT_ID ]]
    then
      # add team
      CREATE_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES ('$OPPONENT');")

      # print team
      if [[ $CREATE_TEAM_RESULT == "INSERT 0 1" ]]
      then
        echo "The team $OPPONENT is on the line!"
      fi

      # get opponent_id
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT';")
    fi

    # create game
    CREATE_GAME_RESULT=$($PSQL "INSERT INTO games(year,round,winner_id,opponent_id,winner_goals,opponent_goals) VALUES ($YEAR,'$ROUND',$WINNER_ID,$OPPONENT_ID,$WINNER_GOALS,$OPPONENT_GOALS);")
    # print game
    if [[ $CREATE_GAME_RESULT == "INSERT 0 1" ]]
    then
      echo "The $YEAR $ROUND game with $WINNER vs $OPPONENT was won by $WINNER with a score of $WINNER_GOALS/$OPPONENT_GOALS."
    fi
  fi
done