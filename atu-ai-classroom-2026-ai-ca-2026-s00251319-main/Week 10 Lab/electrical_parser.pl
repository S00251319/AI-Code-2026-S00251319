% parse_electrical()
%  Checks if Words form a complete electrical sentence.
parse_electrical(Words) :-
     electrical_sentence(Words,[]).

% A sentence consists of a noun phrase followed by a verb phrase.
electrical_sentence(Words,Rest) :-
     electrical_noun_phrase(Words,AfterNounPhrase),
     electrical_verb_phrase(AfterNounPhrase,Rest).

% Noun phrases used in the electrical sentences.
electrical_noun_phrase([the,plug|Rest],Rest).
electrical_noun_phrase([the,socket|Rest],Rest).
electrical_noun_phrase([the,outside,power|Rest],Rest).
electrical_noun_phrase([all,the,wires|Rest],Rest).

% A wire noun phrase must end with a number.
electrical_noun_phrase([wire,Number|Rest],Rest) :-
     electrical_number(Number).

% A verb phrase can describe a connection or say that the wires are good.
electrical_verb_phrase([is,connected,to|Rest],Remaining) :-
     electrical_noun_phrase(Rest,Remaining).

electrical_verb_phrase([are,good|Rest],Rest).

% Numbers used to identify wires.
electrical_number(one).
electrical_number(two).

% check_electrical(+Words)
%  Reports whether Words are accepted or rejected.

% If the sentence matches the parser rules, answer "Accepted."
check_electrical(Words) :-
     parse_electrical(Words),
     !,
     write('Accepted.'),
     nl.

% If the sentence does not match the parser rules, answer "Rejected."
check_electrical(_) :-
     write('Rejected.'),
     nl.