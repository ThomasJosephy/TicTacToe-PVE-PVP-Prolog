# Tic-Tac-Toe in Prolog

A classic implementation of the Tic-Tac-Toe game written in Prolog. This project was developed as part of a Declarative Programming course.

## Features

* **Player vs Player (`playHH`):** Play against a friend on the same terminal.
* **Player vs Computer (`playHC`):** Play against the computer, which always plays as "0".
* **Heuristic AI:** The computer uses simple but effective strategies (take a winning move, block the opponent, take the center, take a corner, or choose the next available empty square).
* **Automatic Detection:** The game automatically detects wins (rows, columns, diagonals) and stalemates to prevent playing on a full board.

## Prerequisites

* SWI-Prolog must be installed on your machine.
* The `io.pl` and `fill.pl` library files must be located in the same directory as the main project file.

## How to Play

1. Clone this repository and open your terminal in the project folder.
2. Launch the interactive SWI-Prolog environment:
   ```bash
   swipl
