 Cadastro de Pessoas — Delphi + REST + FireDAC/PostgreSQL

Cadastro de **Pessoa/Endereço** em **3 camadas**, comunicação **REST/JSON** entre
Cliente e Servidor, persistência com **FireDAC + PostgreSQL**, **insert em lote**
performático (50.000+) e **rotina em Threads** de integração com o **ViaCEP**.

Código compatível com **Delphi Seattle ou superior** (sem inline var, sem multiline
strings; HTTP via Indy). Fontes em UTF-8 com BOM.

## Stack
- **Horse** (servidor REST) · **FireDAC + PostgreSQL** · **Indy** (HTTP)
- Cliente **VCL**

## Arquitetura
```
[ Cliente VCL ] --REST/JSON--> [ REST (Horse) -> Serviço -> Persistência (FireDAC) ] --> PostgreSQL
      |                                  |                          ^
  Client de API                  regra de negócio            Threads ViaCEP
```
Padrões aplicados:
Repository, Factory, DTO/Data Mapper, Unit of Work e injeção de dependência.

 Estrutura
```
database/                01-schema.sql (estrutura) + 02-indices-opcionais.sql
src/
├── server/
│   ├── Model/           Domínio (TPessoa abstrata, PF/PJ, factory, endereço)
│   ├── Data/            Persistência (repositories, unidade de trabalho, conexão)
│   ├── Business/        Regra de negócio (serviço, validações, exceções)
│   ├── REST/            Controllers Horse + middleware de erro
│   ├── Threads/         Integração ViaCEP (pool de workers)
│   ├── ServidorDesafio.dpr
│   └── server.ini       Conexão (host/porta/banco/usuário/senha/libpq)
├── shared/              Contrato compartilhado (DTOs, JSON, utilitários)
└── client/              Aplicação VCL (grade, editor, client de API)
tests/requests.http      Coleção HTTP para testar a API
```

 Como executar

 1. Banco
Crie o banco (UTF-8) e execute `database/01-schema.sql`
(e, opcionalmente, `database/02-indices-opcionais.sql`).

2. Servidor
1. Instale o Horse (`boss install` na raiz, ou via GetIt) — ver
   `src/server/COMO-ABRIR-O-PROJETO.md`.
2. Abra `src/server/ServidorDesafio.dpr` e **compile em Win64** (a `libpq.dll`
   dos PostgreSQL atuais é 64-bit; a bitness precisa casar).
3. Ajuste `src/server/server.ini` e deixe-o ao lado do executável.
4. Execute: sobe em `http://localhost:9000` (o banner informa plataforma e libpq).

 3. Cliente
Abra `src/client/ClienteDesafio.dpr`, compile e execute.
Botões: Atualizar, Novo, Editar, Excluir, Inserir Lote (50k), Atualizar CEPs.

 4. Testar
- **Postman**: importe `tests/CadastroPessoas.postman_collection.json` e execute as
  pastas na ordem (A1 → A8). Cada requisição valida automaticamente o status
  esperado (aba *Tests*), incluindo casos de erro (400/404/409), lote com
  duplicados e a integração ViaCEP.
- **Roteiro navegável**: abra `tests/roteiro-testes.html` no navegador — checklist
  completo (API, cliente e infraestrutura) com progresso salvo localmente.
- Alternativa leve: `tests/requests.http` (extensão REST Client do VS Code).

 Endpoints
| Método | Rota | Descrição |
|---|---|---|
| GET | `/pessoas` | Lista pessoas |
| GET | `/pessoas/:id` | Pessoa com endereços e integração |
| POST | `/pessoas` | Insere pessoa (+ endereços) em transação única |
| PUT | `/pessoas/:id` | Atualiza |
| DELETE | `/pessoas/:id` | Remove (cascade) |
| POST | `/pessoas/lote` | Insere lote; duplicados são ignorados e reportados |
| POST | `/integracao/cep` | Dispara a integração ViaCEP (threads) |

Erros: `{ "erro": "mensagem" }` com status adequado
(400 validação, 404 não encontrado, 409 conflito, 500 interno).


