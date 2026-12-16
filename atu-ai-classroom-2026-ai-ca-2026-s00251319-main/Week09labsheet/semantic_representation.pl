% Semantic network representation for the given graph.

% "Write a set of triples that will support the given semantic networks"
isa(cat, mammal).
isa(mammal, animal).
isa(bird, animal).
isa(tom, cat).

likes(cat, cream).
is_coloured(tom, ginger).
is_owned_by(tom, john).
caught(tom, bird).
sat_on(cat, mat).
has(mammal, fur).

% "Construct a rule that will prove Tom caught an animal"
caught_animal(individual) :-
    caught(individual, Animal),
    isa(Animal, animal).

% Query: ?- caught_animal(tom).
% Proof: caught(tom, bird), and isa(bird, animal). Therefore, caught_animal(tom) is true.

