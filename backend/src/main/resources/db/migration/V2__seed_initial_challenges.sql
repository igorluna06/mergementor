-- =============================================================================
-- V2 — Seed: Desafio 1 (BEGINNER · LOGIC_AND_CONDITIONS)
--
-- Origem  : docs/conteudo/desafios/desafio-01-desconto-progressivo.md
-- Decisão : ADR-006, decisão 5 (seed por migração; UUIDs fixos; dollar quoting)
-- Critérios de avaliação: em migração posterior, junto com a AD-16.
-- Nunca editar depois de aplicada: correções entram em nova migração.
-- =============================================================================

INSERT INTO challenge (id, status)
VALUES ('d5d26a75-c967-4cfd-9ac2-ca81f0dd5cf0', 'PUBLISHED');

INSERT INTO challenge_version (
    id, challenge_id, version_number, status,
    title, description, difficulty, category,
    context, problem_statement, source_code, changes,
    reference_solution, solution_explanation
) VALUES (
    'ce012b80-3daf-4561-824c-420d6addc985',
    'd5d26a75-c967-4cfd-9ac2-ca81f0dd5cf0',
    1,
    'CURRENT',
    $$Desconto progressivo no checkout$$,
    $$A nova regra comercial da loja criou uma faixa de desconto para clientes VIP com pedidos grandes. A alteração também trocou double por BigDecimal. Revise o pull request antes que ele chegue ao checkout.$$,
    'BEGINNER',
    'LOGIC_AND_CONDITIONS',
    $$A LojaExpress é um e-commerce de eletrônicos. O time comercial definiu uma nova política de descontos no checkout:

- pedidos **a partir de R$ 500,00** recebem 10% de desconto;
- clientes **VIP** recebem 15% de desconto em qualquer pedido;
- clientes **VIP** com pedido **a partir de R$ 500,00** recebem 20% de desconto (as faixas não se somam).

Antes, a faixa de volume começava em R$ 300,00 e não havia faixa combinada. Uma desenvolvedora do time abriu o pull request abaixo para implementar a nova política e, aproveitando a mudança, trocou o cálculo com `double` por `BigDecimal`.$$,
    $$Revise a alteração da classe `DiscountCalculator`. Aponte os problemas que impediriam a aprovação do pull request: para cada um, indique onde está, o que está errado e por que isso importa, comparando o código com a política comercial descrita no contexto.$$,
    $$package com.lojaexpress.checkout;

import java.math.BigDecimal;
import java.math.RoundingMode;

public class DiscountCalculator {

    private static final BigDecimal VIP_RATE = new BigDecimal("0.15");
    private static final BigDecimal BULK_RATE = new BigDecimal("0.10");
    private static final BigDecimal VIP_BULK_RATE = new BigDecimal("0.20");
    private static final BigDecimal BULK_THRESHOLD = new BigDecimal("500.00");

    public BigDecimal calculateDiscount(Customer customer, BigDecimal orderTotal) {
        if (orderTotal == null || orderTotal.signum() <= 0) {
            return BigDecimal.ZERO;
        }

        BigDecimal rate = BigDecimal.ZERO;

        if (customer.isVip()) {
            rate = VIP_RATE;
        } else if (orderTotal.compareTo(BULK_THRESHOLD) > 0) {
            rate = BULK_RATE;
        } else if (customer.isVip() && orderTotal.compareTo(BULK_THRESHOLD) > 0) {
            rate = VIP_BULK_RATE;
        }

        return orderTotal.multiply(rate)
                .setScale(2, RoundingMode.HALF_UP);
    }
}$$,
    $$--- a/src/main/java/com/lojaexpress/checkout/DiscountCalculator.java
+++ b/src/main/java/com/lojaexpress/checkout/DiscountCalculator.java
@@ -5,20 +5,27 @@
 
 public class DiscountCalculator {
 
+    private static final BigDecimal VIP_RATE = new BigDecimal("0.15");
+    private static final BigDecimal BULK_RATE = new BigDecimal("0.10");
+    private static final BigDecimal VIP_BULK_RATE = new BigDecimal("0.20");
+    private static final BigDecimal BULK_THRESHOLD = new BigDecimal("500.00");
+
     public BigDecimal calculateDiscount(Customer customer, BigDecimal orderTotal) {
         if (orderTotal == null || orderTotal.signum() <= 0) {
             return BigDecimal.ZERO;
         }
 
-        double rate = 0.0;
+        BigDecimal rate = BigDecimal.ZERO;
 
         if (customer.isVip()) {
-            rate = 0.15;
-        } else if (orderTotal.doubleValue() >= 300.0) {
-            rate = 0.10;
+            rate = VIP_RATE;
+        } else if (orderTotal.compareTo(BULK_THRESHOLD) > 0) {
+            rate = BULK_RATE;
+        } else if (customer.isVip() && orderTotal.compareTo(BULK_THRESHOLD) > 0) {
+            rate = VIP_BULK_RATE;
         }
 
-        return orderTotal.multiply(BigDecimal.valueOf(rate))
+        return orderTotal.multiply(rate)
                 .setScale(2, RoundingMode.HALF_UP);
     }
 }$$,
    $$package com.lojaexpress.checkout;

import java.math.BigDecimal;
import java.math.RoundingMode;

public class DiscountCalculator {

    private static final BigDecimal VIP_RATE = new BigDecimal("0.15");
    private static final BigDecimal BULK_RATE = new BigDecimal("0.10");
    private static final BigDecimal VIP_BULK_RATE = new BigDecimal("0.20");
    private static final BigDecimal BULK_THRESHOLD = new BigDecimal("500.00");

    public BigDecimal calculateDiscount(Customer customer, BigDecimal orderTotal) {
        if (orderTotal == null || orderTotal.signum() <= 0) {
            return BigDecimal.ZERO;
        }

        boolean bulkOrder = orderTotal.compareTo(BULK_THRESHOLD) >= 0;
        BigDecimal rate = BigDecimal.ZERO;

        if (customer.isVip() && bulkOrder) {
            rate = VIP_BULK_RATE;
        } else if (customer.isVip()) {
            rate = VIP_RATE;
        } else if (bulkOrder) {
            rate = BULK_RATE;
        }

        return orderTotal.multiply(rate)
                .setScale(2, RoundingMode.HALF_UP);
    }
}$$,
    $$A solução corrige os dois problemas sem mudar a estrutura da classe.

1. **Limite da faixa de volume.** A política diz "a partir de R$ 500,00", que inclui o valor exato. Por isso a comparação passa a ser `compareTo(BULK_THRESHOLD) >= 0`. A condição foi extraída para a variável `bulkOrder`, o que evita repetir a mesma comparação em dois lugares (justamente onde o erro tinha sido copiado).
2. **Ordem das condições.** Numa cadeia de `if/else if`, só o primeiro ramo verdadeiro executa. A regra mais específica (VIP **e** volume) precisa vir **antes** das regras gerais. Com a nova ordem, um VIP com pedido grande recebe 20%, um VIP com pedido pequeno recebe 15% e um cliente comum com pedido grande recebe 10%.

Outras implementações também são válidas. Uma tabela de faixas ou um `switch` sobre a combinação (VIP, volume) resolveriam igualmente, desde que respeitem o limite inclusivo e a precedência da regra combinada.

A troca de `double` por `BigDecimal` feita no pull request está **correta** e foi mantida: valores monetários não devem usar ponto flutuante binário, que não representa exatamente valores como 0,10.$$
);

