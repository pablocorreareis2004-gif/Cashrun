# Cash Run: Police Chase

Jogo original para Roblox em produção profissional por sprints.

**Fantasia:** roubar, fugir da polícia e escapar com o loot.  
**Frase de venda:** Roube. Corra. Dirija. Escape.

> O jogo é construído nativamente no Roblox Studio. Os protótipos web em `prototype/` são apenas referência histórica e não representam o produto.

## Estado atual — Sprint 1: Fundação

- Distrito greybox com banco, joalheria, eletrônicos e armazém
- Câmera em terceira pessoa, sprint, stamina e botão mobile
- Loot com peso, mochila visual e nível de procurado
- 3 policiais bots com patrulha e pathfinding
- Prisão, zona ESCAPE, cash escapado e HUD completa
- Arquitetura modular: WorldService, PoliceService e GameService

Detalhes e roteiro de teste: [`docs/sprints/SPRINT_01.md`](docs/sprints/SPRINT_01.md)  
Plano completo: [`docs/PRODUCTION_PLAN.md`](docs/PRODUCTION_PLAN.md)

## Como abrir no Roblox Studio

### Com Rojo (recomendado)
1. Instale [Roblox Studio](https://create.roblox.com/), [Rojo](https://rojo.space/) e o plugin do Rojo.
2. Nesta pasta, rode:

```bash
rojo serve
```

3. Abra um **Baseplate vazio** no Studio.
4. Conecte o plugin do Rojo.
5. Aperte **Play**. Você nasce no HIDEOUT; roube um prédio e fuja para ESCAPE.

### Sem Rojo
Recrie esta estrutura no Explorer e cole o conteúdo dos arquivos:

```text
ServerScriptService
└─ Server
   ├─ Main (Script)                    ← src/server/Main.server.luau
   └─ Services
      ├─ WorldService (ModuleScript)   ← src/server/Services/WorldService.luau
      ├─ PoliceService (ModuleScript)  ← src/server/Services/PoliceService.luau
      └─ GameService (ModuleScript)    ← src/server/Services/GameService.luau

StarterPlayer
└─ StarterPlayerScripts
   └─ Client
      └─ Main (LocalScript)            ← src/client/Main.client.luau

ReplicatedStorage
└─ Shared
   └─ Config (ModuleScript)            ← src/shared/Config.luau
```

## Configurações recomendadas
- Avatar: **R15**
- Câmera: **Classic** (terceira pessoa)
- Dispositivos: Phone, Tablet, Computer
- Máximo de jogadores: 16 (alvo da versão 1.0)

## Regras de produção
1. Gameplay antes de arte final.
2. Mobile testado desde a primeira sprint.
3. Servidor decide loot, cash, prisão e fuga.
4. Cada sprint tem critérios de aprovação antes de avançar.
5. Nada de assets, nome ou identidade visual de outros jogos.
