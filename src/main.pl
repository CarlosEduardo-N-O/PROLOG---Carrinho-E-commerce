% main.pl
:- consult('kb.pl').
:- consult('rules.pl').
:- consult('ui.pl').
:- consult('explain.pl').

:- initialization(start).

start :-
    menu_loop.
