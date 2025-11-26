% explain.pl
:- consult('kb.pl').

show_explanation :-
    nl, write('--- Trilha de Regras (explicação) ---'), nl,
    ( findall(_, rule_fired(_), L), L \= [] ->
        forall(rule_fired(R), (write('- '), write(R), nl))
    ; write('Nenhuma regra foi registrada.') ),
    nl.
