# MergeMentor

**Plataforma educacional para prática de análise e revisão de código**

## Diagrama de Contexto do Sistema — MM-MOD-001

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-001 |
| Versão | 1.1 |
| Status | Pendente de aprovação |
| Fase | Modelagem |
| Data | 18/11/2026 |
| Documentos de referência | MM-REQ-001 — Especificação de Requisitos do MVP, versão 1.0 (20/10/2026)<br>MM-MOD-002 — Diagrama de Casos de Uso do Sistema, versão 1.1 (18/11/2026) |
| Localização sugerida | docs/03-modelagem/diagrama-contexto/ |

> Versão anterior preservada: `MM-MOD-001_Diagrama_de_Contexto_v1.0.pdf` (Aprovado, 11/11/2026).

---

## 1. Identificação do projeto

| Item | Descrição |
|---|---|
| Nome | MergeMentor |
| Categoria | Plataforma educacional para desenvolvedores. |
| Proposta | Ajudar estudantes e desenvolvedores iniciantes a desenvolver habilidades de análise e revisão de código por meio de desafios inspirados em situações reais. O aprendiz analisa alterações, registra observações e justificativas, envia a análise e recebe feedback educativo. |
| Público-alvo | Estudantes de programação, desenvolvedores iniciantes e pessoas que se preparam para oportunidades de estágio e posições júnior. |
| Escopo do MVP | Cadastro e autenticação; recuperação de senha; catálogo público de desafios em Java; registro e envio de análises; avaliação estruturada sem IA; feedback descritivo; preservação de tentativas; administração e versionamento de desafios. |
| Fora do escopo | Avaliação inteiramente por IA; execução de código arbitrário; integração direta com GitHub; múltiplas linguagens; nota numérica, ranking ou pontuação global; múltiplos perfis administrativos. |
| Fase atual | Modelagem (primeiro artefato da sequência recomendada na Seção 14 da MM-REQ-001). |

## 2. Objetivo do diagrama

Este documento apresenta uma visão de alto nível do MergeMentor no seu ambiente. O diagrama identifica:

- o sistema que será desenvolvido e o seu limite de responsabilidade;
- os atores externos que interagem com ele;
- o sistema externo do qual ele depende;
- as principais informações trocadas entre esses elementos e o MergeMentor.

O MergeMentor é representado como uma caixa-preta: o diagrama mostra o que entra e o que sai do sistema, e não como ele funciona internamente. Componentes internos, tecnologias e arquitetura serão tratados em modelos próprios, nas etapas seguintes. O objetivo é que alguém que nunca teve contato com o projeto compreenda o posicionamento do MergeMentor e as suas relações externas.

## 3. Limite do sistema

O limite do sistema separa o que o projeto constrói e mantém daquilo com que o sistema apenas se comunica. O critério adotado é a responsabilidade, não a localização física: o frontend executado no navegador do usuário faz parte do MergeMentor porque é construído e mantido pelo projeto.

| Classificação | Elementos | Justificativa |
|---|---|---|
| Dentro do limite (caixa central) | Aplicação web (frontend e backend), mecanismo de avaliação por regras estruturadas, banco de dados e regras de autenticação, autorização, versionamento e integridade. | São construídos e mantidos pelo projeto. O banco é exclusivo do MergeMentor; trocar a tecnologia não altera as relações externas. O "Sistema" listado na Seção 4 da MM-REQ-001 corresponde a esta caixa. |
| Fora do limite (representados) | Visitante, Aprendiz autenticado, Administrador e Serviço de envio de e-mail. | Interagem com o MergeMentor, mas não são construídos por ele. |
| Não representados | Navegador; infraestrutura (hospedagem, monitoramento, logs); IA, GitHub e execução de código. | O navegador é meio de acesso, não participante. A infraestrutura é detalhe de implementação. IA, GitHub e execução de código estão fora do escopo do MVP. |

## 4. Diagrama de contexto

![MergeMentor — Diagrama de Contexto do Sistema](MM-MOD-001_Diagrama_de_Contexto_v1.1.pdf)

> Fonte editável: `MM-MOD-001_Diagrama_de_Contexto_v1.1.drawio`. O diagrama exportado está na página 3 do PDF.

## 5. Legenda dos elementos

