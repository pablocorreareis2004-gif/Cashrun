# Sprint 1 — Fundação no Roblox Studio

## Objetivo
Provar, dentro do Roblox de verdade, que o loop básico é divertido:

**entrar no prédio → roubar loot → fugir da polícia → escapar ou ser preso.**

Sem arte final. Sem armas ainda. Sem carros ainda. Primeiro a fundação precisa ser sólida.

## Entregue nesta sprint

### Mundo greybox
- Distrito com cruzamento central
- Banco, joalheria, eletrônicos e armazém
- Esconderijo, prisão e zona ESCAPE com beacon
- Coberturas no centro e contadores dentro dos prédios
- 20 caixas de loot com valores diferentes

### Personagem e câmera
- Câmera clássica em terceira pessoa do Roblox
- Sprint com stamina
- Botão SPRINT grande para mobile
- Shift para sprint no PC
- FOV kick sutil ao correr
- Mochila visual que cresce conforme o loot

### Gameplay
- Loot com ProximityPrompt (segurar para roubar)
- Peso do loot reduz velocidade
- Nível de procurado de 1 a 5 estrelas
- 3 policiais bots com patrulha e perseguição por pathfinding
- Prisão por proximidade sustentada
- Zona de fuga com canalização de 4 segundos
- Cash escapado, fugas e prisões no leaderstats
- HUD mobile: loot, cash, objetivo, stamina, prisão/fuga e toasts

### Arquitetura
```text
src/
├─ client/Main.client.luau          HUD, sprint, câmera, feedback
├─ server/Main.server.luau          bootstrap
├─ server/Services/
│  ├─ WorldService.luau             greybox
│  ├─ PoliceService.luau            bots policiais
│  └─ GameService.luau              loot, prisão, fuga, cash
└─ shared/Config.luau               balanceamento central
```

O MVP monolítico anterior foi arquivado em `legacy/mvp-0.1/` e não faz parte do jogo atual.

## Como testar

### Com Rojo (recomendado)
1. Instale Roblox Studio, Rojo e o plugin do Rojo.
2. Na pasta do projeto, rode `rojo serve`.
3. Abra um **Baseplate vazio** no Studio.
4. Conecte o plugin do Rojo.
5. Aperte **Play**.

### Sem Rojo
Recrie a estrutura acima no Explorer e cole o conteúdo de cada arquivo no tipo certo:
- `Main.server.luau` → Script
- `Main.client.luau` → LocalScript
- Serviços e Config → ModuleScript

## Roteiro de teste (10 minutos)
1. Nasça no HIDEOUT e corra até o BANK.
2. Roube 2 caixas e observe mochila, estrelas e velocidade.
3. Deixe um policial chegar perto e fuja usando sprint.
4. Vá até ESCAPE e fique na zona até escapar.
5. Repita pegando loot até ficar lento.
6. Deixe ser preso e confirme perda do loot e soltura.
7. Teste no celular: joystick, câmera, botão SPRINT e prompt de roubar.

## Critérios de aprovação
- [ ] Câmera confortável no PC e no celular
- [ ] Sprint responde na hora e stamina é legível
- [ ] Policial persegue sem ficar preso em paredes com frequência
- [ ] Roubar é claro sem tutorial escrito
- [ ] Fuga e prisão têm feedback visual óbvio
- [ ] Loop completo diverte mesmo no greybox

Se algum item falhar, corrigimos a fundação antes da Sprint 2.

## Fora desta sprint
- Armas
- Carros dirigíveis
- Arte final
- Rodadas multiplayer completas
- DataStore e monetização

Isso entra nas próximas sprints, na ordem do plano de produção.