-- Problema esperado 1
INSERT INTO expected_issue (
    id, challenge_version_id, reference_location,
    description, educational_explanation, expected_behavior
) VALUES (
    '4c446077-edad-4cd3-bf2b-875241b673ff',
    'ce012b80-3daf-4561-824c-420d6addc985',
    $$Linhas 22 e 24 — comparação com BULK_THRESHOLD$$,
    $$A faixa de volume usa `compareTo(BULK_THRESHOLD) > 0`, ou seja, "acima de R$ 500,00". Um pedido de exatamente R$ 500,00 fica sem desconto. O código anterior usava `>=` corretamente, e o erro entrou na troca de double por BigDecimal.$$,
    $$`compareTo` devolve um número negativo, zero ou positivo conforme o valor seja menor, igual ou maior. Escrever `> 0` exclui o caso de igualdade. Esse tipo de erro é chamado de **erro de limite** (ou *off-by-one*) e é um dos mais comuns em regras de negócio com faixas de valor: o código funciona para quase todos os valores e falha justamente na fronteira.

Como reconhecer: sempre que o requisito disser "a partir de", "até", "no mínimo" ou "no máximo", confira se a comparação inclui ou exclui o próprio limite, e teste mentalmente o valor exato da fronteira. Atenção também a refatorações: ao trocar `>=` por `compareTo`, a semântica precisa ser preservada.$$,
    $$Pedidos com total maior ou igual a R$ 500,00 devem receber o desconto de volume: `compareTo(BULK_THRESHOLD) >= 0`.$$
);

-- Problema esperado 2
INSERT INTO expected_issue (
    id, challenge_version_id, reference_location,
    description, educational_explanation, expected_behavior
) VALUES (
    '3fadabca-2586-4fd7-8cb4-5a436ec3c70b',
    'ce012b80-3daf-4561-824c-420d6addc985',
    $$Linhas 20 a 26 — ordem da cadeia if/else if$$,
    $$O ramo da nova faixa VIP + volume (linha 24) nunca é executado. Todo cliente VIP já entra no primeiro `if` (linha 20) e recebe 15%, então a regra de 20% — o objetivo principal do pull request — nunca é aplicada.$$,
    $$Numa cadeia de `if/else if`, as condições são avaliadas em ordem e somente o primeiro ramo verdadeiro executa. Se uma condição mais geral (`isVip()`) vem antes de uma mais específica (`isVip() && volume`), a específica se torna **código inalcançável**: o compilador não avisa, porque a condição é sintaticamente válida.

Como reconhecer: quando um ramo contém a condição de um ramo anterior somada a algo a mais, ele precisa vir antes. Uma boa pergunta de revisão é "existe algum valor de entrada que chegue a este ramo?". Para a linha 24, não existe nenhum. Esse problema mostra também por que a revisão precisa conferir o código contra o requisito: os testes que o autor costuma escrever (cliente comum, cliente VIP) passam normalmente.$$,
    $$Um cliente VIP com pedido a partir de R$ 500,00 deve receber 20% de desconto. A condição combinada deve ser avaliada antes das condições isoladas.$$
);
