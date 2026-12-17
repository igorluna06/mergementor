# MergeMentor — Especificação de Requisitos do MVP

**Identificador:** MM-REQ-001  
**Versão:** 1.0  
**Status:** Baseline de requisitos consolidada para o MVP  
**Fase:** Engenharia de Requisitos  
**Data:** 20/10/2026  
**Documento relacionado:** MergeMentor — Visão do Produto v0.1

> **Controle de escopo:** esta versão consolida o entendimento e as decisões tomadas nas discussões do projeto. “Baseline” significa a referência aprovada para modelagem, planejamento e implementação do MVP. Alterações futuras devem ser registradas e avaliadas quanto aos impactos. Parâmetros técnicos que dependem da arquitetura são explicitamente adiados, sem reabrir as regras de produto já acordadas.

## 1. Objetivo

Definir o comportamento esperado do MergeMentor no MVP por meio de requisitos funcionais, requisitos não funcionais, regras de negócio e critérios verificáveis. O documento orientará a modelagem, a arquitetura, o planejamento de implementação e a estratégia de testes.

## 2. Visão do produto e problema

O MergeMentor é uma plataforma educacional para estudantes e desenvolvedores iniciantes praticarem análise e revisão de código. O aprendiz examina um desafio preparado previamente, registra observações e justificativas, envia sua análise e recebe feedback explicativo baseado em critérios previamente definidos.

O produto busca desenvolver a capacidade de identificar problemas em alterações de código e explicar sua relevância. O MVP prioriza prática estruturada e feedback educativo; não pretende medir de forma conclusiva a transferência de conhecimento ou a autonomia do usuário.

## 3. Escopo do MVP

### 3.1 Incluído

- Cadastro e autenticação de aprendizes.
- Recuperação de senha.
- Catálogo público de desafios inicialmente em Java.
- Visualização do contexto, código e alterações do desafio.
- Filtros por dificuldade e categoria e busca textual.
- Registro e envio de análises.
- Avaliação baseada em problemas esperados e regras estruturadas definidas previamente.
- Feedback descritivo após o envio e conclusão da avaliação.
- Repetição de desafios e preservação de tentativas enviadas.
- Área administrativa para criar, editar, testar, publicar, arquivar e reativar desafios.
- Versionamento de desafios quando alterações puderem afetar sua interpretação ou avaliação.
- Proteções de autenticação, autorização, privacidade e integridade dos dados.

### 3.2 Fora do escopo do MVP

- Avaliação inteiramente por IA ou uso obrigatório de modelo de linguagem.
- Execução de código arbitrário enviado por usuários.
- Integração direta com GitHub.
- Suporte a múltiplas linguagens de desafios.
- Vários perfis administrativos ou convite de administradores.
- Nota numérica, ranking competitivo ou pontuação global.
- Persistência/autosalvamento de análises ainda não enviadas.
- Acesso a todas as versões anteriores do feedback na interface do aprendiz e comparação completa entre tentativas.
- Mecanismo formal para medir transferência de conhecimento para desafios diferentes.
- Fila administrativa para revisar observações não reconhecidas.
- Exclusão individual de tentativas pela interface do aprendiz.

## 4. Atores

| Ator | Responsabilidade |
|---|---|
| Visitante | Consultar o catálogo público e visualizar desafios e seus códigos, sem enviar análises. |
| Aprendiz autenticado | Registrar análises, enviar tentativas, consultar o feedback disponível e repetir desafios. |
| Administrador | Preparar e manter desafios, critérios de avaliação, publicação, arquivamento e reativação. No MVP, a administração fica restrita ao responsável pelo projeto. |
| Sistema | Autenticar e autorizar usuários, preservar tentativas, avaliar análises, apresentar feedback e aplicar regras de segurança e integridade. |

## 5. Convenções e prioridades

- **Obrigatório:** comportamento necessário para o MVP.
- Os IDs `RQ-01` a `RQ-52` são mantidos para rastreabilidade. Requisitos que foram superados por decisões posteriores permanecem identificados neste documento com seu comportamento consolidado.
- Detalhes de implementação — por exemplo, armazenamento de tokens, estratégia de renovação de sessão, limites numéricos de tentativas e parâmetros de paginação — pertencem à arquitetura ou ao planejamento técnico quando não alteram a regra de produto.
- A avaliação não deve afirmar que uma observação está errada apenas por não ter sido reconhecida pelo mecanismo configurado.

