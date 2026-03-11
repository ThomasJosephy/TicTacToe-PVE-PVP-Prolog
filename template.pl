:- use_module([ library(lists), io, fill]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 3.4 BOARD REPRESENTATION
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
is_cross( Arg ) :- 
    Arg = 'X'.

is_nought( Arg ) :-
    Arg = '0'.

is_empty( Arg ) :-
    Arg = '.'.

is_piece( Arg ) :-
    Arg = 'X'.

is_piece( Arg ) :-
    Arg = '0'.

other_player( Player1, Player2 ) :-
    Player1 = '0',
    Player2 = 'X'.

other_player( Player1, Player2 ) :-
    Player1 = 'X',
    Player2 = '0'.

% row( ?RowNumber, ?Board, ?row(?N, ?A, ?B, ?C) )
% Succeeds when its first argument is a row number and its second is a representation of a board. 
% The third argument will then be a term like row( N, A, B, C ), (N is the row number,  A, B, C are the values of the squares in that row.)
row( RowNumber, Board, row(N, A, B, C) ) :-
    is_valid_number( RowNumber ),
    RowNumber = N,
    proper_length( Board, 9 ),
    IndexA is (RowNumber+3),
    IndexB is (RowNumber+6),
    nth1( RowNumber, Board, A ),
    nth1( IndexA, Board, B ),
    nth1( IndexB, Board, C ).

% column( ?ColNumber, ?Board, ?col(?N, ?A, ?B, ?C) )
% Succeeds when its first argument is a column number and its second is a representation of a board.
% The third argument will then be a term like col( N, A, B, C ), (N is the column number, A, B, C are the values of the squares in that column.)
column( ColNumber, Board, col(N, A, B, C) ) :-
    is_valid_number( ColNumber ),
    ColNumber = N,
    proper_length( Board, 9 ),
    IndexA is (ColNumber - 1) * 3 + 1,
    IndexB is IndexA + 1,
    IndexC is IndexA + 2,
    nth1( IndexA, Board, A ),
    nth1( IndexB, Board, B ),
    nth1( IndexC, Board, C ).

% diagonal( ?Way, ?Board, ?dia(?Way, ?A, ?B, ?C) )
% Succeeds when its first argument is either top_to_bottom (first clause) or bottom_to_top (second clause) and its second is a representation of a board.
% The third argument will then be a term like this: dia( D, A, B, C ), (D is the direction of the line, and A, B, C are the values of the squares in that diagonal).
% The diagonal direction (eg.top-to-bottom) is moving from left to right.
diagonal( Way, Board, dia(D, A, B, C)) :-
    Way == "top_to_bottom",
    Way = D,
    nth1( 1, Board, A),
    nth1( 5, Board, B),
    nth1( 9, Board, C),
    proper_length( Board, 9 ).

diagonal( Way, Board, dia(D, A, B, C)) :-
    Way == "bottom_to_top",
    Way = D,
    nth1( 3, Board, A),
    nth1( 5, Board, B),
    nth1( 7, Board, C),
    proper_length( Board, 9 ).

% square( ?Column, ?Row, ?Board, ?squ(?Column, ?Row, ?Piece) )
% Succeeds when its first two arguments are numbers between 1 and 3, and its third is a representation of a board.
% The fourth argument will then be a term like squ( X, Y, Piece ), ((X,Y) are the coordinates of the square given in the first two arguments, and Piece is X, 0, or .)
square(Column, Row, Board, squ(X, Y, Piece)) :-
    is_valid_number( Column ),
    is_valid_number( Row ),
    Column = X,
    Row = Y,
    Index is (Column - 1) * 3 + Row,
    nth1( Index, Board, Piece ).

% empty_square( ?Column, ?Row, ?Board )
% Succeeds when its first two arguments are coordinates on the board, and the square they name is empty.
empty_square( Column, Row, Board ) :-
    square( Column, Row, Board, squ( Column, Row, '.' ) ).

initial_board( Board ) :-
    Board = ['.', '.', '.', '.', '.', '.', '.', '.', '.'].

empty_board( Board ) :-
    Board = [_, _, _, _, _, _, _, _, _].

% Check if Number is between 1 and 3
is_valid_number( Number ) :-
    Number > 0,
    Number < 4.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 3.5 SPOTTING A WINNER
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% and_the_winner_is( ?Board, ?Player )
% Succeeds when its first argument represents a board, and the secondis a player who has won on that board. 3 clauses : 1 for Row, 1 for Column, 1 for Diagonal
and_the_winner_is( Board, Player ) :-
    member( RowNumber, [1,2,3] ),
    row( RowNumber, Board, row(RowNumber, A, B, C) ),
    A = Player,
    B = Player,
    C = Player.

and_the_winner_is( Board, Player ) :-
    member( ColNumber, [1,2,3] ),
    column( ColNumber, Board, col(ColNumber, A, B, C) ),
    A = Player,
    B = Player,
    C = Player.

and_the_winner_is( Board, Player ) :-
    member( Way, ["top_to_bottom", "bottom_to_top"] ),
    diagonal( Way, Board, dia(Way, A, B, C) ),
    A = Player,
    B = Player,
    C = Player.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 3.6 RUNNING A GAME FOR 2 HUMAN PLAYERS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% playHH print the welcome message, init an empty board, shows it, and start the game with 'X' player
playHH :- welcome,
    initial_board( Board ),
    display_board( Board ),
    is_cross( Cross ),
    playHH( Cross, Board ).

% no_more_free_square( ?Board )
% Succeeds if the board represented in its argument has no empty squares in it.
no_more_free_square( Board ) :-
    \+ member( '.', Board ).

% playHH( ?Player, ?Board )
% Is recursive. It has two arguments: a player, the first, and a board state, the second. It has three possibilities:
% 1. The board represents a winning state, and we have to report the winner. Then we are finished.
% 2. No possible win is available, report a stalemate. Then we have finished.
% 3. We can get a (legal) move from the player named in argument 1, fill the square he or she gives, switch players, display the board and then play again, with the updated board and the new player.
playHH( Player, Board ) :-
    other_player( Player, NextPlayer ),
    and_the_winner_is( Board, NextPlayer ),
    report_winner( NextPlayer ).

playHH( Player, Board ) :-
    \+ possible_win( Player, Board ),
    report_stalemate.

playHH( Player, Board ) :-
    get_legal_move( Player, X, Y, Board ),
    fill_square( X, Y, Player, Board, NextBoard ),
    other_player(Player, NextPlayer),
    display_board( NextBoard ),
    playHH( NextPlayer, NextBoard ).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 4. RUNNING A GAME FOR 1 HUMAN AND THE COMPUTER
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% playHC print the welcome message, init an empty board, shows it, and start the game with the human player
playHC :- welcome,
    initial_board( Board ),
    display_board( Board ),
    is_cross( Cross ),
    playHC( Cross, Board ).

% playHC( ?Player, ?Board )
% Is recursive. It has two arguments: a player, the first, and a board state, the second. It has four possibilities:
% 1. The board represents a winning state, and we have to report the winner. Then we are finished.
% 2. No possible win is available, report a stalemate. Then we have finished.
% 3. The current player is X, we can get a (legal) move, fill the square, display the board, and play again, with the new board and with nought as player.
% 4. The current player is 0, we can choose a move, we tell the user what move we have made, we can fill the square, display the board, and play again, with the new board and with cross as player.
playHC( Player, Board ) :-
    other_player( Player, NextPlayer ),
    and_the_winner_is( Board, NextPlayer ),
    report_winner( NextPlayer ).

playHC( Player, Board ) :-
    \+ possible_win( Player, Board ),
    report_stalemate.

playHC( Player, Board ) :-
    is_cross( Player ),
    get_legal_move( Player, X, Y, Board ),
    fill_square( X, Y, Player, Board, NextBoard ),
    other_player(Player, NextPlayer),
    display_board( NextBoard ),
    playHC( NextPlayer, NextBoard ).

playHC( Player, Board ) :-
    is_nought( Player ),
    choose_move( Player, X, Y, Board ),
    report_move( Player, X, Y ),
    fill_square( X, Y, Player, Board, NextBoard ),
    other_player(Player, NextPlayer),
    display_board( NextBoard ),
    playHC( NextPlayer, NextBoard ).
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 5. IMPLEMENTING THE HEURISTICS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% choose_move( ?Player, ?X, ?Y, ?Board )
% 1. If there is a winning line for self, then take it;
% 2. If there is a winning line for opponent, then block it;
% 3. If the middle space is free, then take it;
% 4. If there is a corner space free, then take it;
% 5. Otherwise, dumbly choose the next available space.
% There is a method for 1. that can be reused with the other player for 2. That is why there is "choose_move_row",  "choose_move_column", "choose_move_toptobottom" and "choose_move_bottomtotop".
choose_move( Player, X, Y, Board ) :- 
    choose_move_row( Player, X, Y, Board ).

choose_move( Player, X, Y, Board ) :- 
    choose_move_column( Player, X, Y, Board ).

choose_move( Player, X, Y, Board ) :- 
    choose_move_toptobottom( Player, X, Y, Board ).

choose_move( Player, X, Y, Board ) :- 
    choose_move_bottomtotop( Player, X, Y, Board ).

% Heuristic 2
choose_move( Player, X, Y, Board ) :- 
    other_player( Player, NextPlayer ),
    choose_move_row( NextPlayer, X, Y, Board ).

choose_move( Player, X, Y, Board ) :- 
    other_player( Player, NextPlayer ),
    choose_move_column( NextPlayer, X, Y, Board ).

choose_move( Player, X, Y, Board ) :- 
    other_player( Player, NextPlayer ),
    choose_move_toptobottom( NextPlayer, X, Y, Board ).

choose_move( Player, X, Y, Board ) :- 
    other_player( Player, NextPlayer ),
    choose_move_bottomtotop( NextPlayer, X, Y, Board ).

% Heuristic 3
choose_move( _Player, X, Y, Board ) :-
    [X, Y] = [2, 2],
    empty_square( X, Y, Board ).

% Heuristic 4
choose_move( _Player, X, Y, Board ) :-
    member( [X,Y], [[1,1], [1,3], [3,1], [3,3]] ),
    empty_square(X, Y, Board).

% Heuristic 5
choose_move( _Player, X, Y, Board ) :- member( X, [1,2,3] ), member( Y, [1,2,3] ), empty_square( X, Y, Board ).

% Clauses in common for heuristics 1 and 2
choose_move_row(Player, X, Y, Board ) :- 
    member( Y, [1,2,3] ),
    row( Y, Board, row( Y, A, B, C) ),
    nth1( X, [A, B, C], '.'),
    IndexA is ( X mod 3 ) + 1,
    IndexB is ( ( X + 1 ) mod 3 ) + 1,
    nth1( IndexA, [A, B, C], Player),
    nth1( IndexB, [A, B, C], Player).

choose_move_column( Player, X, Y, Board ) :- 
    member( X, [1,2,3] ),
    column( X, Board, col( X, A, B, C) ),
    nth1( Y, [A, B, C], '.'),
    IndexA is ( Y mod 3 ) + 1,
    IndexB is ( ( Y + 1 ) mod 3) + 1,
    nth1( IndexA, [A, B, C], Player),
    nth1( IndexB, [A, B, C], Player).

choose_move_toptobottom( Player, X, Y, Board ) :-
    diagonal( "top_to_bottom", Board, dia( _, A, B, C ) ),
    nth1( PosInLine, [A,B,C], '.' ),
    IndexA is ( ( PosInLine mod 3 ) + 1 ),
    IndexB is ( ( ( PosInLine + 1 ) mod 3 ) + 1 ),
    nth1( IndexA, [A,B,C], Player ),
    nth1( IndexB, [A,B,C], Player ),
    X = PosInLine,
    Y = PosInLine.

choose_move_bottomtotop( Player, X, Y, Board ) :-
    diagonal( "bottom_to_top", Board, dia( _, A, B, C ) ),
    nth1( PosInLine, [A,B,C], '.' ),
    IndexA is ( ( PosInLine mod 3 ) + 1 ),
    IndexB is ( ( ( PosInLine + 1 ) mod 3) + 1 ),
    nth1( IndexA, [A,B,C], Player ),
    nth1( IndexB, [A,B,C], Player ),
    X = PosInLine,
    Y is 4 - PosInLine.        % I don't know why it didn't worked with "=" so I tried with "is" and it worked

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 5.1 SPOTTING A STALEMATE
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% possible_win( Player, Board )
% Is recursive. It succeeds if the addition of one square to the board (second argument) yields a win for a player (first argument).
% Alternatively, it succeeds if the result of adding one square to the board leads to a possible win, swapping players as it goes. 
% In total, it succeeds if any player can win from the current position, allowing for whose move it is now.
possible_win( Player, Board ) :-
    and_the_winner_is( Board, Player ).

possible_win( Player, Board ) :-
    member( X, [1,2,3] ),
    member( Y, [1,2,3] ),
    empty_square( X, Y, Board ),
    choose_move( Player, X, Y, Board ),
    fill_square( X, Y, Player, Board, NextBoard ),
    other_player( Player, NextPlayer ),
    possible_win( NextPlayer, NextBoard ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% 7. TESTING
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- begin_tests( board_representation ).

test(is_cross_true) :- is_cross( 'X' ).
test(is_cross_false) :- \+ is_cross( '.' ).
test(is_nought_true) :- is_nought( '0' ).
test(is_nought_false) :- \+ is_nought( '.' ).
test(is_empty_true) :- is_empty( '.' ).
test(is_empty_false) :- \+ is_empty( 'X' ).
test(is_piece_true) :- is_piece( 'X' ), is_piece( '0' ).
test(is_piece_false) :- \+ is_piece( '.' ).
test(other_player_true) :- other_player( 'X', NextPlayer ), NextPlayer = '0'.
test(other_player_true) :- other_player( '0', NextPlayer ), NextPlayer = 'X'.
test(other_player_false) :- \+ other_player( 'X', 'X' ).
test(other_player_false) :- \+ other_player( '0', '0' ).
test(row_true) :- row( 3, ['.', '.', 'X', '.', '.', '0', 'X', '.', 'X'], row( 3, 'X', '0', 'X' ) ).
test(row_false) :- \+ row( 1, ['0', 'X', 'X', '.', '.', '.', '.', '.', '.'], row( 1, 'X', 'X', '0' ) ).
test(column_true) :- column( 3, ['.', '.', '.', '.', '.', '.', 'X', '0', 'X'], col( 3, 'X', '0', 'X' ) ).
test(column_false) :- \+ column( 1, ['0', 'X', 'X', '.', '.', '.', '.', '.', '.'], col( 1, 'X', 'X', '0' ) ).
test(diagonal_ttb_true) :- diagonal( "top_to_bottom", ['0', '.', 'X', '.', 'X', '.', 'X', '.', 'X'], dia( "top_to_bottom", '0', 'X', 'X' ) ).
test(diagonal_ttb_false) :- \+ diagonal( "top_to_bottom", ['.', '.', '.', '.', '.', '.', '.', '.', '.'], dia( "top_to_bottom", 'X', 'X', '0' ) ).
test(diagonal_btt_true) :- diagonal( "bottom_to_top", ['.', '.', '0', '.', 'X', '.', 'X', '.', '0'], dia( "bottom_to_top", '0', 'X', 'X' ) ).
test(diagonal_btt_false) :- \+ diagonal( "bottom_to_top", ['.', '.', '.', '.', '.', '.', '.', '.', '.'], dia( "bottom_to_top", 'X', 'X', '0' ) ).
test(square_true) :- square( 1, 1, ['X', '.', '.', '.', '.', '.', '.', '.', '.'], squ( 1, 1, 'X' ) ).
test(square_false) :- \+ square( 2, 2, ['.', '.', '.', '.', '.', '.', '.', '.', '.'], squ( 2, 2, '0' ) ).
test(empty_square_true) :- empty_square( 1, 1, ['.', '.', '.', '.', '.', '.', '.', '.', '.'] ).
test(empty_square_false) :- \+ empty_square( 3, 3, ['.', '.', '.', '.', '.', '.', '.', '.', 'X'] ).

:- begin_tests( game_representation ).

test(and_the_winner_is_row_true) :- and_the_winner_is( ['.', 'X', '.', '.', 'X', '.', '.', 'X', '.'], 'X' ).
test(and_the_winner_is_row_false) :- \+ and_the_winner_is( ['X', '.', '.', '0', '.', '.', '0', '.', '.'], 'X' ).
test(and_the_winner_is_column_true) :- and_the_winner_is( ['.', '.', '.', 'X', 'X', 'X', '.', '.', '.'], 'X' ).
test(and_the_winner_is_column_false) :- \+ and_the_winner_is( ['.', '.', '.', '.', '.', '.', '0', '0', 'X'], 'X' ).
test(and_the_winner_is_diagonal_ttb_true) :- and_the_winner_is( ['X', '.', '.', '.', 'X', '.', '.', '.', 'X'], 'X' ).
test(and_the_winner_is_diagonal_ttb_false) :- \+ and_the_winner_is( ['.', '.', '.', '.', '.', '.', '.', '.', '.'], 'X' ).
test(and_the_winner_is_diagonal_btt_true) :- and_the_winner_is( ['.', '.', 'X', '.', 'X', '.', 'X', '.', '.'], 'X' ).
test(and_the_winner_is_diagonal_btt_false) :- \+ and_the_winner_is( ['.', '.', '.', '.', '.', '.', '.', '.', '.'], 'X' ).

:- begin_tests( two_human_players ).

test(no_more_free_square_true) :- no_more_free_square( ['X', 'X', 'X', '0', '0', '0', 'X', 'X', 'X'] ).
test(no_more_free_square_false) :- \+ no_more_free_square( ['.', 'X', 'X', '.', '0', '0', '.', 'X', 'X'] ).

:- begin_tests( heuristics ).

test(choose_move_row_true) :- choose_move( 'X', 2, 2, ['.', 'X', '.', '.', '.', '.', '.', 'X', '.'] ).
test(choose_move_column_true) :- choose_move( 'X', 1, 3, ['X', 'X', '.', '.', '.', '.', '.', '.', '.'] ).
test(choose_move_diagonal_ttb_true) :- choose_move( 'X', 3, 3, ['X', '.', '.', '.', 'X', '.', '.', '.', '.'] ).
test(choose_move_diagonal_btt_true) :- choose_move( 'X', 2, 2, ['.', '.', 'X', '.', '.', '.', 'X', '.', '.'] ).
test(choose_move_block_other_row_true) :- choose_move( 'X', 2, 2, ['.', 'X', '.', '.', '.', '.', '.', 'X', '.'] ).
test(choose_move_middle_true) :- choose_move( 'X', 2, 2, ['.', '.', '.', '.', '.', '.', '.', '.', '.'] ).
test(choose_move_corner_true) :- choose_move( 'X', 1, 1, ['.', '.', '.', '.', '0', '.', '.', '.', '.'] ).

:- begin_tests( possible_win ).

test(possible_win_true) :- possible_win( 'X', ['X', '0', '.', '0', 'X', '0', '.', '.', '.'] ).
test(possible_win_false) :- \+ possible_win( 'X', ['X', '0', '0', '0', 'X', 'X', '.', '.', '0'] ).