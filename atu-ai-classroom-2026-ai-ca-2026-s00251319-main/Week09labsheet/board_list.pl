
% Part 1: build an N x N empty board.
% Format a: empty = 'e'
% Example for a 3x3 grid:
%   [[1,1,e], [1,2,e], [1,3,e],
%    [2,1,e], [2,2,e], [2,3,e],
%    [3,1,e], [3,2,e], [3,3,e]]

board_locations_a(N, Board) :-
    findall([Row, Col, e],
            (between(1, N, Row), between(1, N, Col)),
            Board).

% Format b: empty = '[]'
% Example for a 3x3 grid:
%   [[1,1,[]], [1,2,[]], [1,3,[]],
%    [2,1,[]], [2,2,[]], [2,3,[]],
%    [3,1,[]], [3,2,[]], [3,3,[]]]

board_locations_b(N, Board) :-
    findall([Row, Col, []],
            (between(1, N, Row), between(1, N, Col)),
            Board).

% Part 2: use prolog list manipulation to 
%place a few items at a specified location in a list constructed in 1.

% Example:
%   ?- board_locations_a(3, Board),
%      place_item(Board, 1, 1, red, NewBoard).
%   NewBoard = [[1,1,red], [1,2,e], ... , [3,3,e]].

place_item(Board, Row, Col, Item, NewBoard) :-
    select([Row, Col, _], Board, [Row, Col, Item], NewBoard).

% Part 3: print the grid with padding.
% Example input:
%   ?- Board = [[1,1,red],[1,2,e],[1,3,e], [3,2,blue], ...], print_grid(Board, 3).
% Output:
%   Row 1: red  e  e 
%   Row 2: e  e  e 
%   Row 3: e  blue  e 

print_grid(Board, N) :-
    max_cell_width(Board, W),
    forall(between(1, N, R),
           (format('Row ~w: ', [R]),
            forall(between(1, N, C), print_cell(Board, R, C, W)),
            nl)).

print_cell(Board, R, C, W) :-
    (member([R, C, V], Board) -> T = V ; T = e),
    term_to_atom(T, S),
    atom_length(S, L),
    format('~w~*| ', [S, W - L]).

max_cell_width(Board, W) :-
    findall(L, (member([_, _, V], Board), term_to_atom(V, S), atom_length(S, L)), Ls),
    max_list(Ls, W).

% Part 4: return adjacent locations for a cell in the grid.
% Example:
%   ?- Board = [[1,1,e],[1,2,e],[1,3,e],
%               [2,1,e],[2,2,e],[2,3,e],
%               [3,1,e],[3,2,e],[3,3,e]],
%      adjacent(Board, 2, 2, Adj).
%   Adj = [[1,2,north],[3,2,south],[2,3,east],[2,1,west]].

adjacent(Board, Row, Col, Adjacent) :-
    findall([R, C, Dir],
            (adjacent_dir(Row, Col, R, C, Dir), member([R, C, _], Board)),
            Adjacent).

adjacent_dir(Row, Col, R, Col, north) :-
    R is Row - 1.

adjacent_dir(Row, Col, R, Col, south) :-
    R is Row + 1.

adjacent_dir(Row, Col, Row, C, east) :-
    C is Col + 1.

adjacent_dir(Row, Col, Row, C, west) :-
    C is Col - 1.


