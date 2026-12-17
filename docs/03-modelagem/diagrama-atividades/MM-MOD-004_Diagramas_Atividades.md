# MM-MOD-004 — Diagramas de Atividades

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-004 |
| Versão | 1.0 |
| Status | Elaborado — pendente de aprovação |
| Fase | Modelagem |
| Data | 18/11/2026 |
| Documentos de referência | MM-REQ-001 v1.0 (20/10/2026) · MM-MOD-001 v1.1 (18/11/2026, pendente de aprovação) · MM-MOD-002 v1.1 (18/11/2026) · MM-MOD-003 v1.0 (18/11/2026) |
| Localização | `docs/03-modelagem/` |

> Este documento não altera requisitos, casos de uso nem decisões anteriores. Os diagramas representam comportamentos já especificados no MM-MOD-003; lacunas aparecem como notas de pendência, sem comportamento inventado.

---

## 1. Objetivo

Representar visualmente os processos do MergeMentor cuja forma do fluxo (decisões, retornos, exceções e responsabilidades) é difícil de acompanhar apenas pela descrição textual. Os diagramas complementam o MM-MOD-003; não o substituem.

## 2. Referências

| Documento | Uso neste artefato |
|---|---|
| MM-REQ-001 v1.0 | Requisitos e regras de negócio rastreados; parâmetros técnicos da §10. |
| MM-MOD-001 v1.1 | Interações I4, I5, I7, I9, I10 a I15; limite do sistema (D1, D17). |
| MM-MOD-002 v1.1 | Casos de uso, atores e decisões DC-11, DC-17, DC-24, DC-26, DC-28 e DC-35. |
| MM-MOD-003 v1.0 | Fluxos principais, alternativos e de exceção; decisões DT-01 a DT-06; pendências P10, P12 e P15. |

## 3. Critérios de seleção dos processos

Um caso de uso recebe diagrama próprio quando atende a pelo menos dois critérios:

| Critério | Pergunta |
|---|---|
| C1 — Ramificação | Há várias decisões, retornos ou exceções que se entrelaçam? |
| C2 — Fluxo entre casos de uso | O processo atravessa casos de uso ligados apenas por sequência (DC-24, DC-26)? |
| C3 — Responsabilidades | Há mais de um participante cuja distinção por raias ajuda a leitura? |
| C4 — Risco | Um erro de entendimento afeta a integridade ou a segurança? |

### 3.1 Cobertura

| Caso de uso | Diagrama | Justificativa |
|---|---|---|
| A7 | DA-01 | C1, C2, C3 e C4: processo central, 2 FA e 5 FE, avaliação assíncrona. |
| AD2, AD3, AD4, AD5, AD6 | DA-02 | C1, C2 e C4: sequência entre casos de uso documentada por pré e pós-condições (DC-26); regra de versionamento (RQ-18). |
| A1 | DA-03 | C1, C3 e C4: ciclo falha → restrição; contador zerado somente no sucesso. |
| V4 | DA-04 | C3 e C4: duas etapas, sistema externo e neutralidade da resposta. |
| A8 | — | Linear (1 FA, 1 FE); aparece como desfecho do DA-01. |
| AD1 | — | Estrutura análoga ao A1 sem a DT-01; incluí-lo no DA-03 sugeriria comportamento não especificado. |
| AD7, AD8 | — | Lineares; o efeito sobre o aprendiz está no DA-01 (A7.FE-02). |
| C1, C2, V3, A2, A3, A4 | — | Fluxos curtos ou com lacunas abertas (P2, P12, P13, P14). |

A sessão do aprendiz (V3, A1, A2, A3) e o ciclo publicado → arquivado → reativado (AD6, AD7, AD8) são mudanças de estado, mais adequadas a um diagrama de máquina de estados. Fica registrado como sugestão para artefato futuro, fora do escopo deste documento.

## 4. Notação utilizada

