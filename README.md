# AutoFlow — banco de dados gerenciado

Este repositório provisiona o Amazon RDS PostgreSQL, uma tabela DynamoDB de usuários e as regras de rede do RDS. O
schema relacional e as migrations Flyway pertencem ao backend em
[`autoflow`](https://github.com/autoflow-fiap/autoflow).

## Arquitetura

O root `infra/` declara RDS PostgreSQL 17 privado, subnet group e Security Groups. Consome VPC e subnets do State de
`autoflow-infra`; o backend Spring Boot usa o RDS para dados de negócio. A Lambda de autenticação consulta credenciais
no DynamoDB por chave derivada com HMAC e não acessa diretamente o RDS.

| Configuração declarada em Terraform | Valor |
|---|---|
| Instância e armazenamento | `db.t3.micro`, 20 GB `gp3` |
| Acesso público | Desativado |
| Criptografia | Ativada |
| Retenção de backup | 1 dia |
| Snapshot final | Obrigatório |
| Proteção contra remoção | Ativada |
| Enhanced Monitoring | Desativado |

A tabela DynamoDB usa cobrança sob demanda, criptografia em repouso, recuperação point-in-time e proteção contra
remoção. Senhas devem ser armazenadas apenas como hashes fortes produzidos pela aplicação, nunca em texto puro.

O modelo relacional está no [diagrama ER](docs/diagrama-er.md); a justificativa para PostgreSQL e a separação entre
infraestrutura e schema estão em [RFC-001](docs/RFC-001.md). O contrato de API e autenticação está no
[guia OpenAPI](https://github.com/autoflow-fiap/autoflow/blob/develop/docs/openapi/README.md) e na
[coleção Postman](https://github.com/autoflow-fiap/autoflow/blob/develop/backend/postman/autoflow-serverless-auth.postman_collection.json).

## Fase 4 — infraestrutura de persistência

Os novos serviços estão em [Atendimento/OS](https://github.com/autoflow-fiap/autoflow-ordemservico), [Billing](https://github.com/autoflow-fiap/autoflow-billing) e [Execution](https://github.com/autoflow-fiap/autoflow-execucao). PostgreSQL para Atendimento/Billing e DynamoDB para Execution permanecem preferências condicionadas; este repositório ainda descreve a configuração RDS da baseline da Fase 3. A divisão específica do ownership Terraform e dos recursos de persistência da Fase 4 será delimitada durante a implementação.

A fundação local preparada usa instâncias PostgreSQL 16 independentes para Atendimento e Billing, além de ExtendDB como emulador local compatível com DynamoDB. Essa preparação não comprova configuração ou implantação AWS, não torna ExtendDB equivalente ao DynamoDB gerenciado e não antecipa a atribuição dos roots AWS.

## Validar localmente

Com Terraform 1.16.5 e Python:

```bash
terraform fmt -check -recursive infra
terraform -chdir=infra init -backend=false -input=false
terraform -chdir=infra validate
python -m unittest discover -s scripts -p 'test_*.py' -v
```

Esses comandos não acessam a AWS. Um Plan remoto usa as credenciais e os Terraform States configurados para o ambiente;
consulte [Variables e Secrets](docs/variables-and-secrets.md).

## CI/CD e ambientes

- `ci.yml` executa testes e validação Terraform em Pull Requests para `develop`/`main` e pushes para essas branches e
  `feature/**`, sem credenciais AWS.
- `pr-automatico.yaml` solicita Pull Request para `develop` após pushes em branches diferentes de `develop`.
- `pipeline.yml` recebe `push` e `workflow_dispatch` em `develop`/`main`. O gate valida a CI do mesmo repositório, branch
  e SHA. As Repository Variables `AUTO_CD_ENABLED_HOMOLOG` e `AUTO_CD_ENABLED_PRODUCTION` controlam o Plan automático;
  `develop` usa a primeira e `main` a segunda. Somente o valor literal `true` habilita o Plan; esse caminho não executa
  Apply. `develop` seleciona `homolog`; `main` seleciona `production`.
- `workflow_dispatch` executa Plan por padrão. Apply exige `apply=true` e
  `TERRAFORM_APPLY_APPROVAL_CONFIGURED=true`. O workflow verifica Required reviewers e a política do Environment para
  limitar `homolog` a `develop` e `production` a `main`; `main` também exige branch protegida.
- O Plan é criptografado e vinculado à execução e ao commit. Apply valida sua integridade e aplica o Plan produzido
  naquele fluxo; o guard do RDS bloqueia exclusões e substituições.

Configure as proteções de branch para exigir Pull Request e checks de CI. Os workflows dos repositórios são
independentes; a ordem de provisionamento e os gates estão descritos no [guia de CI/CD](docs/ci-cd-automatico.md) e no
[runbook de implantação](https://github.com/autoflow-fiap/autoflow-infra/blob/develop/docs/api-gateway/runbook.md).

## Documentação relacionada

- As [regras funcionais oficiais da Fase 4](https://github.com/autoflow-fiap/autoflow/blob/develop/docs/requisitos-funcionais-fase-4.md) e a [ADR-009](https://github.com/autoflow-fiap/autoflow/blob/develop/docs/adr/ADR-009-persistencia-integracao-pagamento.md) registram PostgreSQL para Atendimento/Billing e DynamoDB para Execution como preferências condicionadas. Dados legados são descartáveis; a validação operacional AWS permanece adiada. A configuração e os recursos descritos neste repositório continuam sendo a baseline da Fase 3 até mudança autorizada.
- [Integração com API Gateway](docs/api-gateway.md)
- [Seeds de demonstração](docs/seeds-demonstracao.md)
- [Variables e Secrets](docs/variables-and-secrets.md)
- [README do root Terraform](infra/README.md)
