# API Tarefas entre Amigos

API REST em **Java 17** e **Spring Boot** para cadastro de usuários, amizades (solicitar e aceitar), tarefas com dono, compartilhamento só entre **amigos já aceitos**, atualização de status e consultas. Os dados ficam no **H2** em arquivo (pasta `data/` na raiz do projeto, criada ao subir a aplicação).

## Requisitos

- Java 17  
- Maven no PATH (ou importar o `pom.xml` no IDE e rodar a classe principal)

## Executar

Na pasta do projeto:

```bash
mvn spring-boot:run
```

A API sobe na porta **8080** (configurável em `application.properties`).

## URLs úteis

| Recurso | Endereço |
|---------|----------|
| API | http://localhost:8080 |
| Swagger (documentação e testes) | http://localhost:8080/swagger-ui.html |
| Console H2 | http://localhost:8080/h2-console |

No H2, use a mesma **JDBC URL**, usuário e senha definidos em `src/main/resources/application.properties` (por padrão: arquivo `./data/tarefasdb`, usuário `sa`, senha vazia).

## Funcionalidades (resumo)

- **Usuários:** criar, listar e buscar por id.  
- **Amizades:** solicitar (`POST /amizades`), aceitar (`PUT /amizades/{id}/aceitar`), listar pendentes recebidas e listar amigos aceitos.  
- **Tarefas:** criar (dono obrigatório), listar as visíveis para um usuário (dono ou com quem foi compartilhada), listar só as do dono, ver detalhe (com `usuarioId` na query para permissão).  
- **Compartilhamento:** o dono compartilha com um amigo (`POST /tarefas/{id}/compartilhar`).  
- **Status:** dono ou quem tem acesso pode alterar (`PATCH /tarefas/{id}/status`).

Valores de **status da tarefa:** `PENDENTE`, `EM_ANDAMENTO`, `CONCLUIDA`.  
Corpos JSON e parâmetros estão descritos no **Swagger**.

## Endpoints principais

| Ação | Método | Caminho |
|------|--------|---------|
| Usuários | `POST`, `GET` | `/usuarios`, `/usuarios/{id}` |
| Solicitar amizade | `POST` | `/amizades` |
| Aceitar amizade | `PUT` | `/amizades/{id}/aceitar` |
| Pendentes (recebidas) | `GET` | `/amizades/pendentes/usuario/{id}` |
| Lista de amigos | `GET` | `/amizades/amigos/usuario/{id}` |
| Criar tarefa | `POST` | `/tarefas` |
| Tarefas visíveis ao usuário | `GET` | `/tarefas/usuario/{id}` |
| Tarefas do dono | `GET` | `/tarefas/proprietario/{id}` |
| Ver uma tarefa | `GET` | `/tarefas/{id}?usuarioId=` |
| Compartilhar | `POST` | `/tarefas/{id}/compartilhar` |
| Atualizar status | `PATCH` | `/tarefas/{id}/status` |

## Código

Pacote base: `com.tarefasamigos` — classe principal `TarefasAmigosApplication`.

## App cliente (Flutter)

Projeto na pasta **`app_tarefas_amigos`**. Com o Flutter instalado:

```bash
cd app_tarefas_amigos
flutter pub get
flutter run
```

Se faltarem pastas de plataforma (`android`, `ios`, etc.), rode `flutter create .` nessa pasta antes do `flutter run`.  
Configure a URL da API no app: **emulador Android** costuma ser `http://10.0.2.2:8080`; **computador / iOS Simulator** costuma ser `http://127.0.0.1:8080`; em **celular físico**, use o IP da máquina onde a API está rodando.
