% AI Assessment 2026 - R2D2 environment representation.
% Load with SWI-Prolog: ?- [ai_robot].
%
% Assignment progress:
% 1. Environment facts, meta-rules, and the meta-interpreter are represented.
% 2. Door states are listed below; edit open/closed in door_state/3.
% 3. Corridor and room connectivity is defined by the connected/3 rules.
% 4. Key room, locked-door, and master-key rules are represented.
% 5. Pauls office (r101) is in the scenario facts below.
% 6. Robot R2D2 is in the scenario facts below.
% 7. Coffee machine/canteen facts and the CC118 connection are below.
% 8. Start position, charging station, empty inventory, and known locations
%    are represented in the scenario facts below.
% 9. Initial power, costs, and the stay-open assumption are represented.
% 11. Movement costs 4 amps; feasible alternative routes are compared below.
% 10. Task execution and per-step console reporting are implemented below.
% Natural-language command handling is also still unimplemented.

% Define the meta-rule operator used by the assessment example notation.
:- op(950, xfx, <-).
:- discontiguous (<-)/2.

% Part 3: corridor connectivity, following the supplied connected/3 format.
% Corridor links are open in the initial layout.
% South Corridor
connected(c0, cs1, open) <- true.
connected(cs1, c101, open) <- true.
connected(c101, c103, open) <- true.
connected(c103, c105, open) <- true.
connected(c105, c107, open) <- true.
connected(c107, c109, open) <- true.
connected(c109, c111, open) <- true.

% West Corridor
connected(c109, c113, open) <- true.
connected(c113, c115, open) <- true.
connected(c115, c117, open) <- true.
connected(c117, c118, open) <- true.
connected(c118, cc118, open) <- true.
% Part 7: the canteen and coffee-machine location are connected to CC118.
connected(canteen, cc118, open) <- true.

% North Corridor
connected(c118, c119, open) <- true.
connected(c119, c121, open) <- true.
connected(c121, c123, open) <- true.
connected(c123, c125, open) <- true.
connected(c125, c127, open) <- true.
connected(c127, c129, open) <- true.
connected(c129, c131, open) <- true.

% East Corridor
connected(c131, c132, open) <- true.
connected(c132, c133, open) <- true.
connected(c133, c0, open) <- true.

% Part 2: each room door has an explicit open or closed state.
% r117 is always open. All other represented doors start closed and locked.
meta_fact(door_state(r101, c101, closed)).
meta_fact(door_state(r103, c103, closed)).
meta_fact(door_state(r105, c105, closed)).
meta_fact(door_state(r107, c107, closed)).
meta_fact(door_state(r109, c109, closed)).
meta_fact(door_state(r111, c111, closed)).
meta_fact(door_state(r113, c113, closed)).
meta_fact(door_state(r115, c115, closed)).
meta_fact(door_state(r117, c117, open)).

% Edit the status argument in door_state/3 above to open or closed.
% door_status/2 is derived from that single editable door list.

% Parts 5-8: scenario facts for the office, robot, coffee, key, and start state.
meta_fact(robot(r2d2)).
meta_fact(initial_location(r2d2, c0)).
meta_fact(charging_station(c0)).
meta_fact(initial_inventory(r2d2, [])).
meta_fact(key_item(master_key)).
meta_fact(key_location(master_key, r117)).
meta_fact(coffee_machine(canteen)).
meta_fact(coffee_location(canteen)).
meta_fact(paul_office(r101)).
% Part 9: R2D2 power supply and action costs, in amps.
meta_fact(initial_power(r2d2, 150)).
meta_fact(open_door_cost(3)).
meta_fact(unlock_door_cost(2)).
% Parts 9 and 11: movement between locations costs 4 amps.
meta_fact(move_cost(4)).
% An unlocked door is not closed again during the task.
meta_fact(unlocked_doors_stay_open(true)).

