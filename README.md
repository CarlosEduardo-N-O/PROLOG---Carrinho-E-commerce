# 🛒 Carrinho E-commerce em Prolog  
### Sistema Inteligente com Regras, Fatos e Inferência

Este projeto implementa um **sistema de carrinho de compras estilo e-commerce**, desenvolvido totalmente em **Prolog**, utilizando princípios de **programação lógica**, **base de conhecimento (KB)** e **regras de inferência**.

O sistema permite:

- ✔ Listar produtos  
- ✔ Adicionar/atualizar itens no carrinho  
- ✔ Calcular impostos automaticamente  
- ✔ Detectar desconto por quantidade  
- ✔ Validar cupons (percentual, valor fixo e frete grátis)  
- ✔ Calcular frete inteligente  
- ✔ Realizar checkout completo  
- ✔ Interface de menu interativa  

---

## 📂 Estrutura do Projeto

PROLOG - Carrinho E-commerce/
│
├── src/
│ ├── kb.pl # Base de conhecimento (produtos, impostos, cupons)
│ ├── rules.pl # Regras de negócio, cálculos e inferências
│ ├── ui.pl # Interface com o usuário
│ └── main.pl # Arquivo principal com o menu e loop do sistema
│
└── README.md

---

## 🚀 Como Executar

### 1️⃣ Abra o CMD:

### 2️⃣ Navegue até a pasta do projeto:

cd "PROLOG - Carrinho E-commerce/src"

### 3️⃣ Execute no SWI-Prolog:
swipl main.pl

### 4️⃣ O menu será exibido:

=====================================
 SISTEMA CARRINHO E-COMMERCE
 Desenvolvido por: Carlos Eduardo N. Oliveira
=====================================
1 - Ver produtos
2 - Adicionar item
3 - Ver carrinho
4 - Checkout
5 - Limpar carrinho
6 - Sair
Escolha:

---

🧠 Inteligência do Sistema

O sistema utiliza uma combinação de:

🔹 Base de Conhecimento (kb.pl)

Contém fatos como:

-Produtos
-Impostos por categoria
-Estoque
-Cupons
-Tabelas e limites de regras

🔹 Regras de Inferência (rules.pl)

Responsáveis por:

-Calcular imposto por categoria
-Verificar frete grátis
-Aplicar cupons inteligentes
-Desconto por quantidade (bulk discount)
-Registrar regras ativadas

🔹 Memória Dinâmica

O sistema modifica fatos em tempo real:

:- dynamic(cart_item/2).
:- dynamic(observation/2).
:- dynamic(rule_fired/1).

---

🛍️ Funcionalidades

✔ Produtos

Listagem com ID, nome, preço e estoque.

✔ Carrinho

-Adicionar produto
-Atualizar quantidade
-Visualizar itens

✔ Checkout Completo

Inclui:

-Subtotal
-Impostos detalhados
-Descontos
-Cupom aplicado
-Custo de frete
-Total final

✔ Utilidades

-Limpar carrinho
-Encerrar o sistema de forma segura

---

📌 Exemplos de Conhecimento Definido

💰 Impostos por categoria:
tax_rate(roupas, 0.12).
tax_rate(eletronicos, 0.18).

🎟 Cupons:
coupon('BF10', percent, 0.10).
coupon('FRETEGRATIS', free_shipping, 0).

🚚 Frete:
free_shipping_threshold(300.00).
standard_shipping(20.00).


🔧 Requisitos

SWI-Prolog 9.x ou superior
Windows, Linux ou macOS


👨‍💻 Autor

Carlos Eduardo Nogueira de Oliveira
Estudante de Sistemas de Informação – UNIDAVI