| Elemento | Representação | Significado |
|---|---|---|
| Ator externo | Boneco-palito (símbolo de ator da UML) com o estereótipo «ator». | Papel desempenhado por uma pessoa ao interagir com o sistema. Representa o papel, não um indivíduo. |
| Sistema modelado | Retângulo de borda contínua espessa com o estereótipo «sistema». | O MergeMentor, tratado como caixa-preta. Tudo o que está dentro do limite fica nesta caixa. |
| Sistema externo | Retângulo de borda tracejada com o estereótipo «sistema externo». | Software ou serviço fora do limite, que o MergeMentor utiliza mas não constrói. |
| Fluxo de informação | Seta com rótulo no formato "ID · conteúdo". | Informação que cruza o limite, no sentido da seta. Cada seta agrupa todas as interações de um mesmo sentido entre dois elementos; cada interação ocupa uma linha do rótulo. |

Os elementos se distinguem pela forma, pelo tipo de borda e pelo estereótipo, e não apenas pela cor. O diagrama permanece legível em impressão preto e branco. Os rótulos usam substantivos, que descrevem a informação transmitida, e não verbos.

## 6. Atores e sistemas externos

| Elemento | Tipo | Descrição | Requisitos |
|---|---|---|---|
| Visitante | Ator externo | Pessoa que acessa o MergeMentor sem sessão autenticada ativa. Consulta o catálogo público e o conteúdo dos desafios, pode se cadastrar, pode fornecer as credenciais de acesso de uma conta existente para autenticar-se (I15) e pode solicitar a recuperação de senha, inclusive de conta administrativa (D28). Não envia análises e não tem acesso à solução de referência nem aos critérios de avaliação. | RQ-01, RQ-02, RQ-03, RQ-05 a RQ-08, RQ-27, RNF-02 |
| Aprendiz autenticado | Ator externo | Titular de conta de aprendiz com sessão autenticada ativa (DC-35 do MM-MOD-002; D26). Passa a atuar neste papel após a autenticação bem-sucedida iniciada como Visitante (I15). Envia solicitações de conta (logout, alteração de senha e solicitação de exclusão de conta), consulta o catálogo com status pessoal, envia análises, consulta o feedback mais recente e repete desafios. Visitante e Aprendiz autenticado podem ser a mesma pessoa em condições diferentes. | RN-01, RQ-03, RQ-10, RQ-13, RQ-40, RQ-42, RQ-50 |
| Administrador | Ator externo | Titular da conta administrativa. Fornece as credenciais e as solicitações da própria conta administrativa (autenticação, logout e alteração de senha), com proteção de sessão e autorização validada no backend (I10). Prepara e mantém desafios, problemas esperados e critérios, testa avaliações e publica, edita, versiona, arquiva e reativa desafios, sem exclusão permanente no MVP. No MVP há um único papel administrativo, exercido pelo responsável pelo projeto e criado por procedimento controlado fora do cadastro público. Não consulta tentativas individuais de aprendizes. | RQ-03, RQ-16 a RQ-18, RQ-25, RQ-26, RQ-34, RQ-39, RQ-48, RN-02, RNF-02, RNF-03 |
| Serviço de envio de e-mail | Sistema externo | Serviço genérico responsável por entregar mensagens de e-mail. O fornecedor e o protocolo não estão definidos. No MVP é usado somente para entregar as instruções de recuperação de senha, de contas de aprendiz e de contas administrativas (D28). Uma indisponibilidade deve ser tratada internamente pelo MergeMentor, mantendo a resposta neutra ao usuário. | RQ-02, RN-14 |

## 7. Descrição das principais interações

As 15 interações estão organizadas em 7 setas consolidadas, uma por sentido entre cada par de elementos. A coluna "Seta" indica em qual seta do diagrama a interação aparece.