## 6. Requisitos funcionais

### 6.1 Conta, autenticação e sessão

**RQ-01 — Cadastro de aprendiz.** O sistema deve permitir cadastro público de aprendizes com nome de exibição, e-mail e senha. Após cadastro válido, deve conceder acesso sem exigir confirmação de e-mail no MVP. O cadastro público não concede privilégios administrativos.

**RQ-02 — Recuperação de senha.** O sistema deve permitir solicitar recuperação por e-mail usando mecanismo temporário, de uso único e difícil de adivinhar. A resposta visível deve ser sempre: “Se houver uma conta associada a esse e-mail, enviaremos as instruções para recuperar sua senha.” A mensagem não pode revelar se a conta existe. O fluxo deve limitar abusos sem criar diferenças evidentes que permitam enumerar contas. Após redefinição, todas as sessões devem ser invalidadas.

**RQ-03 — Login, sessão e logout.** O sistema deve autenticar por e-mail e senha, manter o usuário autenticado por um período persistente compatível com a experiência desejada (alvo inicial de até sete dias, sujeito à definição técnica segura) e permitir logout efetivo. Após logout, os dados de autenticação mantidos pelo navegador devem ser removidos e o backend deve deixar de aceitar a sessão invalidada. Após alteração de senha dentro da conta, todas as sessões devem ser invalidadas e o usuário deverá autenticar-se novamente. Após um número configurado de falhas consecutivas de login, o sistema deve aplicar restrição temporária proporcional, com proteção contra abuso da própria restrição.

**RQ-04 — Redirecionamento após cadastro.** Após cadastro bem-sucedido, o sistema deve encaminhar o aprendiz diretamente ao catálogo, sem exigir uma página de boas-vindas.

### 6.2 Catálogo e navegação

**RQ-05 — Catálogo de desafios.** O catálogo deve apresentar desafios publicados disponíveis para prática, com título, descrição curta, dificuldade, categoria principal e status pessoal do aprendiz. Os status pessoais devem ser somente “Não iniciado” e “Já analisado”. Se houver versão nova de desafio já analisado, o sistema deve exibir um indicador complementar “Nova versão disponível”, sem criar um terceiro status.

**RQ-06 — Dificuldade.** Cada desafio deve ter exatamente um dos níveis: iniciante, intermediário ou avançado. O aprendiz pode escolher livremente qualquer desafio disponível, sem progressão obrigatória.

**RQ-07 — Categorias.** Cada desafio deve ter uma categoria principal entre: lógica e condições; validação de dados; tratamento de erros e exceções; orientação a objetos; coleções e manipulação de dados.

**RQ-08 — Conteúdo do desafio.** A página do desafio deve apresentar contexto, enunciado, código e alterações necessárias à análise.

**RQ-09 — Imutabilidade da tentativa enviada.** Depois do envio, uma tentativa não pode ser editada. Correções ou complementos exigem nova tentativa; os dados e o feedback originais devem permanecer preservados.

**RQ-10 — Abertura e nova tentativa.** Abrir um desafio ou consultar o feedback disponível não cria uma tentativa. O aprendiz deve iniciar explicitamente uma nova análise para criar uma tentativa, que só será registrada quando enviada.

**RQ-23 — Filtros e busca.** O catálogo deve permitir combinar filtros por dificuldade e categoria com busca textual por título e descrição.

**RQ-24 — Paginação.** O catálogo deve apresentar resultados paginados, permitir combinar paginação com filtros e busca e informar quando não houver resultados. O tamanho da página será definido no projeto técnico.

### 6.3 Registro, envio e avaliação

**RQ-11 — Feedback descritivo.** Após a avaliação ser concluída, o sistema deve apresentar separadamente os problemas esperados identificados e não identificados, com explicação educacional sobre relevância, comportamento esperado e caminhos possíveis de melhoria.

**RQ-12 — Solução de referência.** A solução de referência e sua explicação só podem ser consultadas depois do envio da tentativa correspondente. A explicação deve evitar sugerir que exista apenas uma implementação válida quando houver alternativas.

**RQ-13 — Envio vazio e campos obrigatórios.** O aprendiz pode enviar uma análise sem observações, mas o sistema deve pedir confirmação explícita antes do envio vazio. Se houver observações, os campos definidos como obrigatórios — localização textual, descrição do problema e justificativa — devem estar preenchidos. Ao cancelar a confirmação, o aprendiz deve retornar à análise sem perder o conteúdo ainda presente na página.

