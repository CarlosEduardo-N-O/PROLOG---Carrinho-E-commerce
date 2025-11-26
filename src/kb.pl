% kb.pl
% Base de conhecimento: produtos, categorias, impostos, cupons

:- dynamic(cart_item/2).
:- dynamic(observation/2).
:- dynamic(rule_fired/1).

% Produtos: product(Id, Nome, Categoria, Preco_por_unidade, Estoque)
product(1, 'Camisa Polo', roupas, 79.90, 10).
product(2, 'Tenis Esportivo', calcados, 249.90, 5).
product(3, 'Fone Bluetooth', eletronicos, 129.90, 2).
product(4, 'Caneca Personalizada', casa, 29.90, 20).
product(5, 'Mochila 20L', bolsas, 159.90, 3).

% Imposto percentual por categoria
tax_rate(roupas, 0.12).
tax_rate(calcados, 0.12).
tax_rate(eletronicos, 0.18).
tax_rate(casa, 0.08).
tax_rate(bolsas, 0.12).

% Tabelas fixas
free_shipping_threshold(300.00).
standard_shipping(20.00).
bulk_discount_threshold(5).
bulk_discount_pct(0.10).

% Cupons
coupon('BF10', percent, 0.10).
coupon('FRETEGRATIS', free_shipping, 0).

% Observações
% observation(user_coupon, 'BF10').