| ID | Seta | Origem → destino | Rótulo | Conteúdo e finalidade | Requisitos |
|---|---|---|---|---|---|
| I1 | 1 | Visitante → MergeMentor | Consultas ao catálogo | Filtros por dificuldade e categoria, busca textual, página e desafio selecionado. Permite encontrar desafios de interesse. | RQ-23, RQ-24 |
| I2 | 2 | MergeMentor → Visitante | Catálogo e desafios públicos | Desafios publicados (título, descrição, dificuldade, categoria) e conteúdo (contexto, enunciado, código, alterações). Permite conhecer os desafios sem login. Não inclui status pessoal, solução de referência nem critérios. | RQ-05 a RQ-08, RQ-27 |
| I3 | 1 | Visitante → MergeMentor | Dados de cadastro | Nome de exibição, e-mail e senha. Cria somente conta de aprendiz, nunca de administrador. | RQ-01, RN-02 |
| I4 | 1 | Visitante → MergeMentor | Solicitação de recuperação de senha | E-mail informado e, depois, a nova senha definida a partir do mecanismo temporário. Atende contas de aprendiz e contas administrativas, com o mesmo mecanismo seguro (D28). A resposta visível é sempre neutra e não revela se a conta existe. | RQ-02, RN-14 |
| I5 | 3 | Aprendiz autenticado → MergeMentor | Solicitações de conta | Logout, alteração de senha e solicitação de exclusão de conta do titular com sessão ativa. As credenciais de acesso passam a ser enviadas pelo Visitante em I15 (D26). O logout só é considerado efetivo após a confirmação da invalidação da sessão pelo backend; sem essa confirmação, a interface informa a situação sem afirmar que a sessão foi invalidada (decisão sobre a P7). Apenas a solicitação de exclusão é representada; a política de exclusão está parcialmente definida (P2). | RQ-03, RQ-40 |
| I6 | 3 | Aprendiz autenticado → MergeMentor | Consultas ao catálogo, desafios e feedback | As mesmas consultas de I1, mais a consulta ao feedback mais recente de um desafio. Consultar não cria tentativa. | RQ-10, RQ-42 |
| I7 | 3 | Aprendiz autenticado → MergeMentor | Análise para envio | Observações com localização textual, descrição e justificativa, ou envio vazio confirmado. Registra uma tentativa. | RQ-10, RQ-13, RQ-45 |
| I8 | 4 | MergeMentor → Aprendiz autenticado | Catálogo e desafios com status pessoal | O mesmo conteúdo de I2, mais o status pessoal ("Não iniciado" ou "Já analisado") e o indicador "Nova versão disponível". Não inclui solução de referência nem critérios. | RQ-05, RQ-27, RQ-50, RQ-51, RN-07 |
| I9 | 4 | MergeMentor → Aprendiz autenticado | Situação da avaliação e feedback | Situação da avaliação, que pode estar pendente ou concluída; problemas esperados identificados e não identificados; observações não reconhecidas. A solução de referência é disponibilizada somente após o envio da tentativa correspondente. | RQ-11, RQ-12, RQ-33, RQ-47, RN-03 |
| I10 | 5 | Administrador → MergeMentor | Credenciais e solicitações de conta administrativas | Credenciais do titular da conta administrativa e solicitações da própria conta: autenticação, logout e alteração de senha. Dá acesso à área restrita, com proteção de sessão, invalidação das sessões após alteração ou redefinição de senha e autorização validada no servidor (decisão sobre a P3). | RQ-03, RQ-25, RNF-02, RNF-03 |
| I11 | 5 | Administrador → MergeMentor | Dados e comandos de gestão de desafios | Conteúdo, problemas esperados, critérios, solução de referência; comandos de publicar, editar, versionar, arquivar e reativar. Permite preparar e manter o catálogo. Não há exclusão permanente de desafios no MVP; o arquivamento retira o desafio de circulação (decisão sobre a P4). | RQ-16 a RQ-18, RQ-26, RQ-35, RQ-39 |
| I12 | 5 | Administrador → MergeMentor | Exemplos de teste de avaliação | Exemplos positivos e negativos, que não geram tentativas reais. Permitem validar os critérios antes da publicação. | RQ-34 |
| I13 | 6 | MergeMentor → Administrador | Resultados de testes e validações | Resultado dos testes de avaliação e pendências que impedem a publicação. Indica se o desafio está pronto e completo. | RQ-17, RQ-34 |
| I14 | 7 | MergeMentor → Serviço de envio de e-mail | Solicitação de envio de instruções de recuperação | Destinatário e instruções com o mecanismo temporário de recuperação, para contas de aprendiz ou administrativas (D28). Faz as instruções chegarem ao e-mail da conta. | RQ-02 |
| I15 | 1 | Visitante → MergeMentor | Credenciais de acesso | E-mail e senha do titular de uma conta de aprendiz, para autenticação (A1). Credenciais inválidas, inclusive de e-mail não cadastrado, e tentativas durante restrição temporária recebem resposta neutra, sem revelar a existência da conta nem detalhes do bloqueio (P10). Após a autenticação bem-sucedida, a pessoa passa a atuar como Aprendiz autenticado (D26). | RQ-03, RNF-02 |

### Observações sobre a representação