% Part 8: R2D2 knows the locations needed for its later tasks.
meta_fact(robot_knows(r2d2, coffee_location(canteen))).
meta_fact(robot_knows(r2d2, key_location(master_key, r117))).

% Part 4: a closed door is locked and requires a key. The key rules below
% describe which key opens it; Part 10 performs the opening action.
% The master key opens every represented locked door.
key_room(r117) <- true.
locked_door(Room) <-
    door_status(Room, closed).
requires_key(Room) <-
    locked_door(Room).
key_opens(master_key, Room) <-
    locked_door(Room).

% connected_to/2 follows the supplied rules: open connections are traversable
% in either direction. Room-door connections derive from the editable states.
connected(Room, Corridor, open) <-
    door_state(Room, Corridor, open).
connected_to(Pos1, Pos2) <-
    connected(Pos1, Pos2, open).
connected_to(Pos2, Pos1) <-
    connected(Pos1, Pos2, open).
door_status(Room, Status) <-
    door_state(Room, _Corridor, Status).

% Part 1: a small meta-interpreter for conjunctions, rules, and represented facts.
meta_prove(true).
meta_prove((First, Rest)) :-
    !,
    meta_prove(First),
    meta_prove(Rest).
meta_prove(execute_task(Task)) :-
    !,
    run_task(Task).
meta_prove(Goal) :-
    (Goal <- Body),
    meta_prove(Body).
meta_prove(Goal) :-
    meta_fact(Goal).

% Part 10 task goal; the meta-interpreter dispatches execute_task/1 to the
% state-threaded task runner below.
task(get_key_and_deliver_coffee) <-
    execute_task(get_key_and_deliver_coffee).

% Part 10: state is explicit and threaded through each action.
% robot_state(Position, Power, Inventory, OpenRooms, ActionHistory).
initial_robot_state(robot_state(Position, Power, Inventory, OpenRooms, [])) :-
    meta_prove(initial_location(r2d2, Position)),
    meta_prove(initial_power(r2d2, Power)),
    meta_prove(initial_inventory(r2d2, Inventory)),
    findall(Room, meta_prove(door_status(Room, open)), OpenRooms).

room_door(r101, c101).
room_door(r103, c103).
room_door(r105, c105).
room_door(r107, c107).
room_door(r109, c109).
room_door(r111, c111).
room_door(r113, c113).
room_door(r115, c115).
room_door(r117, c117).

% Find legal adjacent positions. The always-open key room is enterable without
% a key; other closed rooms require the master key and are opened on entry.
robot_neighbour(From, To, _OpenRooms, _Inventory) :-
    meta_prove(connected(From, To, open)).
robot_neighbour(From, To, _OpenRooms, _Inventory) :-
    meta_prove(connected(To, From, open)).
robot_neighbour(From, To, OpenRooms, Inventory) :-
    room_door(Room, Corridor),
    (From = Room, To = Corridor ; From = Corridor, To = Room),
    (Room = r117
    ; member(Room, OpenRooms)
    ; member(master_key, Inventory)).

% Enumerate all simple routes (no repeated locations), then retain those the
% robot can afford. Each candidate includes movement and any door-opening cost.
find_feasible_routes(Start, Goal, Power, OpenRooms, Inventory, Options) :-
    findall(Route,
            find_simple_robot_route(Start, Goal, OpenRooms, Inventory,
                                    [Start], Route),
            Routes0),
    sort(Routes0, Routes),
    findall(Cost-Route,
            (member(Route, Routes),
             robot_route_cost(Route, OpenRooms, Inventory, Cost),
             Cost =< Power),
            UnsortedOptions),
    keysort(UnsortedOptions, Options),
    Options \= [].

find_simple_robot_route(Current, Goal, _OpenRooms, _Inventory, Visited,
                        Route) :-
    Current = Goal,
    reverse(Visited, Route).