**RQ-14 — Exclusão de tentativas.** O aprendiz não deve poder excluir tentativas individuais pela interface. Solicitações de exclusão de conta e tratamento de dados pessoais seguem a política específica descrita em RQ-40.

**RQ-15 — Dados preservados da tentativa.** Cada tentativa enviada deve preservar a análise, data e hora, versão exata do desafio, problemas esperados reconhecidos e não reconhecidos e feedback produzido. No MVP, a interface disponibiliza apenas o feedback mais recente por desafio; a consulta completa das tentativas e feedbacks antigos fica fora do escopo.

**RQ-16 — Configuração de problemas esperados.** O administrador deve poder definir, para cada problema esperado, sua localização de referência, descrição, explicação educacional, comportamento esperado e critérios estruturados usados na avaliação. O desafio também deve ter solução de referência e explicação geral.

**RQ-17 — Validação antes da publicação.** O sistema não deve permitir publicar desafio incompleto. São obrigatórios: título, descrição, dificuldade, categoria, contexto, código, ao menos um problema esperado completo (localização, descrição, explicação e comportamento esperado), solução de referência e explicação da correção.

**RQ-27 — Proteção da solução.** Antes do envio de uma tentativa, o backend não deve expor a solução de referência nem os critérios internos de avaliação ao aprendiz ou visitante. Após o envio, a solução de referência pode ser disponibilizada conforme RQ-12.

**RQ-28 — Falha técnica na avaliação.** Se uma tentativa tiver sido recebida e confirmada pelo servidor, ela deve permanecer armazenada mesmo se a avaliação falhar. O sistema deve permitir recuperar ou reprocessar a avaliação sem exigir novo envio do aprendiz e sem criar tentativa duplicada. Falha técnica não pode ser apresentada como avaliação concluída com zero problemas reconhecidos.

**RQ-29 — Contagem de problemas esperados.** Cada problema esperado pode ser contado no máximo uma vez por tentativa, mesmo quando várias observações do aprendiz se relacionarem ao mesmo problema.

**RQ-30 — Localização textual.** A localização indicada pelo aprendiz deve ser texto livre, sem exigir seleção em editor de código. A avaliação não deve depender de correspondência exata da localização textual.

**RQ-31 — Justificativa e identificação.** O critério principal de avaliação no MVP é reconhecer problemas esperados. Uma identificação correta deve ser reconhecida mesmo que a justificativa esteja incompleta ou pouco clara; nesse caso, o feedback deve orientar como melhorar a justificativa. A justificativa não recebe nota separada no MVP.

**RQ-32 — Mecanismo de avaliação.** A avaliação do MVP deve utilizar regras estruturadas e critérios configurados previamente pelo administrador, sem depender de IA. Os critérios concretos de correspondência e seus testes positivos e negativos devem ser especificados no projeto técnico e na preparação dos desafios.

**RQ-33 — Observações não reconhecidas.** Observações não reconhecidas pelo mecanismo devem ser preservadas e identificadas como não reconhecidas. O feedback deve explicar que isso não significa necessariamente que estejam erradas. O MVP não precisa de fila administrativa para revisão dessas observações. Observações duplicadas são preservadas; o mesmo problema esperado não deve ser contado mais de uma vez.

**RQ-34 — Teste de avaliação antes da publicação.** O administrador deve poder testar a avaliação de um desafio antes de publicá-lo, usando exemplos positivos e negativos. Esses testes não devem gerar tentativas reais de aprendizes nem aparecer no histórico do aprendiz.

### 6.4 Versionamento e ciclo de vida dos desafios

**RQ-18 — Versionamento após tentativas.** Antes da primeira tentativa enviada, o administrador pode editar o desafio normalmente. Depois da primeira tentativa, alterações que possam mudar o conteúdo educacional, a interpretação do desafio ou a avaliação exigem uma nova versão ou um novo desafio. Isso inclui alterações no código, nos problemas esperados, nos critérios de avaliação e em explicações pedagógicas cujo significado mude. Correções puramente editoriais que não alterem o sentido, como corrigir um erro de digitação, não exigem nova versão. Cada tentativa deve permanecer associada à versão exata analisada.