- **Entrega do e-mail ao destinatário:** a mensagem enviada pelo Serviço de envio de e-mail chega à caixa de entrada da pessoa que solicitou a recuperação (I4). Essa comunicação ocorre entre dois elementos externos e, por isso, não é desenhada como seta.
- **Ausência intencional:** não existe fluxo de tentativas de aprendizes para o Administrador. O RQ-48 não prevê interface administrativa para consultar tentativas individuais.
- **Credenciais de acesso e solicitações de conta:** as credenciais de acesso partem do Visitante (I15), que ainda não possui sessão ativa; as solicitações de conta partem do Aprendiz autenticado (I5). A passagem de Visitante para Aprendiz autenticado após a autenticação não é representada por generalização nem por seta própria (D7, D26).
- **Recuperação de contas administrativas:** usa as mesmas interações I4 e I14, sem distinguir o tipo de conta na solicitação, para preservar a neutralidade da resposta (D28).
- **Não representados por serem internos:** avaliação, reprocessamento, versionamento, avisos de saída da interface, mensagens de validação detalhadas, logs, sessões e tokens, invalidação de sessões, confirmação do logout entre frontend e backend e anonimização de dados.


## 8. Referência

| Campo | Valor |
|---|---|
| Documento | MergeMentor — Especificação de Requisitos do MVP |
| Identificador / versão | MM-REQ-001, versão 1.0 — baseline de requisitos consolidada para o MVP (20/10/2026) |
| Seções utilizadas | 3 (Escopo do MVP), 4 (Atores), 6 (Requisitos funcionais), 7 (Regras de negócio), 8 (Requisitos não funcionais) e 14 (Próxima etapa) |

A versão 1.1 incorpora a DC-35 do MM-MOD-002 v1.1 (ator primário do A1) e as decisões aprovadas sobre P1, P2, P3, P4, P7, P8 e P10, sem alterar a baseline MM-REQ-001 v1.0.

Este diagrama não altera requisitos nem decisões de produto da MM-REQ-001. Qualquer alteração na especificação que afete atores, sistemas externos ou interações deve ser refletida em nova versão deste documento.

## 9. Decisões de modelagem

Decisões aprovadas durante a elaboração do diagrama:

| ID | Decisão |
|---|---|
| D1 | O limite abrange a aplicação MergeMentor completa (frontend, backend e mecanismo de avaliação), representada como uma única caixa. |
| D2 | O banco de dados é interno e não aparece no diagrama. |
| D3 | O navegador não é representado; é tratado como meio de acesso. |
| D4 | A entrega de e-mails fica fora do limite do sistema. |
| D5 | Nenhum outro serviço externo é considerado sem justificativa nos requisitos aprovados. |
| D6 | O Visitante é representado como ator externo. |
| D7 | O Aprendiz autenticado é ator externo separado do Visitante, sem generalização no diagrama de contexto. |
| D8 | O Administrador é ator externo com papel único, exercido pelo responsável pelo projeto. |
| D9 | O "Sistema" da MM-REQ-001 não é ator externo e corresponde à caixa central MergeMentor. |
| D10 | Nenhum outro ator é representado. |
| D11 | Os rótulos dos atores são os da MM-REQ-001: Visitante, Aprendiz autenticado e Administrador. |
| D12 | O Serviço de envio de e-mail aparece como sistema externo. |
| D13 | O rótulo é "Serviço de envio de e-mail", genérico, sem fornecedor nem protocolo. |
| D14 | O único uso representado é a recuperação de senha, com comunicação de mão única; falhas são tratadas internamente. |
| D15 | A autenticação é interna; o único sistema externo é o Serviço de envio de e-mail. |
| D16 | Credenciais do aprendiz em I5 e do administrador em I10; "Aprendiz autenticado" é definido como titular de conta de aprendiz. *(Revista pela D26.)* |
| D17 | A entrega do e-mail ao destinatário não é desenhada; é explicada no texto. |
| D18 | Os rótulos usam substantivos que descrevem a informação que cruza o limite. |
| D19 | As interações I1 a I14 constituem a lista aprovada. *(Revista pela D27.)* |
| D20 | A ausência de fluxo de tentativas para o Administrador é intencional (RQ-48). |
| D21 | MergeMentor no centro; Visitante e Aprendiz autenticado à esquerda; Administrador e Serviço de envio de e-mail à direita. |
| D22 | Sete setas consolidadas, uma por sentido entre cada par de elementos. |
| D23 | Rótulos no formato "ID · conteúdo", com uma linha por interação. |
| D24 | Notação inspirada na UML, com distinção independente de cor e legenda com os quatro elementos. |
| D25 | Ferramenta draw.io, com arquivo editável .drawio e PDF. |
| D26 | Revisa a D16. As credenciais de acesso do titular de conta de aprendiz são enviadas pelo Visitante em I15; a I5 passa a agrupar as solicitações de conta do Aprendiz autenticado (logout, alteração de senha e solicitação de exclusão de conta). O Aprendiz autenticado é definido como titular de conta de aprendiz com sessão autenticada ativa (DC-35 do MM-MOD-002). As credenciais do administrador permanecem em I10. Resolve a P8 neste documento. |
| D27 | Revisa a D19. As interações I1 a I15 constituem a lista aprovada. A I15 utiliza a seta já existente Visitante → MergeMentor; permanecem sete setas consolidadas (D22). |
| D28 | A recuperação de senha de contas administrativas utiliza as interações I4 e I14, com o mesmo mecanismo seguro e respostas neutras; a solicitação não distingue o tipo de conta. Resolve a P1. |

