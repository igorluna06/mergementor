# Desafio 2 — Importação do estoque por arquivo CSV

> Fonte do conteúdo da migração `V3__seed_challenge_2.sql`. Correções depois de aplicada a V3 exigem nova migração (ADR-006).

## 1. Identificação

| Campo | Valor |
|---|---|
| Título | Importação do estoque por arquivo CSV |
| Descrição curta | O arquivo de estoque da loja cresceu e a leitura passou a consumir memória demais. A alteração troca a leitura do arquivo inteiro por uma leitura linha a linha. Revise o pull request antes da próxima importação. |
| Dificuldade | INTERMEDIATE |
| Categoria | ERROR_AND_EXCEPTION_HANDLING |
| IDs fixos | desafio `c00a58c1-b8dc-427a-8d14-5ce3f4f1510e` · versão `384626b2-a8da-4f70-b843-8043112489c6` |

## 2. Contexto

Toda madrugada, a LojaExpress importa o estoque enviado pelo depósito em um arquivo CSV. A primeira linha é o cabeçalho e cada linha seguinte traz o código do produto e a quantidade, separados por ponto e vírgula. A classe `StockFileReader` lê o arquivo e devolve a lista de itens para a rotina de importação, que segue estas regras:

- a lista devolvida **substitui todo o estoque** do site;
- produto que não aparece na lista fica com **quantidade zero** e deixa de ser vendido;
- se a leitura falhar, `read` deve **lançar uma exceção**: a rotina cancela a importação e mantém o estoque do dia anterior.

A rotina roda dentro de um serviço que fica no ar por semanas e lê vários arquivos por noite, um por depósito. Como os arquivos cresceram, um desenvolvedor do time abriu o pull request abaixo para ler uma linha por vez, em vez de carregar o arquivo inteiro na memória.

## 3. Enunciado

Revise a alteração da classe `StockFileReader`. Aponte os problemas que impediriam a aprovação do pull request: para cada um, indique onde está, o que está errado e por que isso importa. Considere o que acontece quando a leitura **não** termina bem e compare com as regras da rotina de importação descritas no contexto.

## 4. Código-fonte (depois da alteração)

```java
package com.lojaexpress.inventory;

import java.io.BufferedReader;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

public class StockFileReader {

    private static final Logger LOGGER = Logger.getLogger(StockFileReader.class.getName());

    public List<StockItem> read(Path file) {
        List<StockItem> items = new ArrayList<>();

        try {
            BufferedReader reader = Files.newBufferedReader(file);
            reader.readLine();

            String line;
            while ((line = reader.readLine()) != null) {
                items.add(parse(line));
            }

            reader.close();
        } catch (IOException e) {
            LOGGER.log(Level.WARNING, "Could not read stock file: " + file, e);
        }

        return items;
    }

    private StockItem parse(String line) {
        String[] columns = line.split(";");
        return new StockItem(columns[0], Integer.parseInt(columns[1]));
    }
}
```

## 5. Alterações

```diff
--- a/src/main/java/com/lojaexpress/inventory/StockFileReader.java
+++ b/src/main/java/com/lojaexpress/inventory/StockFileReader.java
@@ -1,24 +1,33 @@
 package com.lojaexpress.inventory;
 
+import java.io.BufferedReader;
 import java.io.IOException;
-import java.io.UncheckedIOException;
 import java.nio.file.Files;
 import java.nio.file.Path;
 import java.util.ArrayList;
 import java.util.List;
+import java.util.logging.Level;
+import java.util.logging.Logger;
 
 public class StockFileReader {
 
+    private static final Logger LOGGER = Logger.getLogger(StockFileReader.class.getName());
+
     public List<StockItem> read(Path file) {
         List<StockItem> items = new ArrayList<>();
 
         try {
-            List<String> lines = Files.readAllLines(file);
-            for (int i = 1; i < lines.size(); i++) {
-                items.add(parse(lines.get(i)));
+            BufferedReader reader = Files.newBufferedReader(file);
+            reader.readLine();
+
+            String line;
+            while ((line = reader.readLine()) != null) {
+                items.add(parse(line));
             }
+
+            reader.close();
         } catch (IOException e) {
-            throw new UncheckedIOException("Could not read stock file: " + file, e);
+            LOGGER.log(Level.WARNING, "Could not read stock file: " + file, e);
         }
 
         return items;
```

## 6. Problemas esperados

### Problema 1

| Campo | Valor |
|---|---|
| ID | `fa7fdb28-75d0-4a4e-8c97-5b169bcb85cb` |
| Localização | Linhas 29 a 33 — bloco catch de IOException e retorno da lista |
| Descrição | O `catch` registra a falha no log e deixa o método continuar até o `return items`. Quem chamou recebe uma lista vazia ou incompleta como se a leitura tivesse dado certo. O código anterior lançava `UncheckedIOException`, e esse aviso foi perdido na alteração. |
| Comportamento esperado | Quando a leitura falhar, `read` deve lançar uma exceção que preserve a causa original, por exemplo `UncheckedIOException`, e nunca devolver uma lista parcial. |

**Explicação educacional**

Capturar uma exceção e seguir em frente como se nada tivesse acontecido é chamado de **engolir a exceção**. Registrar no log não resolve: o log avisa uma pessoa, talvez no dia seguinte, mas não avisa o código que chamou o método. Para a rotina de importação, uma lista incompleta e uma lista correta são iguais.