**RQ-19 — Arquivamento e envio.** Desafios arquivados devem desaparecer do catálogo normal e não aceitar novas tentativas. Se o aprendiz já estiver com a página aberta, pode continuar consultando o conteúdo, mas o backend deve impedir o envio enquanto o desafio estiver arquivado. Tentativas anteriores permanecem preservadas. Como não há rascunhos persistidos, o sistema deve informar o bloqueio; quando possível, deve manter o texto na página e permitir copiá-lo antes de sair.

**RQ-25 — Acesso administrativo.** O sistema deve restringir funcionalidades administrativas a usuários autorizados. A criação do primeiro administrador deve ocorrer por procedimento controlado, fora do cadastro público. Convites e gestão de múltiplos administradores ficam fora do MVP.

**RQ-26 — Arquivamento em vez de exclusão.** O administrador deve poder arquivar desafios. A interface administrativa não deve oferecer exclusão permanente de desafios com tentativas ou referências históricas associadas.

**RQ-35 — Edição e publicação de versões.** A regra de edição segue RQ-18: alterações sem impacto semântico podem ser feitas na versão atual; alterações que afetem conteúdo, interpretação ou avaliação após a primeira tentativa exigem nova versão ou novo desafio.

**RQ-36 — Identidade e integridade das versões.** O desafio deve manter uma identidade lógica estável entre versões, enquanto cada versão preserva seu próprio conteúdo e critérios. As tentativas devem apontar para a versão exata. O catálogo deve apresentar a complexidade de versionamento de forma simples, sem expor identificadores técnicos.

**RQ-37 — Nova versão durante análise aberta.** Se uma nova versão for publicada enquanto o aprendiz estiver analisando a versão anterior, ele pode continuar consultando o conteúdo antigo, mas não pode enviar uma tentativa para a versão desatualizada. O sistema deve permitir copiar o texto não enviado, carregar a versão atual e revisar a análise antes do envio. O texto é mantido apenas temporariamente na interface; pode ser perdido em caso de recarga, fechamento ou falha do navegador.

**RQ-38 — Arquivamento durante análise aberta.** Se o desafio for arquivado enquanto o aprendiz estiver analisando, o sistema deve bloquear o envio, informar o motivo e, quando possível, manter o texto não enviado na página e oferecer opção de copiá-lo. Não há persistência de rascunho no servidor.

**RQ-39 — Reativação.** O administrador pode reativar desafio arquivado usando a versão válida atual. A reativação, por si só, não exige nova versão. Novas tentativas ficam permitidas enquanto o desafio estiver publicado e respeitam as regras de RQ-18.

**RQ-51 — Indicador de versão nova.** Quando houver uma nova versão de desafio já analisado, o catálogo deve manter o status “Já analisado” e mostrar o indicador “Nova versão disponível”. Tentativas anteriores permanecem preservadas.

### 6.5 Histórico, tentativas e proteção do conteúdo não enviado

**RQ-20 — Ausência de rascunhos persistidos.** O MVP não deve salvar análises não enviadas no servidor nem oferecer autosalvamento persistente.

**RQ-21 — Análises em andamento.** O texto de uma análise em andamento existe apenas no estado temporário da interface. Não há suporte a múltiplos rascunhos recuperáveis por desafio ou versão.

**RQ-22 — Indicador de salvamento.** Como não existe autosalvamento no MVP, a interface não deve exibir estados falsos de “salvo” ou “salvando”. Pode indicar que as alterações ainda não foram enviadas.

**RQ-41 — Comparação entre tentativas.** A comparação completa entre tentativas e a análise descritiva de evolução ficam fora do MVP. O sistema não deve atribuir nota numérica nem afirmar que uma melhoria em um único desafio comprova aprendizagem transferível.

**RQ-42 — Consultar feedback existente.** O aprendiz pode consultar o feedback mais recente disponível de um desafio sem criar nova tentativa. Para tentar novamente, deve iniciar explicitamente uma nova análise.

**RQ-43 — Saída com alterações não enviadas.** Se houver alterações não enviadas na página, o sistema deve avisar antes de sair ou navegar para outro conteúdo e oferecer as opções de continuar editando ou sair sem enviar. O aviso não garante recuperação após recarga, fechamento ou falha do navegador. Quando houver bloqueio por arquivamento ou nova versão, aplicam-se RQ-19, RQ-37 e RQ-38.

**RQ-44 — Falha de conexão durante envio.** Se houver falha de conexão durante o envio, o sistema deve informar o estado de forma clara e permitir recuperação segura. A solução deve distinguir, quando possível, se o servidor recebeu a tentativa; deve preservar o conteúdo temporário e impedir duplicação de tentativas ao repetir ou consultar o resultado.

