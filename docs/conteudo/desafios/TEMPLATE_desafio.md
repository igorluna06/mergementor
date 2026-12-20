# Desafio <N> — <Título>

> Rascunho de conteúdo. Depois de revisado, vira `INSERT` na migração de seed.
> Campos marcados com (banco: …) mostram a coluna de destino e o limite.

## 1. Identificação

| Campo | Valor |
|---|---|
| Título (banco: `title`, até 150 caracteres) | |
| Descrição curta do catálogo (banco: `description`, até 500 caracteres) | |
| Dificuldade (banco: `difficulty`) | BEGINNER / INTERMEDIATE / ADVANCED |
| Categoria (banco: `category`) | LOGIC_AND_CONDITIONS / DATA_VALIDATION / ERROR_AND_EXCEPTION_HANDLING / OBJECT_ORIENTATION / COLLECTIONS_AND_DATA_MANIPULATION |

## 2. Contexto (banco: `context`)

Situação "real" em que a alteração aconteceu: que sistema é, quem pediu a mudança e por quê.
2 a 5 frases.

## 3. Enunciado (banco: `problem_statement`)

O que o aprendiz deve fazer nesta revisão. Ex.: "Revise a alteração abaixo e aponte os problemas que impediriam a aprovação do pull request."

## 4. Código-fonte (banco: `source_code`)

```java
// Código completo do arquivo, como ficou DEPOIS da alteração.
// Numere mentalmente as linhas: os problemas esperados apontam para elas.
```

## 5. Alterações (banco: `changes`)

```diff
// O diff da alteração (formato unificado: linhas com - saíram, linhas com + entraram).
```

## 6. Problemas esperados (banco: tabela `expected_issue`, 2 a 4 por desafio)

### Problema 1

| Campo | Valor |
|---|---|
| Localização (banco: `reference_location`, até 255) | Ex.: "linha 12" ou "método applyDiscount" |
| Descrição (banco: `description`) | O que está errado, em uma ou duas frases |
| Comportamento esperado (banco: `expected_behavior`) | O que o código deveria fazer |

**Explicação educacional** (banco: `educational_explanation`)
Por que isso é um problema, qual o impacto real e como reconhecer esse padrão em outros códigos.

### Problema 2

| Campo | Valor |
|---|---|
| Localização | |
| Descrição | |
| Comportamento esperado | |

**Explicação educacional**

## 7. Solução de referência (banco: `reference_solution`)

```java
// Código corrigido. Nunca é exibido antes do envio (RI-18).
```

## 8. Explicação da solução (banco: `solution_explanation`)

Como a solução resolve cada problema esperado. Também não é exibida antes do envio (RI-18).

## 9. Notas de autoria (não vai para o banco)

- Distratores: trechos que parecem errados mas estão certos (bons para testar o falso positivo).
- Fontes ou inspiração.
