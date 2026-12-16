% Run with: ?- run.
:- use_module(library(pce)).
:- use_module(library(random)).

grid_size(5).
cell_size(80).

run :-
    grid_size(N),
    create_board(N, Board),
    create_window(Window),
    draw_grid(Window, Board, N),
    Start = pos(1, 1),
    Goal = pos(N, N),
    dfs_path(Start, Goal, Board, N, any_colour, Path),
    path_labels(Path, Labels),
    format('DFS path: ~w~n', [Labels]),
    dfs_path(Start, Goal, Board, N, avoid_green, SafePath),
    path_labels(SafePath, SafeLabels),
    format('Path avoiding green cells: ~w~n', [SafeLabels]),
    animate_path(Window, SafePath, N).

create_board(N, Board) :-
    random_safe_route(N, SafeRoute),
    findall(cell(Row, Col, Colour),
            (between(1, N, Row),
             between(1, N, Col),
             cell_colour(N, Row, Col, SafeRoute, Colour)),
            Board).

random_safe_route(N, Route) :-
    StepsPerDirection is N - 1,
    findall(down, between(1, StepsPerDirection, _), DownSteps),
    findall(right, between(1, StepsPerDirection, _), RightSteps),
    append(DownSteps, RightSteps, Steps),
    random_permutation(Steps, RandomSteps),
    route_from_steps(RandomSteps, pos(1, 1), Route).

route_from_steps([], Position, [Position]).
route_from_steps([Step | Steps], pos(Row, Col), [pos(Row, Col) | Route]) :-
    next_position(Step, Row, Col, NextRow, NextCol),
    route_from_steps(Steps, pos(NextRow, NextCol), Route).

next_position(down, Row, Col, NextRow, Col) :-
    NextRow is Row + 1.
next_position(right, Row, Col, Row, NextCol) :-
    NextCol is Col + 1.

cell_colour(_, 1, 1, _, red) :-
    !.
cell_colour(N, N, N, _, gold) :-
    !.
cell_colour(_, Row, Col, SafeRoute, Colour) :-
    memberchk(pos(Row, Col), SafeRoute),
    !,
    random_member(Colour, [red, blue]).
cell_colour(_, _, _, _, Colour) :-
    random_member(Colour, [green, red, blue]).

create_window(Window) :-
    new(Window, picture('Robot Grid DFS')),
    send(Window, size, size(400, 400)),
    send(Window, open).

draw_grid(Window, Board, N) :-
    cell_size(Size),
    forall(member(cell(Row, Col, Colour), Board),
           draw_cell(Window, Row, Col, Colour, Size)).

draw_cell(Window, Row, Col, Colour, Size) :-
    X is (Col - 1) * Size,
    Y is (Row - 1) * Size,
    send(Window, display, new(Box, box(Size, Size)), point(X, Y)),
    send(Box, fill_pattern, colour(Colour)),
    cell_id(Row, Col, Label),
    new(Text, text(Label)),
    CenterX is X + Size // 2,
    CenterY is Y + Size // 2,
    send(Text, center, point(CenterX, CenterY)),
    send(Window, display, Text).

cell_id(Row, Col, Id) :-
    format(atom(Id), 'R~dC~d', [Row, Col]).

path_labels(Path, Labels) :-
    findall(Label,
            (member(pos(Row, Col), Path), cell_id(Row, Col, Label)),
            Labels).

dfs_path(Start, Goal, Board, N, GreenRule, Path) :-
    depthfirst([], Start, Goal, Board, N, GreenRule, ReversePath),
    reverse(ReversePath, Path).

depthfirst(Visited, Node, Node, _, _, _, [Node | Visited]) :-
    !.
depthfirst(Visited, Node, Goal, Board, N, GreenRule, Path) :-
    adjacent(Node, Next, N),
    \+ member(Next, [Node | Visited]),
    allowed_cell(Board, Next, GreenRule),
    depthfirst([Node | Visited], Next, Goal, Board, N, GreenRule, Path).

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
    cell_size(Size),
    forall(member(pos(Row, Col), Path),
           (mark_cell(Window, Row, Col, Size),
            sleep(0.4))).

mark_cell(Window, Row, Col, Size) :-
    X is (Col - 1) * Size,
    Y is (Row - 1) * Size,
    MarkerX is X + Size - 12,
    MarkerY is Y + Size - 12,
    new(Marker, text('*')),
    send(Marker, center, point(MarkerX, MarkerY)),
    send(Window, display, Marker).
