:- consult('kb.pl').

print_products :-
    nl, write('--- Produtos Disponíveis ---'), nl,
    forall(product(Id, Name, Cat, Price, Stock),
           format('~w) ~w (~w) - R$~2f - estoque: ~w~n',
                  [Id, Name, Cat, Price, Stock])),
    nl.

add_to_cart :-
    print_products,
    write('Digite o id do produto: '),
    read(Pid),
    (   product(Pid, Name, _, _, _)
    ->  write('Quantidade: '),
        read(Qty),
        (   integer(Qty), Qty > 0
        ->  retractall(cart_item(Pid, _)),
            assert(cart_item(Pid, Qty)),
            format('Adicionado ~w qty ~w ao carrinho.~n', [Name, Qty])
        ;   write('Quantidade inválida.~n')
        )
    ;   write('Produto inválido.~n')
    ).

view_cart :-
    nl, write('--- Carrinho ---'), nl,
    (   cart_item(_, _)
    ->  forall(cart_item(P, Q),
            ( product(P, Name, Cat, Price, _),
              Total is Price * Q,
              format('id ~w - ~w | cat: ~w | R$~2f x ~w = R$~2f~n',
                     [P, Name, Cat, Price, Q, Total])
            ))
    ;   write('Carrinho vazio.~n')
    ),
    nl.

apply_coupon :-
    write('Digite cupom (ou none): '),
    read(C),
    (C == none -> true ; assert(observation(user_coupon, C))).

clear_cart :-
    retractall(cart_item(_, _)),
    retractall(observation(user_coupon, _)),
    write('Carrinho limpo.~n').

checkout_flow :-
    (   cart_item(_, _)
    ->  apply_coupon,
        checkout_result(Map),
        get_dict(subtotal, Map, Sub),
        get_dict(bulk_discount, Map, BulkDisc),
        get_dict(coupon_discount, Map, CouponDisc),
        get_dict(tax, Map, Tax),
        get_dict(shipping, Map, Ship),
        get_dict(total, Map, Total),

        nl, write('--- RESUMO ---'), nl,
        format('Subtotal........ R$~2f~n', [Sub + BulkDisc]),
        format('Desconto volume. -R$~2f~n', [BulkDisc]),
        format('Cupom.......... -R$~2f~n', [CouponDisc]),
        format('Impostos.......  R$~2f~n', [Tax]),
        format('Frete..........  R$~2f~n', [Ship]),
        format('TOTAL.......... R$~2f~n', [Total]),
        nl,
        write('Regras acionadas:'), nl,
        forall(rule_fired(R), (write('- '), write(R), nl))
    ;   write('Carrinho vazio.~n')
    ).

menu_loop :-
    nl,
    write('====================================='), nl,
    write(' SISTEMA CARRINHO E-COMMERCE'), nl,
    write(' Desenvolvido por: Carlos Eduardo N. Oliveira'), nl,
    write('====================================='), nl,
    write('1 - Ver produtos'), nl,
    write('2 - Adicionar item'), nl,
    write('3 - Ver carrinho'), nl,
    write('4 - Checkout'), nl,
    write('5 - Limpar carrinho'), nl,
    write('6 - Sair'), nl,
    write('Escolha: '),
    read(Opt),
    execute_option(Opt).

execute_option(1) :- print_products, menu_loop.
execute_option(2) :- add_to_cart, menu_loop.
execute_option(3) :- view_cart, menu_loop.
execute_option(4) :- checkout_flow, menu_loop.
execute_option(5) :- clear_cart, menu_loop.
execute_option(6) :- write('Saindo...'), nl.
execute_option(_) :- write('Opção inválida.'), nl, menu_loop.
