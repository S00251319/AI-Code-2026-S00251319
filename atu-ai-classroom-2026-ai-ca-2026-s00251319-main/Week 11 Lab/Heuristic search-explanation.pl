% Week 11 self-study: compare heuristic, cost-based, and A* search.
% Run in SWI-Prolog with:
% ?- consult('Heuristic search-explanation.pl').
% ?- run_search_comparison.
%
% Each search prints its frontier before/after expansion and reports the
% solution cost, non-goal path entries expanded, and entries removed from
% the frontier (including the goal). A node reached by different paths may
% therefore be counted more than once.

% Directed, weighted graph. b -> c -> d -> b forms a cycle.
% There are three useful routes from a to g:
%   a -> b -> g       cost 22 (attractive to greedy due to h(g)=0)
%   a -> b -> e -> g  cost 10
%   a -> c -> f -> g  cost 4 (optimal)
s(a, b, 2).
s(a, c, 1).
s(b, e, 4).
s(b, g, 20).
s(b, c, 1).
s(e, g, 4).
s(c, d, 1).
s(c, f, 2).
s(d, b, 1).
s(f, g, 1).

% Admissible estimates: none is greater than the true least remaining cost.
h(a, 4).
h(b, 1).
h(c, 3).
h(d, 3).
h(e, 3).
h(f, 1).
h(g, 0).

start(a).
goal(g).

% Run all three searches on the same graph so their frontier order and results
% can be compared directly.
run_search_comparison :-
    run_search(heuristic),
    run_search(cost),
    run_search(astar).

% Build the first frontier item from the start node. The same search loop is
% reused by all methods; only the priority attached to each path changes.
run_search(Method) :-
    start(Start),
    make_frontier_entry(Method, Start, 0, [Start], InitialEntry),
    keysort([InitialEntry], InitialFrontier),
    format("~n=== ~w search ===~n", [Method]),
    format("Initial frontier:~n", []),
    print_frontier(Method, InitialFrontier),
    search_frontier(Method, InitialFrontier, 0, 0, Result),
    report_result(Method, Result).

% Frontier keys implement the three selection rules:
% heuristic: h(n); cost: g(n); A*: g(n) + h(n).
make_frontier_entry(heuristic, Node, G, Path, Priority-entry(G, Path)) :-
    h(Node, Priority).
make_frontier_entry(cost, _Node, G, Path, G-entry(G, Path)).
make_frontier_entry(astar, Node, G, Path, Priority-entry(G, Path)) :-
    h(Node, H),
    Priority is G + H.

% The frontier is already sorted by its numeric priority, so its head is the
% next path to inspect. A goal is accepted when selected and is not expanded.
% Path-local cycle checking keeps search finite while retaining every simple
% route; with positive costs, an optimal route never needs a repeated node.
search_frontier(_Method, [], Expanded, Removed,
                result(no_path, none, Expanded, Removed)).
search_frontier(Method,
                [Priority-entry(G, ReversePath) | Frontier],
                Expanded, Removed, Result) :-
    ReversePath = [Node | _],
    Removed1 is Removed + 1,
    format("~nIteration ~w: remove ~w (priority=~w, g=~w, path=",
           [Removed1, Node, Priority, G]),
    reverse(ReversePath, Path),
    format("~q) from frontier.~n", [Path]),
    (goal(Node) ->
        Result = result(Path, G, Expanded, Removed1),
        format("Goal reached; no further expansion.~n", [])
    ;
        findall(Entry,
                successor_entry(Method, Node, G, ReversePath, Entry),
                NewEntries),
        append(Frontier, NewEntries, UnsortedFrontier),
        keysort(UnsortedFrontier, NewFrontier),
        Expanded1 is Expanded + 1,
        format("Expand ~w; add ~q.~n", [Node, NewEntries]),
        format("Frontier after iteration ~w:~n", [Removed1]),
        print_frontier(Method, NewFrontier),
        search_frontier(Method, NewFrontier, Expanded1, Removed1, Result)
    ).

% Generate one legal child path. Its g-value adds this edge's cost to the
% cost already paid; a repeated node is rejected to avoid a path-local cycle.
successor_entry(Method, Node, G, ReversePath, Entry) :-
    s(Node, Successor, EdgeCost),
    \+ member(Successor, ReversePath),
    NewG is G + EdgeCost,
    make_frontier_entry(Method, Successor, NewG,
                        [Successor | ReversePath], Entry).

% Show each frontier candidate as Node-Priority-G-Path so it is easy to see
% what the selected search strategy is comparing.
print_frontier(_Method, []) :-
    format("  []~n", []).
print_frontier(Method, Frontier) :-
    Frontier \= [],
    frontier_description(Method, Frontier, Description),
    format("  ~q~n", [Description]).

frontier_description(_Method, [], []).
frontier_description(Method, [Priority-entry(G, ReversePath) | Rest],
                     [Node-Priority-G-Path | Description]) :-
    ReversePath = [Node | _],
    reverse(ReversePath, Path),
    frontier_description(Method, Rest, Description).

% Expanded counts non-goal path entries; Removed also counts the selected
% goal entry. In a tree-style search, separate paths to the same node count
% separately.
report_result(Method, result(Path, Cost, Expanded, Removed)) :-
    Cost \= none,
    format("~w result: path=~q, total edge cost=~w.~n",
           [Method, Path, Cost]),
    format("Non-goal path entries expanded: ~w; frontier entries removed (goal included): ~w.~n",
           [Expanded, Removed]),
    explain_optimality(Method).
report_result(Method, result(no_path, none, Expanded, Removed)) :-
    format("~w found no path. Non-goal path entries expanded: ~w; frontier entries removed: ~w.~n",
           [Method, Expanded, Removed]).

% Greedy can stop at an expensive goal with h=0. Uniform-cost and A* are
% optimal on this graph because costs are positive and h is admissible.
explain_optimality(heuristic) :-
    format("Optimality: not guaranteed; h(n) ignores the cost already paid.~n",
           []).
explain_optimality(cost) :-
    format("Optimality: guaranteed here because all edge costs are positive and the least-g path is selected first.~n",
           []).
explain_optimality(astar) :-
    format("Optimality: guaranteed here because edge costs are positive and h(n) is admissible.~n",
           []).

