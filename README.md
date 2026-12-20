# MergeMentor

![CI](https://github.com/igorluna06/mergementor/actions/workflows/ci.yml/badge.svg)

Plataforma educacional para praticar **revisão de código**: o usuário analisa alterações em desafios inspirados em situações reais, registra os problemas que encontrou com justificativa e recebe feedback explicável sobre o que acertou e o que deixou passar.

> **Status:** em desenvolvimento.

## Stack

- **Backend:** Java 25, Spring Boot 4.2, Spring Data JPA, Maven
- **Banco de dados:** PostgreSQL 18, com migrações versionadas pelo Flyway
- **Testes:** JUnit, Testcontainers
- **Frontend (fase futura):** React + TypeScript

## Estrutura do repositório

```
mergementor/
├── backend/            # API REST (Spring Boot)
├── docs/               # Documentação de engenharia (concepção → entrega)
├── decisions/          # Registros de decisão de arquitetura (ADRs)
└── docker-compose.yml  # Banco de dados para desenvolvimento local
```

## Como executar (desenvolvimento)

Pré-requisitos: JDK 25 e Docker.

```bash
# 1. Subir o banco
docker compose up -d

# 2. Rodar a API
cd backend
./mvnw spring-boot:run
```
