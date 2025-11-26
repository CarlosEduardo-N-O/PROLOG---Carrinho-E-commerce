:- consult('kb.pl').

% limpar regras disparadas antes de cada avaliação
clear_rules :- retractall(rule_fired(_)).

% -----------------------------
% REGRAS
% -----------------------------

% R1: Estoque insuficiente
rule(stock_error(ProductID, ReqQty)) :-
    product(ProductID, Name, _, _, Stock),
    ReqQty > Stock,
    format(atom(M), 'R1 - Estoque insuficiente para ~w (pediu ~w, tem ~w)', [Name, ReqQty, Stock]),
    assert(rule_fired(M)),
    fail.
rule(stock_error(_, _)).

% R2: Desconto por quantidade
rule(apply_bulk_discount(ProductID, Qty, DiscountedUnitPrice)) :-
    bulk_discount_threshold(Threshold),
    Qty >= Threshold,
    bulk_discount_pct(Pct),
    product(ProductID, _, _, UnitPrice, _),
    DiscountedUnitPrice is UnitPrice * (1 - Pct),
    format(atom(M),
        'R2 - Desconto por volume: produto ~w qty ~w -> unit price reduzido de ~2f para ~2f',
        [ProductID, Qty, UnitPrice, DiscountedUnitPrice]),
    assert(rule_fired(M)).

% R3: Cupom percentual
rule(apply_coupon_percent(Code, Pct)) :-
    observation(user_coupon, Code),
    coupon(Code, percent, Pct),
    format(atom(M), 'R3 - Cupom percent: ~w -> ~2f%% desconto', [Code, Pct*100]),
    assert(rule_fired(M)).

% R4: Cupom frete grátis
rule(apply_coupon_free_shipping(Code)) :-
    observation(user_coupon, Code),
    coupon(Code, free_shipping, 0),
    format(atom(M), 'R4 - Cupom frete grátis aplicado: ~w', [Code]),
    assert(rule_fired(M)).

% R5: Frete grátis por subtotal
rule(free_shipping_by_subtotal) :-
    subtotal(Sub),
    free_shipping_threshold(T),
    Sub >= T,
    format(atom(M), 'R5 - Frete grátis por subtotal (R$~2f >= R$~2f)', [Sub, T]),
    assert(rule_fired(M)).

% R6: Frete padrão
rule(apply_standard_shipping) :-
    \+ rule(free_shipping_by_subtotal),
    standard_shipping(F),
    format(atom(M), 'R6 - Frete padrão aplicado: R$~2f', [F]),
    assert(rule_fired(M)).

% R7: Imposto por categoria
rule(apply_tax(ProductID, TaxAmount)) :-
    cart_item(ProductID, Qty),
    product(ProductID, _, Cat, UnitPrice, _),
    tax_rate(Cat, Rate),
    ItemTotal is UnitPrice * Qty,
    TaxAmount is ItemTotal * Rate,
    format(atom(M),
        'R7 - Imposto ~p aplicado sobre produto ~w (categoria ~w): R$~2f',
        [Rate, ProductID, Cat, TaxAmount]),
    assert(rule_fired(M)).

% R8: Cupom fixo
rule(apply_coupon_fixed(Code, Value)) :-
    observation(user_coupon, Code),
    coupon(Code, fixed, Value),
    format(atom(M), 'R8 - Cupom fixo aplicado: ~w -> desconto R$~2f', [Code, Value]),
    assert(rule_fired(M)).

% ---------------------------------------
% FUNÇÕES AUXILIARES
% ---------------------------------------

subtotal(Subtotal) :-
    findall(T, (cart_item(P, Q), product(P, _, _, UnitPrice, _), T is UnitPrice * Q), L),
    sum_list(L, Subtotal).

tax_total(TaxTotal) :-
    findall(Tax, rule(apply_tax(_, Tax)), Taxes),
    sum_list(Taxes, TaxTotal).

bulk_discount_total(TotalDisc) :-
    bulk_discount_threshold(Threshold),
    bulk_discount_pct(Pct),
    findall(Diff, (
        cart_item(P, Q),
        Q >= Threshold,
        product(P, _, _, UnitPrice, _),
        DiscountUnit is UnitPrice * (1 - Pct),
        Diff is (UnitPrice - DiscountUnit) * Q
    ), L),
    sum_list(L, TotalDisc).

coupon_discount(Sub, Discount) :-
    (   observation(user_coupon, Code),
        coupon(Code, percent, Pct)
    ->  Discount is Sub * Pct
    ;   observation(user_coupon, Code),
        coupon(Code, fixed, Value)
    ->  Discount is Value
    ;   Discount = 0 ).

shipping_cost(Shipping) :-
    (   rule(free_shipping_by_subtotal)
    ->  Shipping = 0
    ;   observation(user_coupon, Code),
        coupon(Code, free_shipping, 0)
    ->  Shipping = 0
    ;   standard_shipping(Shipping)
    ).

stock_check_all :-
    forall(cart_item(P, Q), rule(stock_error(P, Q))).

checkout_result(map{
    subtotal: Sub,
    bulk_discount: BulkDisc,
    coupon_discount: CouponDisc,
    tax: Tax,
    shipping: Ship,
    total: Total
}) :-
    clear_rules,
    stock_check_all,
    subtotal(Sub0),
    bulk_discount_total(BulkDisc),
    Sub is Sub0 - BulkDisc,

    % aciona R2 para explicação
    forall(
        (cart_item(P,Q), bulk_discount_threshold(T), Q >= T),
        rule(apply_bulk_discount(P, Q, _))
    ),

    % aciona cupons
    ( observation(user_coupon, Code) ->
        ( rule(apply_coupon_percent(Code, _)) ; true ),
        ( rule(apply_coupon_fixed(Code, _)) ; true ),
        ( rule(apply_coupon_free_shipping(Code)) ; true )
    ; true ),

    coupon_discount(Sub, CouponDisc),
    tax_total(Tax),
    shipping_cost(Ship),

    Total is Sub + Tax + Ship - CouponDisc.
