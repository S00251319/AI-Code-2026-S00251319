%  A sentence is either a statement or a question.
sentence --> statement.
sentence --> question.

% A statement has a noun phrase followed by a verb phrase.
statement --> noun_phrase, verb_phrase.

% A noun phrase is one of the subjects in the sentence list.
noun_phrase --> subject.

% A verb phrase can describe a subject or an action.
verb_phrase --> [is,a], noun.
verb_phrase --> [is,an], noun.
verb_phrase --> [sleeps].
verb_phrase --> [flies].
verb_phrase --> [thinks].
verb_phrase --> [boils].

% A question starts with "does", followed by a subject and verb.
question --> [does], subject, base_verb.

% Subjects used in the sentence list.
subject --> [fido].
subject --> [tweety].
subject --> [socrates].
subject --> [lassie].
subject --> [tom].
subject --> [water].

% Nouns used to describe the subjects.
noun --> [dog].
noun --> [bird].
noun --> [man].
noun --> [collie].
noun --> [artist].

% Base verbs used in questions.
base_verb --> [sleep].
base_verb --> [fly].
base_verb --> [think].
base_verb --> [boil].

% parse_sentence(+Text)
%  Succeeds if Text is accepted by the grammar.

parse_sentence(Text) :-
     sentence_tokens(Text,Tokens),
     phrase(sentence,Tokens).

% check_sentence(+Text)
%  Reports whether Text is accepted or rejected.

% If sentence is accepted by the grammar, answer "Accepted."
check_sentence(Text) :-
     parse_sentence(Text),
     !,
     write('Accepted: '),
     writeln(Text).

% If sentence is not accepted by the grammar, answer "Rejected."
check_sentence(Text) :-
     write('Rejected: '),
     writeln(Text).

% sentence_tokens(+Text,-Tokens)
%  Converts Text to lower-case words and removes punctuation.

sentence_tokens(Text,Tokens) :-
     ( string(Text) ->
          Input = Text
     ;
          atom_string(Text,Input)
     ),
     string_lower(Input,Lower),
     split_string(Lower," \t\n,!?."," \t\n,!?.",Words),
     maplist(atom_string,Tokens,Words).

% example_sentences(-Sentences)
%  The Week 10 sentences to test against the grammar.

example_sentences([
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

% check_examples
%  Parses and reports each example sentence.

check_examples :-
     example_sentences(Sentences),
     check_sentences(Sentences).

check_sentences([]).
check_sentences([Sentence|Rest]) :-
     check_sentence(Sentence),
     check_sentences(Rest).
