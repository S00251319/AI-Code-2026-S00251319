% File WIRE_NLP.PL
% A compact DCG grammar for electrical sentences.

% A sentence has matching singular or plural noun and verb phrases.
wire_sentence --> wire_singular_noun_phrase, wire_singular_verb_phrase.
wire_sentence --> wire_plural_noun_phrase, wire_plural_verb_phrase.

% Noun phrases map determiners, nouns, numbers and prepositions.
wire_noun_phrase --> wire_singular_noun_phrase.
wire_noun_phrase --> wire_plural_noun_phrase.

wire_singular_noun_phrase --> wire_determiner, wire_singular_noun.
wire_singular_noun_phrase --> wire_singular_noun, wire_number.
wire_singular_noun_phrase -->
    wire_determiner, wire_outside_preposition, wire_singular_noun.

wire_plural_noun_phrase --> wire_all, wire_determiner, wire_plural_noun.

% Verb phrases use the matching singular or plural copula.
wire_singular_verb_phrase -->
    wire_singular_copula, wire_verb, wire_preposition, wire_noun_phrase.
wire_plural_verb_phrase --> wire_plural_copula, wire_good.

% Terminal vocabulary.
wire_determiner --> [the].

% 
wire_singular_noun --> [plug].
wire_singular_noun --> [socket].
wire_singular_noun --> [wire].
wire_singular_noun --> [power].

wire_plural_noun --> [wires].
wire_number --> [one].
wire_number --> [two].
wire_all --> [all].
wire_singular_copula --> [is].
wire_plural_copula --> [are].
wire_verb --> [connected].
wire_preposition --> [to].
wire_outside_preposition --> [outside].
wire_good --> [good].