| Elemento UML | Representação | Uso |
|---|---|---|
| Nó inicial | Círculo preenchido | Início do fluxo. |
| Ação | Retângulo de cantos arredondados | Passo executado por um participante; a linha cinza indica a origem no MM-MOD-003. |
| Fluxo de controle | Seta com ponta aberta | Ordem de execução. |
| Nó de decisão | Losango com uma entrada e várias saídas | Saídas com guardas entre colchetes, como `[sim]`. |
| Nó de junção (merge) | Losango com várias entradas e uma saída | Reunião de caminhos alternativos, sem sincronização. |
| Nó final de atividade | Círculo com anel | Encerra toda a atividade; o rótulo indica o resultado. |
| Raias (partições) | Colunas com título | Responsabilidade de cada participante. |
| Conector | Círculo com letra | Continuação do fluxo em outro ponto do mesmo diagrama, para evitar linhas longas. |
| Região interrompível | Retângulo tracejado | Conjunto de ações que pode ser interrompido (DA-01). |
| Evento aceito | Pentágono com entalhe | Espera por um evento externo, sem fluxo de entrada (DA-01). |
| Aresta de interrupção | Seta vermelha marcada com ϟ | Sai da região interrompível e encerra todas as ações em andamento nela (DA-01). |
| Nota | Folha com canto dobrado | Restrições, pendências e parâmetros, ligada por linha tracejada. |

Não foram utilizados nós de bifurcação (fork) nem de sincronização (join), porque nenhum dos fluxos especificados executa ações em paralelo.

## 5. Relação dos diagramas

| ID | Nome | Casos de uso | Arquivos |
|---|---|---|---|
| DA-01 | Envio e avaliação de análise | A7 | `DA-01_Envio_e_Avaliacao_de_Analise.drawio` · `.pdf` |
| DA-02 | Preparação, versionamento e publicação de desafio | AD2, AD3, AD4, AD5, AD6 (SC-01) | `DA-02_Preparacao_Versionamento_Publicacao.drawio` · `.pdf` |
| DA-03 | Autenticação do visitante | A1 | `DA-03_Autenticacao_do_Visitante.drawio` · `.pdf` |
| DA-04 | Recuperação de senha | V4 | `DA-04_Recuperacao_de_Senha.drawio` · `.pdf` |

PDF consolidado: `MM-MOD-004_Diagramas_Atividades.pdf` (uma página por diagrama, em formato vetorial).

## 6. Descrição dos diagramas

### DA-01 · Envio e avaliação de análise

- **Raias:** Aprendiz autenticado; Sistema.
- **Evento inicial:** o aprendiz registra ou revisa as observações e solicita o envio da análise. A abertura e a visualização do desafio (C2) não são representadas.
- **Fluxo principal:** solicitar envio → verificar se o desafio aceita tentativas e se a versão é a atual → verificar observações e campos obrigatórios → registrar a tentativa imutável → informar avaliação pendente → avaliar → preservar resultado e feedback.
- **Decisões e desvios:**

| Decisão | Desvio | Retorno ou fim |
|---|---|---|
| Desafio aceita novas tentativas? | A7.FE-02 | Fim sem tentativa |
| Versão aberta é a atual? | A7.FE-03 | Conector A |
| Há observações? | A7.FA-01 (confirmação do envio vazio) | Conector A ao cancelar; junção ao confirmar |
| Campos obrigatórios preenchidos? | A7.FE-01 | Conector A |
| Recebimento confirmado? / Servidor recebeu? | A7.FE-04 | Conector B ou continuação |
| Avaliação concluída? | A7.FA-02 | Fim com avaliação pendente |

- **Interrupção voluntária (A7.FE-05):** as ações dos passos 2 a 5 estão dentro de uma **região interrompível**. O evento aceito "Solicitação de saída com alterações não enviadas" pode ocorrer a qualquer momento enquanto a região está ativa. O sistema avisa e oferece as opções (RQ-43). Se o aprendiz continuar editando, o fluxo volta ao conector A. Se sair sem enviar, a **aresta de interrupção** deixa a região e encerra o processo sem tentativa.
  - **Por que essa notação:** a alternativa seria uma decisão "deseja sair?" depois de cada ação, o que repetiria o mesmo desvio quatro vezes e sugeriria pontos fixos de verificação que o requisito não define. A região interrompível representa exatamente "a qualquer momento neste intervalo".
- **Resultados finais:**
  1. Tentativa registrada e avaliada, com feedback consultado no A8.
  2. Tentativa registrada com avaliação pendente.
  3. Encerramento sem tentativa, por desafio arquivado ou por cancelamento voluntário.

  As validações (FE-01) e a versão desatualizada (FE-03) retornam à revisão e não geram tentativa.

### DA-02 · Preparação, versionamento e publicação de desafio

