% Robot grid search, adapted from grid_boxes.pl
% Run with: ?- run.
:- use_module(library(pce)).
:- use_module(library(random)).

run :-
    N = 5,
    create_board(N, Board),
    create_window(Window),
    draw_grid(Window, Board, N),
    Start = pos(1, 1),
    Goal = pos(N, N),
    dfs_path(Start, Goal, Board, any_colour, Path),
    format('DFS path: ~w~n', [Path]),
    dfs_path(Start, Goal, Board, avoid_green, SafePath),
    format('Path avoiding green cells: ~w~n', [SafePath]),
    animate_path(Window, SafePath, N).

create_board(N, Board) :-
    findall(cell(Row, Col, Colour),
            (between(1, N, Row),
             between(1, N, Col),
             cell_colour(N, Row, Col, Colour)),
            Board).

cell_colour(_, 1, 1, red) :- !.
cell_colour(N, N, N, gold) :- !.
cell_colour(N, Row, Col, Colour) :-
    (Row =:= 1 ; Col =:= N),
    !,
    random_member(Colour, [red, blue]).
cell_colour(_, _, _, Colour) :-
    random_member(Colour, [green, red, blue]).

create_window(Window) :-
    new(Window, picture('Robot Grid DFS')),
    send(Window, size, size(400, 400)),
    send(Window, open).

draw_grid(Window, Board, N) :-
    Size is 400 // N,
    forall(member(cell(Row, Col, Colour), Board),
           draw_cell(Window, Row, Col, Colour, Size)).

draw_cell(Window, Row, Col, Colour, Size) :-
    X is (Col - 1) * Size,
    Y is (Row - 1) * Size,
    send(Window, display, new(Box, box(Size, Size)), point(X, Y)),
    send(Box, fill_pattern, colour(Colour)),
    format(atom(Label), 'R~dC~d', [Row, Col]),
    new(Text, text(Label)),
    CenterX is X + Size // 2,
    CenterY is Y + Size // 2,
    send(Text, center, point(CenterX, CenterY)),
    send(Window, display, Text).

dfs_path(Start, Goal, Board, GreenRule, Path) :-
    depthfirst([], Start, Goal, Board, GreenRule, ReversePath),
    reverse(ReversePath, Path).

depthfirst(Visited, Node, Node, _, _, [Node | Visited]) :- !.
depthfirst(Visited, Node, Goal, Board, GreenRule, Path) :-
    adjacent(Node, Next, 5),
    \+ member(Next, [Node | Visited]),
    allowed_cell(Board, Next, GreenRule),
    depthfirst([Node | Visited], Next, Goal, Board, GreenRule, Path).

allowed_cell(_, _, any_colour).
allowed_cell(Board, pos(Row, Col), avoid_green) :-
    member(cell(Row, Col, Colour), Board),
    Colour \= green.

adjacent(pos(Row, Col), pos(NextRow, Col), N) :-
    NextRow is Row - 1,
    NextRow >= 1,
    NextRow =< N.
adjacent(pos(Row, Col), pos(NextRow, Col), N) :-
    NextRow is Row + 1,
    NextRow >= 1,
    NextRow =< N.
adjacent(pos(Row, Col), pos(Row, NextCol), N) :-
    NextCol is Col + 1,
    NextCol >= 1,
    NextCol =< N.
adjacent(pos(Row, Col), pos(Row, NextCol), N) :-
    NextCol is Col - 1,
    NextCol >= 1,
    NextCol =< N.

animate_path(Window, Path, N) :-
    Size is 400 // N,
    forall(member(pos(Row, Col), Path),
           (mark_cell(Window, Row, Col, Size),
            sleep(0.4))).

mark_cell(Window, Row, Col, Size) :-
    X is (Col - 1) * Size,
    Y is (Row - 1) * Size,
    CenterX is X + Size // 2,
    CenterY is Y + Size // 2,
    new(Marker, text('*')),
    send(Marker, center, point(CenterX, CenterY)),
    send(Window, display, Marker).
