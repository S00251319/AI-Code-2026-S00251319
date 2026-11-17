% Nano technology transfer technical report frame.

:- dynamic has_part/2, isa/2.

% Input:
% make_nano_technology_transfer_report.

has_part(report, [author(_A), topic(_T), dday(_D), length(_L)]).
has_part(technical_report, [author(project_leader(T, _A)),
                            topic(T), dday(_D), length(30)]).

isa(technical_report, report).

project_leader('Nano technology transfer', 'Martha Rother').

nano_technology_transfer_test :-
    retractall(has_part(nano_technology_transfer_technical_report, _Slots)),
    retractall(isa(nano_technology_transfer_technical_report, _Report)),
    make_nano_technology_transfer_report,
    listing(has_part/2),
    listing(isa/2).

make_nano_technology_transfer_report :-
    make_frame(technical_report, nano_technology_transfer_technical_report,
               'Nano technology transfer').

make_frame(Ftype, Fname, Topic) :-
    fill_frame(Ftype, Fname, Author, Topic, DueDate, Length),
    assertz(isa(Fname, Ftype)),
    assertz(has_part(Fname, [Author, Topic, DueDate, Length])).

fill_frame(Frame_Type, Frame_Name, Author, Topic, DueDate, Length) :-
    nonvar(Frame_Type),
    nonvar(Frame_Name),
    nonvar(Topic),
    var(Author), project_leader(Topic, Author),
    var(DueDate), getDefaultDueDate(DueDate),
    var(Length), getDefaultLength(Frame_Type, Length),
    notify(Author, Topic, DueDate, Length).

fill_frame(_, _, _, _, _, _) :-
    write('Report must have a name, type and topic').

getDefaultLength(Frame_Type, Length) :-
    has_part(Frame_Type, [_, _, _, length(Length)]).

getDefaultDueDate(DueDate) :-
    get_time(Stamp),
    stamp_date_time(Stamp, DateTime, local),
    date_time_value(month, DateTime, MM),
    MM =< 4,
    DueDate = 'June 30'.

getDefaultDueDate(DueDate) :-
    get_time(Stamp),
    stamp_date_time(Stamp, DateTime, local),
    date_time_value(month, DateTime, MM),
    MM > 4,
    DueDate = 'Sept. 30'.

notify(A, T, D, L) :-
    write('Dear '), write(A), nl,
    write('A report on  '), write(T), write(' is due from you '), nl,
    write('by '), write(D), write('. Length is '), write(L), write(' pages. '), nl.