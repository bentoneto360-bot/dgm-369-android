# Arquitetura técnica

## Cliente Android

- Flutter/Dart com Material 3 e identidade visual escura violeta/lilás.
- Estado de interface local separado da camada de persistência.
- Persistência offline planejada com SQLite/Drift ou armazenamento local equivalente.
- Lembretes Android por notificações locais, respeitando permissões e canais.
- Temporizador local independente de conexão.

## Backend

- API TypeScript executada em serviço privado/seguro.
- PostgreSQL gerenciado no Neon.
- Autenticação por provedor seguro; nunca armazenar senhas em texto puro.
- Todas as consultas e mutações devem validar a identidade e o escopo do usuário no servidor.
- Segredos apenas em variáveis de ambiente do serviço, nunca no app Flutter ou Git.

## Banco

O projeto Neon já contém a estrutura inicial:
profiles, growth_cycles, daily_entries, window_assessments, tasks, routine_items, practice_sessions, hydration_logs, meal_logs e ai_assessments.

Antes de produção, adicionar migrações versionadas, chaves estrangeiras e índices complementares, políticas de isolamento por usuário, auditoria e testes de integridade. Não confiar em user_id enviado pelo cliente sem validar a sessão no servidor.

## IA

A avaliação por IA deve ocorrer exclusivamente no servidor. O modelo recebe apenas os dados necessários e autorizados pelo usuário. A resposta deve separar observações, hipóteses e sugestões; oferecer uma próxima ação prática; não realizar diagnóstico clínico; não prometer resultados; permitir desativar a análise por IA.

## Privacidade

- Consentimento explícito para análise por IA e notificações.
- Coleta mínima de dados.
- Exportação e exclusão de dados pessoais.
- HTTPS em trânsito e controles de acesso no banco.
- Nenhuma chave ou connection string no repositório.

## Pipeline Android

O workflow do GitHub Actions prepara a plataforma Android com Flutter, executa análise e testes e gera APK release como artefato. A assinatura de produção requer keystore e segredos configurados pelo proprietário; não incluir chaves no Git.
