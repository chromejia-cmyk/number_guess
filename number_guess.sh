#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -q -c"

echo "Enter your username:"
read USERNAME

ESCAPED_USERNAME=$(printf '%s' "$USERNAME" | sed "s/'/''/g")
USER_STATS=$($PSQL "SELECT games_played || ' ' || best_game FROM users WHERE username = '$ESCAPED_USERNAME'")

if [[ -n $USER_STATS ]]; then
  read -r GAMES_PLAYED BEST_GAME <<< "$USER_STATS"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
else
  $PSQL "INSERT INTO users (username, best_game) VALUES ('$ESCAPED_USERNAME', 0)"
  echo "Welcome, $USERNAME! It looks like this is your first time here."
fi

SECRET_NUMBER=$((RANDOM % 1000 + 1))
GUESSES=0

echo "Guess the secret number between 1 and 1000:"
read USER_GUESS

while [[ $USER_GUESS != "$SECRET_NUMBER" ]]; do
  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
  else
    while [[ ${#USER_GUESS} -gt 1 && ${USER_GUESS:0:1} == 0 ]]; do
      USER_GUESS=${USER_GUESS:1}
    done
    if [[ $USER_GUESS == "$SECRET_NUMBER" ]]; then
      break
    elif [[ ${#USER_GUESS} -gt 4 ]] || (( 10#$USER_GUESS > SECRET_NUMBER )); then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
  ((GUESSES++))
  read USER_GUESS
done

((GUESSES++))
$PSQL "UPDATE users SET games_played = games_played + 1, best_game = CASE WHEN games_played = 0 OR $GUESSES < best_game THEN $GUESSES ELSE best_game END WHERE username = '$ESCAPED_USERNAME'"
echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
