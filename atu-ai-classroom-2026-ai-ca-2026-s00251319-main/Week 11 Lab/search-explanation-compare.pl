% Compare greedy best-first, cost-based (uniform-cost), and A* search on a
% second graph. Run in SWI-Prolog with:
% ?- consult('search-explanation-compare.pl').
% ?- run_search_comparison.
%
% DATA STRUCTURES
% - The directed weighted graph is a set of s(From, To, EdgeCost) facts.
% - The heuristic table is a set of h(Node, EstimatedCostToGoal) facts.
% - Each frontier is an ordered list of Priority-entry(GCost, ReversePath).
%   Priority is h for greedy, g for uniform-cost, and g+h for A*.
% - A path is a list of visited nodes stored in reverse order. New nodes can
%   be prepended cheaply; reverse/2 makes the route readable for output.
% - The search counters are integers: non-goal path entries expanded and all
%   frontier entries removed (including the goal).
% - A result is result(Path, TotalCost, ExpandedCount, RemovedCount).
%
% Repeated nodes are excluded from an individual path, so the cycle cannot
% make any search loop forever. Different paths to the same node are retained.

% Directed edges and positive travel costs.
% a -> b -> c -> a is a directed cycle.
% A cheap route exists: s -> b -> c -> z costs 1 + 1 + 2 = 4.
% Greedy will prefer s -> a -> z, which costs 2 + 8 = 10.
% Edge direction matters: s(From, To, Cost) permits travel from From to To.
s(s, a, 2).
s(s, b, 1).
s(a, z, 8).
s(a, c, 2).
s(a, b, 1).
s(b, d, 2).
s(b, c, 1).
s(c, z, 2).
s(c, a, 1).
s(d, z, 4).

% Admissible estimates: h(n) never exceeds the true least remaining cost.
% For example, h(b)=3 equals the actual cheapest b-to-z route (b -> c -> z).
h(s, 4).
h(a, 1).
h(b, 3).
h(c, 2).
h(d, 4).
h(z, 0).

start(s).
goal(z).

% Run each strategy from the same start node and compare its selected path.
run_search_comparison :-
    run_search(greedy),
    run_search(uniform_cost),
    run_search(astar).

% Start each run with g=0 and a path containing only the start node. keysort/2
% is used even for this one-item frontier because later frontiers use it too.
run_search(Method) :-
    start(Start),
    make_frontier_entry(Method, Start, 0, [Start], InitialEntry),
    keysort([InitialEntry], InitialFrontier),
    format("~n=== ~w search ===~n", [Method]),
    format("Initial frontier:~n", []),
    print_frontier(InitialFrontier),
    search_frontier(Method, InitialFrontier, 0, 0, Result),
    report_result(Method, Result).

% The pair's first field is the value minimized when choosing a path:
% greedy uses estimated remaining cost only, uniform-cost uses paid cost, and
% A* combines paid and estimated remaining costs.
make_frontier_entry(greedy, Node, G, Path, H-entry(G, Path)) :-
    h(Node, H).
make_frontier_entry(uniform_cost, _Node, G, Path, G-entry(G, Path)).
make_frontier_entry(astar, Node, G, Path, F-entry(G, Path)) :-
    h(Node, H),
    F is G + H.

% Since each frontier is sorted by priority, take its head. The recursive
% counters distinguish paths expanded from entries removed, including goal.
search_frontier(_Method, [],
                Expanded, Removed,
                result(no_path, none, Expanded, Removed)).
search_frontier(Method,
                [Priority-entry(G, ReversePath) | Frontier],
                Expanded, Removed, Result) :-
    ReversePath = [Node | _],
    Removed1 is Removed + 1,
    reverse(ReversePath, Path),
    format("~nIteration ~w: select ~w (priority=~w, g=~w), path=~q.~n",
           [Removed1, Node, Priority, G, Path]),
    (goal(Node) ->
        Result = result(Path, G, Expanded, Removed1),
        format("Goal selected; stop without expanding it.~n", [])
    ;
        findall(Entry,
                successor_entry(Method, Node, G, ReversePath, Entry),
                NewEntries),
        append(Frontier, NewEntries, UnsortedFrontier),
        keysort(UnsortedFrontier, NewFrontier),
        Expanded1 is Expanded + 1,
        format("Expand ~w; generated entries: ~q.~n", [Node, NewEntries]),
        format("Frontier after iteration ~w:~n", [Removed1]),
        print_frontier(NewFrontier),
        search_frontier(Method, NewFrontier, Expanded1, Removed1, Result)
    ).

% Find a directed outgoing edge, reject only cycles within this candidate
% path, and construct the child's accumulated-cost and priority record.
successor_entry(Method, Node, G, ReversePath, Entry) :-
    s(Node, Successor, EdgeCost),
    \+ member(Successor, ReversePath),
    NewG is G + EdgeCost,
    make_frontier_entry(Method, Successor, NewG,
                        [Successor | ReversePath], Entry).

% Convert internal entries to readable Node-Priority-G-Path terms before
% displaying the frontier; this does not change the stored search records.
print_frontier([]) :-
    format("  []~n", []).
print_frontier(Frontier) :-
    Frontier \= [],
    frontier_description(Frontier, Description),
    format("  ~q~n", [Description]).

frontier_description([], []).
frontier_description([Priority-entry(G, ReversePath) | Rest],
                     [Node-Priority-G-Path | Description]) :-
    ReversePath = [Node | _],
    reverse(ReversePath, Path),
    frontier_description(Rest, Description).

% The search is tree-style rather than graph-style: it keeps distinct paths
% to a node, so expansion counts refer to path entries, not unique nodes.
report_result(Method, result(Path, Cost, Expanded, Removed)) :-
    Cost \= none,
    format("~w solution: path=~q, total edge cost=~w.~n",
           [Method, Path, Cost]),
    format("Non-goal path entries expanded: ~w; entries removed (goal included): ~w.~n",
           [Expanded, Removed]),
    explain_optimality(Method).
report_result(Method, result(no_path, none, Expanded, Removed)) :-
    format("~w found no path. Non-goal path entries expanded: ~w; entries removed: ~w.~n",
           [Method, Expanded, Removed]).

% Greedy ignores the cost already paid, while the other two methods use it.
% With positive edges, uniform-cost is optimal; admissible h makes A* optimal.
explain_optimality(greedy) :-
    format("Optimality: not guaranteed; greedy minimizes h and ignores g.~n",
           []).
explain_optimality(uniform_cost) :-
    format("Optimality: guaranteed for this finite positive-cost graph; the least-g path is selected first.~n",
           []).
explain_optimality(astar) :-
    format("Optimality: guaranteed here because edge costs are positive and h is admissible.~n",
           []).