### Pendências e sugestões registradas

| ID | Tipo | Descrição | Situação |
|---|---|---|---|
| S1 | Sugestão para revisão futura da MM-REQ-001 | Esclarecer na Seção 4 que "Sistema" representa o próprio MergeMentor, e não um ator externo. Não altera a baseline v1.0. | Registrada |
| P1 | Lacuna para o projeto técnico | Definir se a recuperação de senha (RQ-02) também se aplica à conta do Administrador. Não altera o diagrama. | Resolvida na v1.1 (D28): a recuperação atende também às contas administrativas, com o mesmo mecanismo seguro e mensagens neutras. |
| P2 | Pendência herdada da MM-REQ-001 | Política de exclusão ou anonimização de dados (RQ-40). Por isso, I5 representa apenas a solicitação de exclusão de conta. | Parcialmente resolvida: preservar o histórico educacional quando justificável, separado dos dados pessoais, com anonimização prevista. Continuam pendentes os prazos, os critérios legais e a política detalhada de retenção e anonimização. |
| P8 | Herdada do MM-MOD-002 v1.1 | Revisar o MM-MOD-001 para representar adequadamente a interação de autenticação iniciada pelo Visitante. | Resolvida neste documento (D26, D27). A atualização da interação do A1 no MM-MOD-002 segue na P11. |
| P10 | Herdada do MM-MOD-002 v1.1 | Abrangência e percepção da restrição temporária de login. | Parcialmente definida: credenciais inválidas e restrição temporária recebem mensagens neutras, sem revelar a existência da conta nem detalhes do bloqueio (I15). Continuam pendentes a abrangência e os parâmetros técnicos da restrição. |
| P11 | Identificada neste documento | Compatibilizar o MM-MOD-002 e, quando aplicável, o MM-MOD-003 com o MM-MOD-001 v1.1: interação do A1 (I5 → I15); casos de uso da segurança administrativa (autenticação, logout, alteração de senha e proteção de sessão do Administrador), com reavaliação da DC-10, da DC-22 e do AD1; registro das decisões sobre P1, P3, P4 e P8 naquele documento e sobre P7 no MM-MOD-003. | Aberta |

Continuam pendentes, sem valores definidos, os parâmetros técnicos listados na Seção 10 da MM-REQ-001: armazenamento, duração, renovação e invalidação de sessões e tokens; quantidade de falhas de login e duração da restrição temporária; e limites e intervalos das solicitações de recuperação de senha.

## 10. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 1.0 | 11/11/2026 | Versão inicial do Diagrama de Contexto, elaborada a partir da MM-REQ-001 v1.0, com decisões D1 a D25 aprovadas. | Aprovado |
| 1.1 | 18/11/2026 | Diagrama reconstruído no draw.io a partir do PDF v1.0, cujo arquivo-fonte não foi localizado. Nova interação I15 (Credenciais de acesso, Visitante → MergeMentor); I5 renomeada para "Solicitações de conta"; conteúdo de I4, I10, I11 e I14 atualizado; legenda e descrição dos atores alinhadas à DC-35. Decisões D26 a D28; D16 e D19 anotadas como revistas. P1 e P8 resolvidas; P2 e P10 parcialmente resolvidas; P11 registrada. Mantidas as sete setas consolidadas. | Pendente de aprovação |