- **Raias:** Administrador; Sistema.
- **Evento inicial:** o administrador decide criar um desafio ou alterar um desafio existente.
- **Caminho de criação (AD2):** informar o conteúdo → configurar o conteúdo avaliativo (SC-01) → validar dificuldade e categoria (AD2.FE-01, conector C) → registrar como não publicado (DC-17).
- **Caminho de alteração (AD3/AD4):**
  1. Selecionar o desafio (S4), realizar as alterações (SC-01) e classificá-las (DC-11, S3).
  2. O sistema verifica "existe tentativa enviada?" e "alteração editorial?".
  3. Se não há tentativa, ou se a alteração é editorial, ela é aplicada na versão atual (RQ-18, RQ-35).
  4. Se a alteração é semântica após a primeira tentativa (AD3.FE-01), o administrador escolhe entre nova versão (AD4), novo desafio (conector C) ou encerrar sem alteração.
- **Teste (AD5):** opcional (DC-26). Usa exemplos positivos e negativos, sem tentativas reais. O ajuste dos critérios retorna à alteração (conector E).
- **Publicação (AD6):**
  1. A publicação é decisão posterior; um desafio não publicado pode ser mantido.
  2. O sistema valida a completude (RQ-17). Se estiver incompleto, apresenta as pendências e encerra (AD6.FE-01).
  3. O desafio é publicado (RN-08). Se for nova versão, passa a ser a versão atual, com "Nova versão disponível" e bloqueio de envios da versão anterior (RQ-51, RQ-37).
- **Resultados finais:** desafio publicado; mantido não publicado; encerrado sem publicação; encerrado sem alteração.

### DA-03 · Autenticação do visitante

- **Raias:** Visitante; Sistema.
- **Evento inicial:** o Visitante informa e-mail e senha e solicita a autenticação.
- **Decisões:**
  - **Restrição temporária ativa?** → A1.FE-02, com a mesma mensagem neutra.
  - **Resultado da validação?**, com três guardas:
    - `[credenciais inválidas]` → mensagem neutra, registro da tentativa e decisão "limite atingido?", que pode aplicar a restrição (A1.FE-01);
    - `[falha técnica]` → A1.FE-03 (DT-01);
    - `[válidas]` → estabelecer a sessão.
  - **Sessão estabelecida?** → A1.FE-03 em caso de falha interna.
  - **Nova tentativa?** (Visitante) → retorno ao início ou encerramento.
- **Resultados finais:** autenticado, passando a atuar como Aprendiz autenticado (DC-35); não autenticado por restrição; não autenticado por falha técnica; não autenticado por desistência após credenciais inválidas.
- O contador de falhas é zerado **somente** após a autenticação bem-sucedida.

### DA-04 · Recuperação de senha

- **Raias:** Visitante; Sistema; Serviço de envio de e-mail.
- **Evento inicial:** o Visitante informa um e-mail e solicita a recuperação.
- **Fluxo:**
  1. Limite de solicitações atingido? → V4.FE-02.
  2. O sistema apresenta a resposta neutra padronizada **antes** da decisão "existe conta associada?". Isso torna os dois caminhos indistinguíveis para o Visitante (RQ-02, RN-14). Se não há conta: V4.FE-01.
  3. O sistema gera o mecanismo temporário e aciona o serviço de e-mail. Se o serviço estiver indisponível: V4.FE-03.
  4. O serviço entrega as instruções.
  5. O Visitante utiliza o mecanismo e define a nova senha.
  6. O sistema redefine a senha, invalida todas as sessões e inutiliza o mecanismo.
- **Resultados finais:** senha redefinida, com nova autenticação pelo A1 ou pelo AD1; encerramentos sem redefinição (limite, ausência de conta, indisponibilidade).
- O comportamento do mecanismo inválido, expirado ou já utilizado (P15) aparece **apenas em nota**.

## 7. Rastreabilidade