O impacto aqui é grave. Se a leitura falhar na metade do arquivo, os produtos que faltaram ficam com quantidade zero e somem da loja. Se o arquivo nem existir, a lista volta vazia e o estoque inteiro é zerado.

Como reconhecer: em todo `catch`, pergunte "depois daqui, quem chamou consegue saber que deu errado?". Desconfie de blocos que só registram no log e deixam o método devolver um valor normal. Capturar sem relançar é válido quando existe uma recuperação de verdade, como tentar outra fonte de dados.

### Problema 2

| Campo | Valor |
|---|---|
| ID | `69975f04-7007-41d4-8132-2bef26ba7953` |
| Localização | Linhas 20 e 28 — criação e fechamento do BufferedReader |
| Descrição | O `reader.close()` é a última instrução do `try`, então só executa quando tudo dá certo. Se `readLine()` ou `parse()` lançar uma exceção, a linha 28 é pulada e o arquivo continua aberto. O código anterior não tinha esse problema, porque `Files.readAllLines` abre e fecha o arquivo sozinho. |
| Comportamento esperado | O arquivo deve ser fechado em qualquer situação, com sucesso ou com erro. Em Java, a forma recomendada é declarar o leitor em um `try-with-resources`. |

**Explicação educacional**

Quando uma exceção é lançada, a execução sai do `try` imediatamente, e as instruções seguintes são ignoradas. Por isso, um `close()` no fim do bloco protege só o caminho feliz. Isso é um **vazamento de recurso**: o sistema operacional limita quantos arquivos um processo pode manter abertos. Em um serviço que fica semanas no ar, as falhas se acumulam até que ele não consiga mais abrir nenhum arquivo.

Repare que a falha não precisa ser de leitura. Uma quantidade inválida, como `abc`, faz `Integer.parseInt` lançar `NumberFormatException`. Ela nem passa pelo `catch` de `IOException`, mas também pula o `close()`.

Como reconhecer: ao ver um objeto que precisa ser fechado (arquivo, conexão, stream), confira se ele está em um `try-with-resources`. Se o `close()` for chamado à mão, pergunte "e se a linha anterior lançar uma exceção?".

## 7. Solução de referência

```java
package com.lojaexpress.inventory;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

public class StockFileReader {

    public List<StockItem> read(Path file) {
        List<StockItem> items = new ArrayList<>();

        try (BufferedReader reader = Files.newBufferedReader(file)) {
            reader.readLine();

            String line;
            while ((line = reader.readLine()) != null) {
                items.add(parse(line));
            }
        } catch (IOException e) {
            throw new UncheckedIOException("Could not read stock file: " + file, e);
        }

        return items;
    }

    private StockItem parse(String line) {
        String[] columns = line.split(";");
        return new StockItem(columns[0], Integer.parseInt(columns[1]));
    }
}
```

## 8. Explicação da solução

A solução mantém a leitura linha a linha, que era o objetivo do pull request, e corrige os dois problemas.

1. **A falha volta a chegar a quem chamou.** O `catch` lança `UncheckedIOException`, como antes da alteração. A mensagem informa o arquivo, e a exceção original é passada como causa, o que preserva o detalhe do erro. A rotina de importação consegue cancelar e manter o estoque anterior.
2. **O arquivo é sempre fechado.** O `BufferedReader` é declarado nos parênteses do `try` (`try-with-resources`). O Java chama `close()` automaticamente na saída do bloco, tanto no sucesso quanto em qualquer exceção, incluindo a `NumberFormatException` de uma quantidade inválida.

Outras implementações também são válidas. O método poderia declarar `throws IOException` e não ter `catch`, desde que quem chama trate a exceção. O fechamento também poderia ficar em um bloco `finally`, embora o `try-with-resources` seja mais curto e menos sujeito a erros.

O log foi retirado porque a exceção já leva todas as informações. Registrar **e** relançar não estaria errado, mas costuma repetir o mesmo erro no log.

## 9. Notas de autoria

- **Distratores (trechos corretos que parecem suspeitos):**
    - `reader.readLine()` na linha 21, com o retorno ignorado (correto: descarta o cabeçalho);
    - a atribuição dentro da condição do `while`, na linha 24 (correta: é a forma usual de ler até o fim com `BufferedReader`);
    - `Files.newBufferedReader(file)` sem informar a codificação (correto: usa UTF-8 por padrão, assim como `Files.readAllLines`);
    - `Integer.parseInt` sem `try/catch` (correto: uma quantidade inválida deve interromper a importação, e a exceção chega a quem chamou).
- **Fora do escopo do desafio:** uma linha sem ponto e vírgula lançaria `ArrayIndexOutOfBoundsException`. O método `parse` não foi alterado pelo pull request. Se o aprendiz apontar, a observação fica como não reconhecida (RQ-33), sem ser tratada como erro.
- **Verificação:** as três versões do código (antes, depois e solução) foram compiladas e executadas com um arquivo de 5.000 itens.

| Cenário | Antes | Depois (com os problemas) | Solução |
|---|---|---|---|
| Arquivo válido | 5.000 itens | 5.000 itens | 5.000 itens |
| Bytes inválidos no meio do arquivo | exceção | **2.333 itens, arquivo aberto** | exceção, arquivo fechado |
| Quantidade inválida (`abc`) | exceção | exceção, **arquivo aberto** | exceção, arquivo fechado |
| Arquivo inexistente | exceção | **lista vazia** | exceção |

- Critérios de avaliação: a definir com a AD-16.