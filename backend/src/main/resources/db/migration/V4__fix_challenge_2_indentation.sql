-- =============================================================================
-- V4 — Correção: indentação dos textos do Desafio 2
--
-- Motivo  : a V3 gravou o código, o diff e a solução com a indentação perdida.
-- Origem  : docs/conteudo/desafios/desafio-02-importacao-estoque-csv.md
-- Decisão : ADR-006 (migração publicada não é editada; correção em nova migração)
-- =============================================================================

UPDATE challenge_version
SET source_code = $$package com.lojaexpress.inventory;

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
}$$,
    changes = $$--- a/src/main/java/com/lojaexpress/inventory/StockFileReader.java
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

         return items;$$,
    reference_solution = $$package com.lojaexpress.inventory;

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
}$$
WHERE id = '384626b2-a8da-4f70-b843-8043112489c6';

-- Problema esperado 2: remove os espaços que sobraram no início de um parágrafo
UPDATE expected_issue
SET educational_explanation = $$Quando uma exceção é lançada, a execução sai do `try` imediatamente, e as instruções seguintes são ignoradas. Por isso, um `close()` no fim do bloco protege só o caminho feliz. Isso é um **vazamento de recurso**: o sistema operacional limita quantos arquivos um processo pode manter abertos. Em um serviço que fica semanas no ar, as falhas se acumulam até que ele não consiga mais abrir nenhum arquivo.

Repare que a falha não precisa ser de leitura. Uma quantidade inválida, como `abc`, faz `Integer.parseInt` lançar `NumberFormatException`. Ela nem passa pelo `catch` de `IOException`, mas também pula o `close()`.

Como reconhecer: ao ver um objeto que precisa ser fechado (arquivo, conexão, stream), confira se ele está em um `try-with-resources`. Se o `close()` for chamado à mão, pergunte "e se a linha anterior lançar uma exceção?".$$
WHERE id = '69975f04-7007-41d4-8132-2bef26ba7953';