**RQ-45 — Confirmação de envio vazio.** Antes de enviar uma tentativa sem observações, o sistema deve solicitar confirmação. O aprendiz pode voltar à análise ou confirmar o envio vazio. Uma tentativa confirmada é registrada e avaliada normalmente.

**RQ-46 — Tentativa imutável.** Após o envio, os dados da tentativa não podem ser alterados. Qualquer complemento exige uma nova tentativa, sem sobrescrever a anterior.

**RQ-47 — Avaliação pendente.** Após confirmação de recebimento da tentativa pelo servidor, a interface deve informar que a avaliação está pendente. O backend deve recuperar ou reprocessar a avaliação quando necessário, sem exigir novo envio e sem criar duplicatas. O feedback só aparece como concluído quando a avaliação realmente terminar.

**RQ-48 — Acesso administrativo a tentativas.** O MVP não deve disponibilizar uma interface administrativa para consultar tentativas individuais de aprendizes. Logs técnicos devem evitar registrar dados pessoais ou conteúdo de análise desnecessários.

**RQ-49 — Exclusão de rascunho.** Não se aplica ao MVP, pois não há rascunhos persistidos. O usuário pode descartar o texto temporário saindo da página após o aviso previsto em RQ-43.

**RQ-50 — Status do catálogo.** O catálogo usa somente “Não iniciado” e “Já analisado”. O status “Em andamento” não existe, pois análises não enviadas não são persistidas. Abrir um desafio, consultar feedback ou digitar uma análise não altera o status; o envio de ao menos uma tentativa altera para “Já analisado”.

**RQ-52 — Análise em versão antiga.** Não há rascunho persistido associado a versão antiga. Se uma versão nova for publicada durante a análise aberta, o comportamento é definido em RQ-37: permitir copiar o texto temporário, carregar a versão atual e revisar antes de enviar; não permitir envio da versão antiga.

### 6.6 Privacidade e conta

**RQ-40 — Exclusão de conta e retenção de dados.** O sistema deve oferecer um processo de solicitação de exclusão de conta e tratar os dados pessoais de acordo com a legislação aplicável, incluindo a LGPD, e com uma política documentada de retenção. A decisão detalhada sobre exclusão definitiva ou anonimização de registros de tentativas deve ser tomada antes da implementação dessa funcionalidade, considerando obrigações legais, necessidade de retenção e integridade dos dados históricos. Até essa definição, não se deve presumir que todos os registros serão apagados nem que todos serão mantidos anonimizados.

## 7. Regras de negócio consolidadas

**RN-01 — Autenticação.** O envio de análises e o acesso a funcionalidades pessoais exigem autenticação.

**RN-02 — Separação de privilégios.** Cadastro público cria apenas conta de aprendiz; não concede privilégios administrativos.

**RN-03 — Feedback após envio.** Feedback e solução de referência não podem ser exibidos antes do envio da tentativa correspondente.

**RN-04 — Avaliação sem nota.** O MVP usa feedback descritivo, sem nota numérica ou ranking.

**RN-05 — Critérios prévios.** A avaliação usa problemas esperados e critérios definidos antes da tentativa.

**RN-06 — Tentativas independentes.** Cada envio confirmado cria uma tentativa independente e imutável, vinculada ao aprendiz e à versão exata do desafio.

**RN-07 — Status pessoal.** Um desafio é “Não iniciado” se o aprendiz nunca enviou uma tentativa; caso contrário, é “Já analisado”. A versão nova é um indicador complementar.

**RN-08 — Publicação.** Apenas desafios publicados aparecem no catálogo e aceitam novas tentativas.

**RN-09 — Arquivamento.** Desafios arquivados não aceitam novas tentativas; registros existentes são preservados.

**RN-10 — Versionamento semântico.** Mudanças que possam afetar interpretação, conteúdo educacional ou avaliação após a primeira tentativa exigem nova versão ou novo desafio.

**RN-11 — Observações não reconhecidas.** Não reconhecimento não equivale automaticamente a incorreção; a observação deve ser preservada e contextualizada no feedback.

**RN-12 — Idempotência do envio.** Recuperar ou repetir uma operação de envio cujo recebimento já foi confirmado não pode criar uma tentativa duplicada.

