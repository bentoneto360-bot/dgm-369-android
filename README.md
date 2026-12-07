# DGM 3–6–9 — Jornada de 7 dias

Aplicativo Android em Flutter para acompanhar uma jornada pessoal de sete dias, organizar rotinas e desenvolver as nove janelas do método DGM.

## Estrutura do método

- **Dominar (1–3):** Corpo, Emoções e Consciência.
- **Governar (4–6):** Intelecto, Comunicação e Tecnologia.
- **Multiplicar (7–9):** Produção, Prosperidade e Legado.

Os sete temas são: Despertar, Organizar, Plantar, Cultivar, Corrigir, Produzir e Colher e multiplicar.

## Funcionalidades previstas

- Onboarding com disponibilidade, preferências e objetivos.
- Painel diário e jornada guiada de sete dias.
- Autoavaliação das nove janelas em escala observável de 1 a 5.
- Rotinas, tarefas, refeições e hidratação configuráveis.
- Temporizador para oração, meditação e contemplação.
- Histórico, evolução e reflexões.
- Sincronização segura com PostgreSQL no Neon e serviços de backend.

## Princípios éticos

Sem promessas de riqueza, cura ou resultados garantidos; sem diagnósticos clínicos; distinção clara entre fé, simbolismo e ciência; respeito ao descanso, à saúde, à autonomia e à liberdade de consciência.

## Estado

A estrutura inicial do banco PostgreSQL já foi criada no Neon. O aplicativo Flutter, API, autenticação, sincronização e pipeline de compilação Android serão adicionados nas próximas etapas. Não armazene credenciais, tokens ou chaves neste repositório.

## Desenvolvimento

Requer Flutter SDK estável e Android SDK.

    flutter pub get
    flutter analyze
    flutter test
    flutter build apk --release