find_simple_robot_route(Current, Goal, OpenRooms, Inventory, Visited, Route) :-
    robot_neighbour(Current, Next, OpenRooms, Inventory),
    \+ member(Next, Visited),
    find_simple_robot_route(Next, Goal, OpenRooms, Inventory,
                            [Next | Visited], Route).

robot_route_cost([_Location], _OpenRooms, _Inventory, 0).
robot_route_cost([_From, To | Rest], OpenRooms, Inventory, TotalCost) :-
    meta_prove(move_cost(MoveCost)),
    (room_door(To, _Corridor),
     \+ member(To, OpenRooms) ->
        member(master_key, Inventory),
        meta_prove(unlock_door_cost(UnlockCost)),
        meta_prove(open_door_cost(OpenCost)),
        DoorCost is UnlockCost + OpenCost
    ;
        DoorCost = 0
    ),
    robot_route_cost([To | Rest], OpenRooms, Inventory, RemainingCost),
    TotalCost is MoveCost + DoorCost + RemainingCost.

print_route_options([]).
print_route_options([Cost-Route | Rest]) :-
    format("  Alternative route: ~w; estimated cost: ~w amps.~n",
           [Route, Cost]),
    print_route_options(Rest).

% Opening a locked door consumes both the unlock and open costs. The open-room
% list carries this change forward so the door remains open for later moves.
prepare_room_door(Room,
                  robot_state(Position, Power, Inventory, OpenRooms, History),
                  robot_state(Position, Power, Inventory, OpenRooms, History)) :-
    member(Room, OpenRooms),
    !.
prepare_room_door(Room,
                  robot_state(Position, Power, Inventory, OpenRooms, History),
                  NewState) :-
    room_door(Room, _Corridor),
    member(master_key, Inventory),
    meta_prove(unlock_door_cost(UnlockCost)),
    meta_prove(open_door_cost(OpenCost)),
    TotalCost is UnlockCost + OpenCost,
    Power >= TotalCost,
    NewPower is Power - TotalCost,
    append(OpenRooms, [Room], NewOpenRooms),
    append(History, [open_door(Room, TotalCost)], NewHistory),
    format("Step: R2D2 unlocks and opens ~w (cost ~w amps).~n",
           [Room, TotalCost]),
    NewState = robot_state(Position, NewPower, Inventory,
                           NewOpenRooms, NewHistory).

move_robot(Next,
           robot_state(Position, Power, Inventory, OpenRooms, History),
           robot_state(Next, NewPower, Inventory, OpenRooms, NewHistory)) :-
    meta_prove(move_cost(MoveCost)),
    Power >= MoveCost,
    NewPower is Power - MoveCost,
    append(History, [move(Position, Next, MoveCost)], NewHistory),
    format("Step: R2D2 moves from ~w to ~w (cost ~w amp).~n",
           [Position, Next, MoveCost]).

follow_robot_route([], State, State).
follow_robot_route([Next | Rest], State, FinalState) :-
    (room_door(Next, _Corridor) ->
        prepare_room_door(Next, State, DoorReadyState)
    ; DoorReadyState = State),
    move_robot(Next, DoorReadyState, MoveState),
    follow_robot_route(Rest, MoveState, FinalState).

goto_location(Destination,
              robot_state(Position, Power, Inventory, OpenRooms, History),
              FinalState) :-
    find_feasible_routes(Position, Destination, Power,
                         OpenRooms, Inventory, Options),
    Options = [BestCost-Route | _],
    length(Options, AlternativeCount),
    format("Plan: ~w feasible route(s) from ~w to ~w.~n",
           [AlternativeCount, Position, Destination]),
    print_route_options(Options),
    format("Selected lowest-cost route (~w amps): ~w.~n",
           [BestCost, Route]),
    Route = [_CurrentPosition | RemainingRoute],
    follow_robot_route(RemainingRoute,
                       robot_state(Position, Power, Inventory,
                                   OpenRooms, History),
                       FinalState),
    !.