**RN-13 — Sem rascunhos persistidos.** Análises não enviadas existem apenas temporariamente no navegador; avisos de saída são uma proteção contra perda acidental, não garantia de recuperação.

**RN-14 — Privacidade de autenticação.** Respostas de recuperação não revelam se o e-mail está cadastrado. Mudanças e redefinições de senha invalidam sessões existentes.

## 8. Requisitos não funcionais

Os requisitos abaixo descrevem qualidades e controles necessários. Métricas que dependem de ambiente e arquitetura serão definidas no projeto técnico, antes da implementação dos componentes afetados.

**RNF-01 — Segurança de credenciais.** Senhas devem ser armazenadas com algoritmo apropriado de hash para senhas, nunca em texto puro ou por criptografia reversível.

**RNF-02 — Segurança de autenticação.** A solução deve proteger tokens/sessões, aplicar expiração e invalidação efetivas, limitar tentativas de login e recuperação e reduzir enumeração de contas.

**RNF-03 — Autorização no servidor.** O backend deve validar permissões em operações protegidas, especialmente publicação/edição de desafios, leitura de dados pessoais e envio de tentativas. Ocultar botões na interface não substitui validação no servidor.

**RNF-04 — Confidencialidade do gabarito.** Solução de referência e critérios internos não podem ser enviados ao cliente antes do momento permitido por RQ-12 e RQ-27.

**RNF-05 — Integridade histórica.** Tentativas, feedbacks produzidos e versões de desafio devem permanecer consistentes e associados aos registros corretos.

**RNF-06 — Confiabilidade do envio.** O envio deve suportar falhas de rede e reprocessamento da avaliação sem perda de tentativa já confirmada ou criação de duplicatas.

**RNF-07 — Privacidade e minimização.** Coletar e registrar somente dados pessoais necessários. Logs devem evitar credenciais, tokens e conteúdo pessoal desnecessário. Política de retenção e exclusão deve considerar a LGPD.

**RNF-08 — Usabilidade e clareza.** A interface deve apresentar mensagens claras para validações, falhas de autenticação, envio pendente, avaliação pendente, bloqueio por arquivamento e publicação de nova versão. O aprendiz deve distinguir erro técnico de avaliação concluída.

**RNF-09 — Acessibilidade básica.** Controles essenciais devem ser utilizáveis por teclado, apresentar rótulos compreensíveis e manter contraste legível. A verificação será incorporada aos testes de interface.

**RNF-10 — Manutenibilidade.** Regras de avaliação, publicação e versionamento devem ser organizadas de modo que possam ser testadas e alteradas sem depender de modificações manuais ad hoc no banco de dados.

**RNF-11 — Testabilidade.** Regras críticas devem ter testes verificáveis, incluindo autenticação/autorização, privacidade da recuperação, imutabilidade, versionamento, arquivamento, avaliação e recuperação após falha.

**RNF-12 — Compatibilidade e desempenho.** A aplicação deve funcionar nas versões atuais dos navegadores desktop amplamente utilizados pelo público-alvo. Metas numéricas de tempo de resposta e volume serão definidas após a arquitetura e antes dos testes de desempenho, evitando inventar metas sem base.

## 9. Critérios de aceitação transversais

1. Um visitante consegue consultar catálogo, enunciado e código, mas não enviar análise nem obter solução de referência antes do envio.
2. Cadastro válido concede acesso sem confirmação de e-mail e não concede papel administrativo.
3. A recuperação apresenta a mesma mensagem neutra para e-mail cadastrado e não cadastrado.
4. Falhas repetidas de login e de recuperação acionam controles proporcionais sem revelar existência de conta.
5. Uma tentativa enviada fica imutável, vinculada ao usuário e à versão analisada.
6. Envio vazio exige confirmação; envio com observações incompletas é bloqueado com mensagens claras.
7. Uma tentativa recebida pelo servidor continua recuperável após falha de avaliação, sem duplicação.
8. Problemas esperados identificados e não identificados são apresentados separadamente; observações não reconhecidas são preservadas e não rotuladas automaticamente como erradas.
9. Uma identificação correta é reconhecida mesmo quando a justificativa precisa de melhoria.
10. A mesma ocorrência de problema esperado não é contada duas vezes na mesma tentativa.
11. Mudanças semânticas após a primeira tentativa geram nova versão; correções editoriais sem mudança de sentido não exigem nova versão.
12. Uma tentativa aberta não pode ser enviada se o desafio foi arquivado ou se uma versão nova tornou a versão aberta obsoleta.
13. O catálogo mantém somente dois status pessoais e apresenta “Nova versão disponível” como indicador complementar.
14. Análises não enviadas não são persistidas; o sistema alerta antes de sair e informa limitações de recuperação.
15. Logout, alteração de senha e redefinição de senha invalidam sessões conforme as regras definidas.
16. Ações administrativas são validadas pelo backend e não apenas pela interface.

