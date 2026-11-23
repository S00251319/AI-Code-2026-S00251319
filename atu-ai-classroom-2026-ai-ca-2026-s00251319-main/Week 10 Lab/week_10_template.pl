sentences([
    "fido is a dog",
    "tweety is a bird",
    "socrates is a man",
    "lassie is a collie",
    "tom is an artist",
    "does fido sleep?",
    "does tweety fly?",
    "fido sleeps",
    "tweety flies",
    "socrates thinks",
    "water boils",
    "does socrates think?",
    "does water boil?"
]).

% Check a fact against the statements in the list.
known_fact(Fact) :-
     sentences(Sentences),
     member(Sentence,Sentences),
     tokenize(Sentence,Words),
     sentence_fact(Words,Fact),
     !.

% Convert a sentence into a fact.
sentence_fact([X,is,a,Y],Fact) :-
     Fact =.. [Y,X].

% Same but for "an" instead of "a"
sentence_fact([X,is,an,Y],Fact) :-
     Fact =.. [Y,X].

% Remove ending s to make word singular and convert to a fact.
sentence_fact([X,Y],Fact) :-
     remove_s(Y,Y1),
     Fact =.. [Y1,X].

% If it is a statement, it is checked against the sentence list.
process([X,is,a,Y]) :-
     !,
     Fact =.. [Y,X],
     note(Fact).
% Same but for "an" instead of "a"
process([X,is,an,Y]) :-
     !,
     process([X,is,a,Y]).

% If it is a question(query), it is checked against the sentence list.
process([is,X,a,Y]) :-
     !,
     Query =.. [Y,X],
     check(Query).
% Same but for "an" instead of "a"
process([is,X,an,Y]) :-
     !,
     process([is,X,a,Y]).

% Same but for "does" instead of "is"
process([does,X,Y]) :-
     !,
     Query =.. [Y,X],
     check(Query).

% Remove ending s to make word singular.
process([X,Y]) :-
     remove_s(Y,Y1),
     !,
     Fact =.. [Y1,X],
     note(Fact).


process([X,are,Y]) :-
     remove_s(X,X1),
     remove_s(Y,Y1),
     !,
     Head =.. [Y1,Z],
     Tail =.. [X1,Z],
     note((Head :- Tail)).

process([X,Y]) :-
     remove_s(X,X1),
     \+ remove_s(Y,_),
     !,
     Head =.. [Y,Z],
     Tail =.. [X1,Z],
     note((Head :- Tail)).

% If sentence does not meet any of the above patterns
process(_) :-
     write('I do not understand.'),
     nl.


% Remove ending s from a word to make it singular.
remove_s(X,X1) :-
     atom_codes(X,XList),
     remove_s_list(XList,X1List),
     atom_codes(X1,X1List).

remove_s_list([115],[]) :-
     !.

remove_s_list(List,NewList) :-
     append(Prefix,[105,101,115],List),
     Prefix \= [],
     append(Prefix,[121],NewList),
     !.

remove_s_list(List,NewList) :-
     append(Prefix,[115],List),
     Prefix \= [],
     NewList = Prefix.

% check(+Query)
%  Check Query against the sentence list and report the result.

% If question is true, answer "Yes."
check(Query) :-
     known_fact(Query),
     !,
     write('Yes.'),
     nl.
% If question is false, answer "No."
check(_) :-
     write('No.'),
     nl.

% If statement is in the sentence list, answer "True."
note(Fact) :-
     known_fact(Fact),
     !,
     write('True.'),
     nl.
% If statement is not in the sentence list, answer "False."
note(_) :-
     write('False.'),
     nl.

% Convert a sentence into a list of words. Remove punctuation and convert to lower case.
tokenize(S,Tokens) :-
     split_string(S, " \t\n,!?.", " \t\n,!?.", Parts),
     maplist(part_to_atom,Parts,Tokens).

part_to_atom(Part,Atom) :-
     string_lower(Part,Lower),
     atom_string(Atom,Lower).

% Process the list of sentences, one by one.
run_sentences :-
    sentences(Sentences),
    process_sentence(Sentences).

process_sentence([]).
process_sentence([Sentence|Rest]) :-
    write('> '),
    writeln(Sentence),
    tokenize(Sentence,Words),
    process(Words),
    process_sentence(Rest).

% To run all sentences, type "start." in prolog.
start :-
    write("Week 10 Lab Ex1"), nl,
    run_sentences.