goto_location(Destination, _State, failed) :-
    format("Task step failed: no route to ~w (or insufficient power).~n",
           [Destination]).

collect_master_key(
        robot_state(r117, Power, Inventory, OpenRooms, History),
        robot_state(r117, Power, NewInventory, OpenRooms, NewHistory)) :-
    \+ member(master_key, Inventory),
    append(Inventory, [master_key], NewInventory),
    append(History, [collect_key(master_key)], NewHistory),
    format("Step: R2D2 collects the master key in r117.~n", []).

collect_master_key(
        robot_state(r117, Power, Inventory, OpenRooms, History),
        robot_state(r117, Power, Inventory, OpenRooms, History)) :-
    member(master_key, Inventory),
    format("Step: R2D2 already has the master key.~n", []).

collect_coffee(
        robot_state(canteen, Power, Inventory, OpenRooms, History),
        robot_state(canteen, Power, NewInventory, OpenRooms, NewHistory)) :-
    \+ member(coffee, Inventory),
    append(Inventory, [coffee], NewInventory),
    append(History, [collect_coffee(canteen)], NewHistory),
    format("Step: R2D2 collects coffee from the canteen machine.~n", []).

deliver_coffee(
        robot_state(r101, Power, Inventory, OpenRooms, History),
        robot_state(r101, Power, RemainingInventory, OpenRooms, NewHistory)) :-
    select(coffee, Inventory, RemainingInventory),
    append(History, [deliver_coffee(r101)], NewHistory),
    format("Step: R2D2 delivers the coffee to Paul's office, r101.~n", []).

run_task(get_key_and_deliver_coffee) :-
    format("~nTask started: get the key, collect coffee, deliver it to Paul.~n",
           []),
    initial_robot_state(InitialState),
    (goto_location(r117, InitialState, KeyRoomState),
     KeyRoomState \= failed,
     collect_master_key(KeyRoomState, KeyState),
     goto_location(canteen, KeyState, CanteenState),
     CanteenState \= failed,
     collect_coffee(CanteenState, CoffeeState),
     goto_location(r101, CoffeeState, OfficeState),
     OfficeState \= failed,
     deliver_coffee(OfficeState, FinalState),
     FinalState = robot_state(Position, Power, Inventory, OpenRooms, History)
    ->
     format("Task complete. Position: ~w; power remaining: ~w amps.~n",
            [Position, Power]),
     format("Inventory: ~w; open rooms: ~w.~n", [Inventory, OpenRooms]),
     format("Action history: ~w~n", [History])
    ;
     format("Task failed before delivery could be completed.~n", [])
    ).
run_task(UnsupportedTask) :-
    format("Unsupported task: ~w.~n",
           [UnsupportedTask]),
    fail.



% Example queries:
% ?- meta_prove(connected_to(c0, cs1)).
% ?- meta_prove(connected_to(cs1, c0)).
% ?- meta_prove(connected_to(canteen, cc118)).
% ?- meta_prove(connected_to(r117, c117)).
% ?- meta_prove(connected_to(r101, c101)). % false: the door is initially closed
% ?- meta_prove(door_status(r117, open)).
% ?- meta_prove(key_room(r117)).
% ?- meta_prove(requires_key(r101)).
% ?- meta_prove(key_opens(master_key, r101)).
% ?- meta_prove(requires_key(r117)). % false: the key room is always open
% ?- meta_prove(initial_location(r2d2, c0)).
% ?- meta_prove(initial_inventory(r2d2, [])).
% ?- meta_prove(unlocked_doors_stay_open(true)).
% ?- meta_prove(robot_knows(r2d2, coffee_location(canteen))).
% ?- meta_prove(robot_knows(r2d2, key_location(master_key, r117))).
% ?- meta_prove(task(get_key_and_deliver_coffee)).
% ?- meta_prove(move_cost(4)).