## 10. Parâmetros técnicos a definir na arquitetura

Estes itens não reabrem decisões de produto; são parâmetros ou mecanismos necessários para implementar as regras:

- Armazenamento de JWT/sessão, duração efetiva do token de acesso, renovação e mecanismo de invalidação.
- Quantidade de falhas de login e duração da restrição temporária.
- Limites e intervalos para solicitações de recuperação por e-mail e origem, com proteção contra abuso.
- Implementação idempotente de envio e estratégia de reprocessamento de avaliação.
- Tamanho da página do catálogo e metas numéricas de desempenho.
- Esquema concreto das regras de correspondência da avaliação e conjunto de testes positivos/negativos por desafio.
- Procedimento operacional para criar o primeiro administrador.
- Política detalhada de exclusão/anonimização e retenção de dados, antes de implementar RQ-40.

## 11. Rastreabilidade e impacto

Os requisitos relacionados devem ser tratados em conjunto quando forem alterados:

| Tema | Requisitos relacionados |
|---|---|
| Cadastro, autenticação e recuperação | RQ-01, RQ-02, RQ-03, RQ-25, RNF-01 a RNF-03 |
| Catálogo e status | RQ-05, RQ-06, RQ-07, RQ-23, RQ-24, RQ-50, RQ-51 |
| Tentativas e feedback | RQ-09, RQ-10, RQ-11, RQ-12, RQ-13, RQ-15, RQ-28 a RQ-33, RQ-42, RQ-44 a RQ-47 |
| Publicação e versionamento | RQ-16 a RQ-19, RQ-26, RQ-27, RQ-34 a RQ-39, RQ-51, RQ-52 |
| Texto não enviado | RQ-19, RQ-20, RQ-21, RQ-22, RQ-37, RQ-38, RQ-43, RQ-49, RQ-52 |
| Privacidade e retenção | RQ-02, RQ-14, RQ-40, RQ-48, RNF-07 |
| Testes e confiabilidade | RQ-28, RQ-29, RQ-31 a RQ-34, RQ-44, RQ-47, RNF-05, RNF-06, RNF-11 |

## 12. Riscos conhecidos

- **Falsos negativos da avaliação:** uma observação válida pode não ser reconhecida pelas regras configuradas. Mitigação: feedback cuidadoso, exemplos de teste e preservação de observações não reconhecidas.
- **Falsa sensação de progresso:** acertar um desafio não prova transferência de conhecimento. O MVP não deve fazer essa afirmação.
- **Perda de análise não enviada:** sem rascunhos persistidos, falhas ou fechamento da página podem causar perda do texto. Avisos e opção de copiar reduzem, mas não eliminam o risco.
- **Abuso de autenticação/recuperação:** limites muito fracos permitem ataques; limites excessivos podem bloquear usuários legítimos. Os parâmetros precisam ser calibrados no projeto técnico.
- **Política de dados incompleta:** a política detalhada de retenção e exclusão deve ser concluída antes de implementar RQ-40.

## 13. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 0.1 | 18/10/2026 | Levantamento inicial de requisitos. | Superada |
| 0.2 | 19/10/2026 | Registro de decisões iniciais sobre proteção de análises não enviadas. | Superada |
| 1.0 | 20/10/2026 | Consolidação dos requisitos e das decisões discutidas; resolução de conflitos entre rascunhos, status do catálogo, histórico, versionamento e avaliação. | Baseline para modelagem e implementação do MVP |

## 14. Próxima etapa

Com esta baseline, a próxima fase é **Modelagem**. A sequência recomendada é:
1. Diagrama de contexto do sistema.
2. Casos de uso e descrições dos fluxos principais.
3. Modelo de domínio/conceitual para aprendiz, desafio, versão, tentativa, observação e avaliação.
4. Modelo entidade-relacionamento do banco, após validar os conceitos.

A política detalhada de retenção de RQ-40 e os parâmetros técnicos listados na seção 10 permanecem registrados como pendências específicas, sem impedir o início da modelagem.