| Diagrama | Caso de uso / fluxos | Requisitos e regras | Decisões |
|---|---|---|---|
| DA-01 | A7 (passos 2 a 9; FA-01, FA-02; FE-01 a FE-05) | RQ-09, RQ-10, RQ-13, RQ-15, RQ-19, RQ-20, RQ-21, RQ-22, RQ-28, RQ-29, RQ-30, RQ-31, RQ-32, RQ-33, RQ-37, RQ-38, RQ-43, RQ-44, RQ-45, RQ-46, RQ-47, RQ-52, RN-01, RN-05, RN-06, RN-09, RN-12, RN-13 | DC-08, DC-09, DC-24, DC-25 |
| DA-02 | AD2 (FE-01), AD3 (FE-01), AD4, AD5 (FA-01), AD6 (FE-01); SC-01 | RQ-06, RQ-07, RQ-08, RQ-16, RQ-17, RQ-18, RQ-32, RQ-34, RQ-35, RQ-36, RQ-37, RQ-51, RN-08, RN-10, RNF-05 | DC-11, DC-14, DC-17, DC-26, DT-04 (nota); S3, S4 |
| DA-03 | A1 (passos 1 a 4; FE-01 a FE-03; pós-condição 4) | RQ-03 (login, sessão persistente, bloqueio por falhas), RN-01, RNF-02 | DC-35, DT-01 |
| DA-04 | V4 (passos 1 a 5; FE-01 a FE-03; pós-condições) | RQ-02, RN-14 | DC-15, DT-06; MM-MOD-001 D17, I4, I14 |

Cada ação traz, em linha secundária, o passo ou o fluxo de origem no MM-MOD-003. A rastreabilidade até os requisitos é obtida pelo marcador correspondente naquele documento.

## 8. Decisões de modelagem

| ID | Decisão |
|---|---|
| DM-01 | Os diagramas seguem a notação UML de atividades. Não há fork nem join, pois nenhum fluxo especificado tem paralelismo. |
| DM-02 | Raias por participante: ator do caso de uso, Sistema e, no DA-04, o Serviço de envio de e-mail. |
| DM-03 | A7.FE-05 é representado por região interrompível, evento aceito e aresta de interrupção (DA-01). |
| DM-04 | Conectores com letra (A, B, C, E) substituem linhas de retorno longas, mantendo a legibilidade. |
| DM-05 | O DA-01 começa na revisão das observações e na solicitação de envio; a abertura do desafio (C2) não é representada. |
| DM-06 | No DA-03, a verificação da restrição temporária precede a validação das credenciais. É uma escolha de ordenação sem efeito no comportamento visível: a resposta é a mesma mensagem neutra. |
| DM-07 | Ações exibem a origem no MM-MOD-003 em linha secundária; detalhes de implementação não são representados. |
| DM-08 | Pendências e parâmetros técnicos aparecem somente em notas, sem caminhos inventados. |

## 9. Pendências

Nenhuma pendência nova foi criada. Os diagramas apenas referenciam:

| ID | Diagrama | Representação |
|---|---|---|
| P10 | DA-03 | Nota: abrangência e parâmetros técnicos da restrição continuam pendentes. |
| P12 | DA-04 | Nota: regras de validação da nova senha. |
| P15 | DA-04 | Nota: mecanismo inválido, expirado ou já utilizado e seu prazo de validade. |
| [PARAM] | DA-01, DA-03, DA-04 | MM-REQ-001 §10, itens 1, 2, 3, 4 e 6: condições sem valores numéricos. |
| S3, S4 | DA-02 | Nota: seleção e classificação das alterações sustentadas por sugestões. |

## 10. Limitações e observações

1. No DA-01, a ação de A7.FE-01 ("Indicar observações com campos incompletos") foi posicionada fora da região interrompível, por espaço. Ela é instantânea e retorna imediatamente à revisão (conector A), que está dentro da região. O comportamento não muda.
2. No DA-02, uma linha cruza a vertical entre "Dificuldade e categoria válidas?" e "Registrar o desafio como não publicado". O cruzamento não altera a leitura e fica registrado para eventual melhoria visual.
3. O evento aceito foi desenhado com forma própria (stencil incorporado ao arquivo), porque a forma nativa do draw.io não estava disponível no ambiente de exportação. O arquivo abre e edita normalmente.
4. Os arquivos `.drawio` foram renderizados pelo motor de exportação do próprio draw.io, mas não foram abertos no aplicativo de desktop, cujo download está bloqueado neste ambiente.
5. O MM-MOD-001 v1.1 utilizado como referência está pendente de aprovação, e o MM-MOD-002 v1.1 mantém divergências registradas no MM-MOD-003 §6 (P11). Nenhuma delas afeta os quatro diagramas.

## 11. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 1.0 | 18/11/2026 | Proposta de cobertura aprovada (DA-01 a DA-04) e construção dos quatro diagramas de atividades, com descrição, rastreabilidade, decisões de modelagem DM-01 a DM-08 e referência às pendências existentes. | Pendente de aprovação |
