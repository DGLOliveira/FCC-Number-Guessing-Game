#!/bin/bash
#Generates a random number from 1 to 1000 for the user to guess, and stores the user and results in a database
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

CHECK_GUESS(){
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    ((TRIES++))
    echo "That is not an integer, guess again:"
    read GUESS
    CHECK_GUESS
  elif [[ $GUESS -gt $SECRET ]]
  then
    ((TRIES++))
    echo "It's lower than that, guess again:"
    read GUESS
    CHECK_GUESS
  elif [[ $GUESS -lt $SECRET ]]
  then
    ((TRIES++))
    echo "It's higher than that, guess again:"
    read GUESS
    CHECK_GUESS
  else
    echo "You guessed it in $TRIES tries. The secret number was $SECRET. Nice job!"
  fi
}

echo Enter your username:
read NAME
NAME_RESULT=$($PSQL "SELECT * FROM users WHERE name='$NAME';")
if [[ -z $NAME_RESULT ]]
then
  NEW_USER_RESULT=$($PSQL "INSERT INTO users(name, total_games, best_guess) VALUES('$NAME', 0, 0)")
  echo "Welcome, $NAME! It looks like this is your first time here."
else
  GAMES=$($PSQL "SELECT total_games FROM users WHERE name='$NAME';")
  BEST=$($PSQL "SELECT best_guess FROM users WHERE name='$NAME';")
  echo "Welcome back, $NAME! You have played $GAMES games, and your best game took $BEST guesses."
fi
SECRET=$((1 + $RANDOM % 1000))
echo Guess the secret number between 1 and 1000:
read GUESS
TRIES=1
CHECK_GUESS
if [[ -z $GAMES || $GAMES -le 0 ]]
then
  GAMES=1
else
  ((GAMES++))
fi
if [[ -z $BEST || $BEST -gt $TRIES ]]
then
  UPDATED_BEST=$TRIES
else
  UPDATED_BEST=$BEST
fi
UPDATE_RESULT=$($PSQL "UPDATE users SET total_games=$GAMES, best_guess=$UPDATED_BEST WHERE name='$NAME';")
