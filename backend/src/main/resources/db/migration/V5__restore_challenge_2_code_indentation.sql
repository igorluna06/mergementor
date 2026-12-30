-- =============================================================================
-- V5 — Correção: indentação do código do Desafio 2
--
-- Motivo  : a V4 também foi gravada com linhas sem indentação (editor reformatou
--           o texto ao colar). Copie este arquivo para a pasta; não cole o conteúdo.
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
