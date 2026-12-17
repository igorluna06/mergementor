# ADR-002 — Frontend e backend na mesma origem

| Campo | Valor |
|---|---|
| Identificador | ADR-002 (decisão AD-02 do MM-MOD-009) |
| Status | **Aprovada** |
| Data | 24/11/2026 |
| Decisor | Igor |
| Documento relacionado | `docs/04-arquitetura/MM-MOD-009_Arquitetura_do_Sistema.md` |
| Fase | 4. Arquitetura e projeto técnico |

## 1. Contexto

Era preciso definir como o frontend (React, SPA) chega ao navegador e como se relaciona com a API do backend. A decisão parece ser de deploy, mas condiciona a autenticação, porque o navegador aplica regras diferentes quando frontend e API estão em **origens** distintas (combinação de protocolo, domínio e porta):

- **[Fato]** Com origens distintas, a API precisa liberar o acesso por CORS com credenciais. Além disso, cookies enviados entre sites ficam sujeitos às restrições crescentes dos navegadores.
- **[Fato]** O logout deve remover os dados de autenticação do navegador e invalidar a sessão no backend (RQ-03, DT-02). O RNF-02 exige proteger tokens e sessões.
- **[Fato]** O MVP não tem requisitos de escala, CDN ou SEO. O deploy é tratado na fase 8.

## 2. Alternativas consideradas

| Alternativa | Resumo | Avaliação |
|---|---|---|
| A. Spring Boot serve o frontend compilado | Um artefato; `/` e `/api` no mesmo processo | Mesma origem e operação mais simples. Em troca, acopla os builds e exige devolver o `index.html` nas rotas do React |
| B. Domínios separados | Frontend e API em hosts distintos | Deploys independentes, mas exige CORS com credenciais e cookies entre sites, ou token acessível ao JavaScript. **Descartada** por enfraquecer a proteção da sessão (RNF-02) |
| C. Proxy reverso | Servidor de entrada entrega os arquivos estáticos e encaminha `/api` ao backend | Mesma origem e deploys independentes. Em troca, um componente a mais |
| D. Renderização no servidor (Next.js e similares) | Servidor Node ao lado do Java | **Descartada**: nenhum requisito justifica um segundo runtime |

## 3. Decisão

1. O navegador acessa frontend e backend pela **mesma origem**.
2. O projeto usa **um único repositório (monorepo)**, com os diretórios `backend/` e `frontend/` separados e builds independentes.
3. Em desenvolvimento, o **proxy do servidor do frontend** encaminha as requisições da API para o backend.
4. O prefixo **`/api/`** fica reservado para os endpoints do backend. O frontend chama a API somente por caminhos relativos (`/api/...`), sem endereço fixo no código.
5. A escolha entre **A (Spring Boot serve os arquivos)** e **C (proxy reverso)** fica **adiada para a fase 8**. A alternativa A é apenas o **ponto de partida**, não uma decisão definitiva.

## 4. Consequências

**Positivas**
- Sem CORS, o que permite à sessão (AD-09) usar cookie com a configuração mais restritiva.
- O código é o mesmo nas alternativas A e C, então adiar a escolha não gera retrabalho.
- Frontend e backend evoluem em diretórios próprios, com ferramentas próprias.

**Negativas e cuidados**
- Mesmo na mesma origem, uma sessão baseada em cookie continua exigindo **proteção contra CSRF** (tratada na AD-09).
- Se a alternativa A for usada, o backend precisa devolver o `index.html` para as rotas do frontend que não começam com `/api/`.
- O prefixo `/api/` restringe as rotas do frontend: nenhuma tela pode usar esse caminho.

## 5. Decisões e documentos afetados

- **Decisões influenciadas:** AD-09 (sessão), AD-18 (convenções da API), AD-21 (estrutura do frontend), AD-23 (ambientes).
- **Pendência técnica criada:** PT-01 — escolher A ou C na fase 8.
- **Planejamento (fase 5):** a estratégia de Git deve considerar o monorepo.
- **Documentos anteriores alterados:** nenhum.

## 6. Rastreabilidade

RQ-03, RNF-02, RNF-03, DT-02 (MM-MOD-003), D12–D15 (MM-MOD-001), ADR-001.

## 7. Histórico

| Data | Alteração |
|---|---|
| 24/11/2026 | Alternativas analisadas; decisão aprovada pelo Igor com as definições 1 a 5. |
