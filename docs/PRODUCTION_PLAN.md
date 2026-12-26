# CASH RUN: POLICE CHASE
## Plano de Produção Profissional

> Decisão de produção: o protótipo HTML serviu apenas para validar a ideia. O jogo de verdade será construído nativamente no **Roblox Studio**, com personagens, câmera, física, veículos, animações, sons e multiplayer do próprio Roblox. Nada de tentar imitar Roblox dentro de uma página web.

---

# 1. Visão do jogo

## Fantasia
Você entra em uma cidade viva, invade um local, enche a mochila de dinheiro, foge da polícia a pé ou de carro e precisa escapar antes de ser preso ou perder o loot.

## Frase de venda
**Roube. Corra. Dirija. Escape.**

## Pilares
1. **Ação imediata** — em até 10 segundos o jogador entende o objetivo.
2. **Perseguição cinematográfica** — polícia, sirenes, carros, atalhos e decisões sob pressão.
3. **Risco e recompensa** — quanto mais loot, mais lento, mais procurado e maior o prêmio.
4. **Mobile primeiro** — controles simples, botões grandes, câmera confortável e mira assistida.
5. **Partidas curtas e rejogáveis** — sessões de aproximadamente 6 minutos.

## Público
Jogadores de Roblox que gostam de ação, perseguição, carros, tiro leve e partidas rápidas com amigos.

---

# 2. Escopo da versão 1.0

## Entra no lançamento
- 1 distrito urbano completo e polido
- 12 a 16 jogadores por servidor
- Papéis: ladrões e policiais
- 4 locais de roubo: banco, joalheria, eletrônicos e armazém
- Sistema de loot, mochila, peso e nível de procurado
- 3 armas: pistola, SMG e escopeta
- 4 veículos: carro comum, táxi, esportivo e viatura
- Polícia jogável + bots de apoio quando houver poucos jogadores
- Pontos de fuga dinâmicos
- Prisão, respawn e recompensas
- Progressão: cash, reputação, nível e desbloqueios
- Cosméticos: skins de carro, mochilas, trilhas e emotes
- HUD mobile, minimapa, objetivos e tutorial jogável
- Sons, música, sirenes, tiros, motor e feedback de impacto
- DataStore, leaderboards e servidores privados
- Português e inglês

## Não entra na versão 1.0
- Cidade gigante sem necessidade
- História longa/campanha
- Sistema de troca entre jogadores
- Casas compráveis
- Dezenas de armas e carros
- Qualquer sistema que não fortaleça o loop principal

Regra de estúdio: **pouco conteúdo excelente vale mais que muito conteúdo mediano.**

---

# 3. Estrutura de produção

Como uma empresa séria, o projeto será dividido em departamentos, mesmo que executados por nós:

| Área | Responsabilidade |
|---|---|
| Direção | Visão, escopo, prioridades e aprovação de qualidade |
| Game Design | Loop, regras, balanceamento, progressão e monetização |
| Programação | Sistemas, multiplayer, segurança, veículos, armas e IA |
| Arte 3D | Cidade, personagens, carros, armas e objetos |
| Animação | Corrida, mira, tiro, entrada no carro, prisão e emotes |
| UI/UX | HUD, menus, tutorial e controles mobile |
| Áudio | Música, sirenes, tiros, motor, interface e ambiente |
| QA | Testes, bugs, performance e compatibilidade |
| Live Ops | Atualizações, eventos, métricas e comunidade |

---

# 4. Step-by-step de produção

## FASE 0 — Pré-produção
**Objetivo:** saber exatamente o que será construído antes de programar.

### Tarefas
1. Fechar nome, identidade visual e público.
2. Escrever o Game Design Document.
3. Definir loop principal, regras e condições de vitória.
4. Desenhar o mapa em papel/planta.
5. Definir armas, carros, locais de roubo e progressão.
6. Definir padrão visual: cores, iluminação, UI e personagens.
7. Criar lista de riscos técnicos.

### Entregável
Documento de design aprovado e mapa desenhado.

### Gate de qualidade
Qualquer pessoa deve conseguir explicar o jogo em 15 segundos.

---

## FASE 1 — Protótipo jogável no Roblox Studio
**Objetivo:** provar que andar, correr, pular e perseguir é divertido.

### Tarefas
1. Criar place limpo no Roblox Studio.
2. Configurar personagem R15 e câmera em terceira pessoa.
3. Construir uma rua de teste com caixas cinzas (greybox).
4. Implementar sprint, stamina e pulo.
5. Criar um policial bot que persegue o jogador.
6. Criar uma caixa de loot e uma zona de fuga.
7. Testar no celular desde o primeiro dia.

### Entregável
Protótipo feio, mas jogável no Roblox de verdade.

### Gate de qualidade
- Controles respondem sem atraso perceptível.
- Câmera não briga com o jogador.
- Perseguição gera tensão mesmo sem arte final.

---

## FASE 2 — Cidade greybox
**Objetivo:** construir o mapa pela gameplay, não pela aparência.

### Tarefas
1. Montar ruas, cruzamentos, calçadas e quarteirões.
2. Posicionar banco, joalheria, eletrônicos e armazém.
3. Criar delegacia, prisão, esconderijo e garagem.
4. Criar atalhos, becos, rampas, telhados baixos e rotas de fuga.
5. Posicionar spawns de jogadores, carros e loot.
6. Testar tempos de deslocamento a pé e de carro.
7. Eliminar ruas mortas e áreas sem função.

### Entregável
Distrito completo em blocos simples, com rotas testadas.

### Gate de qualidade
- Nenhum ponto importante fica a mais de 35 segundos a pé.
- Toda rota principal tem pelo menos uma alternativa.
- O jogador nunca fica preso sem saída.

---

## FASE 3 — Sistemas principais
**Objetivo:** transformar o mapa em jogo.

### Tarefas
1. Sistema de rodadas: lobby, preparação, ação, resultados.
2. Seleção e balanceamento de papéis.
3. Loot, mochila, peso, velocidade e nível de procurado.
4. Pontos de fuga dinâmicos.
5. Prisão, libertação, morte e perda de loot.
6. Recompensas para ladrões e policiais.
7. HUD de objetivo, tempo, loot, vida e procurado.
8. Minimapa e seta de objetivo.

### Entregável
Partida completa do início ao fim.

### Gate de qualidade
- Uma partida inteira funciona sem intervenção manual.
- Jogador novo entende o objetivo sem ler texto longo.
- Perder também é divertido e rápido de tentar de novo.

---

## FASE 4 — Armas e combate
**Objetivo:** combate simples, responsivo e justo no mobile.

### Tarefas
1. Pistola como arma inicial.
2. SMG rápida e escopeta de curta distância.
3. Mira em terceira pessoa com assistência mobile.
4. Recarga, munição, dispersão, recuo e dano por distância.
5. Animações de segurar, mirar, atirar e recarregar.
6. Tracer, impacto, faísca, som e hitmarker.
7. Validação no servidor para evitar exploits.
8. Balanceamento para não transformar o jogo em shooter genérico.

### Entregável
Combate funcional para ladrões e policiais.

### Gate de qualidade
- Atirar parece forte: som, recuo, impacto e feedback imediatos.
- Jogador mobile consegue acertar sem precisão de PC.
- Nenhuma arma domina todas as situações.

---

## FASE 5 — Veículos
**Objetivo:** perseguições de carro serem o momento “uau” do jogo.

### Tarefas
1. Sistema de entrar/sair do carro.
2. Direção, aceleração, freio, ré e drift leve.
3. Câmera de direção separada da câmera a pé.
4. Carro comum, táxi, esportivo e viatura.
5. Dano visual, fumaça, pneus e destruição.
6. Sirene, luzes da viatura e buzina.
7. Colisões justas, sem prender o carro em objetos.
8. IA de viatura quando não houver policiais suficientes.

### Entregável
Perseguição completa a pé e de carro.

### Gate de qualidade
- Dirigir no celular é fácil em menos de 1 minuto.
- Carro não capota por qualquer toque.
- Fugir de carro é emocionante, mas não invencível.

---

## FASE 6 — Polícia e IA
**Objetivo:** pressão constante, mas justa.

### Tarefas
1. Bots policiais com patrulha, perseguição e prisão.
2. Pathfinding para não ficarem presos em paredes.
3. Níveis de agressividade conforme estrelas de procurado.
4. Reforços graduais, não explosão injusta de inimigos.
5. Viaturas de apoio e bloqueios leves.
6. Comportamento diferente para solo e multiplayer.

### Entregável
Modo solo divertido e multiplayer equilibrado.

### Gate de qualidade
- Jogador solo consegue vencer com habilidade.
- Polícia não atravessa paredes nem prende instantaneamente.
- A dificuldade sobe porque o jogador ficou ganancioso.

---

## FASE 7 — Arte final
**Objetivo:** identidade visual própria e memorável.

### Direção de arte
- Bonequinhos blocky estilizados, sem copiar assets de terceiros.
- Cidade limpa, colorida e legível no celular.
- **Cidade no pôr do sol** (decisão aprovada): luz dourada, céu laranja/rosa, sombras longas e neon apenas como acento.
- Prédios com silhuetas e cores próprias.
- Loot brilhante e fácil de reconhecer.
- UI grande, contraste alto e poucos elementos.

### Tarefas
1. Modelar fachadas, interiores e props.
2. Criar carros e armas originais.
3. Uniformes, mochilas e acessórios.
4. Iluminação, céu, névoa e pós-processamento leve.
5. Placas, grafites originais e detalhes urbanos.
6. Ícone, thumbnails e imagens promocionais.

### Gate de qualidade
- Screenshot do jogo é reconhecível sem logo.
- Nada importante se mistura com o cenário.
- Performance continua boa em celular intermediário.

---

## FASE 8 — Animação, som e game feel
**Objetivo:** fazer cada ação parecer profissional.

### Tarefas
1. Corrida, sprint, pulo, queda, mira e recarga.
2. Entrar/sair do carro e dirigir.
3. Prisão, algemas, comemoração e emotes.
4. Passos, portas, cofre, dinheiro, tiros e impactos.
5. Motor, derrapagem, sirene e buzina.
6. Música dinâmica: exploração, perseguição e fuga.
7. Tremor de câmera, partículas, flashes e feedback de dano.

### Gate de qualidade
- Jogar sem som parece “faltando algo”.
- Cada recompensa tem som, movimento e confirmação visual.

---

## FASE 9 — Progressão e economia
**Objetivo:** motivo para voltar amanhã.

### Tarefas
1. Cash permanente e reputação.
2. Níveis de ladrão e policial.
3. Desbloqueio de armas, carros e cosméticos.
4. Missões diárias simples.
5. Ranking semanal.
6. Recompensa por fuga perfeita, prisão rápida e trabalho em equipe.
7. Salvar tudo com DataStore e proteção contra perda de dados.

### Gate de qualidade
- Primeira recompensa em menos de 3 minutos.
- Sempre existe um próximo objetivo visível.
- Progressão não quebra o balanceamento.

---

## FASE 10 — Monetização responsável
**Objetivo:** ganhar dinheiro sem destruir o jogo.

### Itens possíveis
- Skins de carros e armas
- Mochilas e trilhas cosméticas
- Emotes
- Servidor privado VIP
- Passe de temporada cosmético
- Dobro de reputação (sem vender vitória direta)
- Garagem com veículos cosméticos equivalentes

### Regra
Nada de pagar para ficar invencível. Monetização boa vende estilo, status e conveniência — não frustração.

---

## FASE 11 — QA profissional
**Objetivo:** lançar sem vergonha.

### Matriz de testes
- Celular Android fraco, intermediário e forte
- iPhone
- PC com teclado/mouse
- Console/controle, se liberado
- Solo, 2 jogadores, 8 jogadores e servidor cheio
- Internet lenta e queda de conexão
- Entrar no meio da rodada
- Morrer, ser preso, sair do carro e trocar de papel

### Metas
- 60 FPS em aparelhos intermediários sempre que possível
- Nenhum bug que trave a partida
- Nenhum exploit óbvio de velocidade, voo ou dinheiro infinito
- Carregamento rápido e tutorial claro

### Gate de qualidade
Só avança quando jogadores reais completam partidas sem ajuda nossa.

---

## FASE 12 — Beta fechado
**Objetivo:** ouvir jogadores antes do lançamento.

### Tarefas
1. Convidar 20 a 50 testadores.
2. Observar partidas sem explicar nada.
3. Medir onde morrem, desistem ou ficam confusos.
4. Ajustar tutorial, dificuldade e recompensas.
5. Corrigir os 10 problemas mais frequentes.
6. Testar ícone e thumbnail com cliques reais.

### Métricas-alvo iniciais
- 70%+ completam a primeira partida
- 35%+ jogam uma segunda partida na mesma sessão
- Sessão média acima de 8 minutos
- Retenção D1 buscando 20%+ no beta

---

## FASE 13 — Lançamento
**Objetivo:** publicar como produto, não como arquivo solto.

### Tarefas
1. Nome, descrição, ícone e thumbnails finais.
2. Configurar idade, gênero, dispositivos e servidores privados.
3. Publicar em horário de maior movimento.
4. Acompanhar erros, retenção e comentários nas primeiras 72 horas.
5. Hotfix rápido para bugs críticos.
6. Postar clipes curtos de perseguições e fugas.

---

## FASE 14 — Live Ops
**Objetivo:** manter o jogo vivo.

### Calendário
- Semana 1: correções e balanceamento
- Semana 2: novo cosmético/evento simples
- Mês 1: novo local de roubo ou veículo
- Mês 2: modo especial temporário
- Temporadas: passe, ranking e recompensas

Regra: atualizar com base em dados e pedidos reais, não por ansiedade.

---

# 5. Arquitetura técnica

```text
ReplicatedStorage
├─ Shared
│  ├─ Config
│  ├─ Remotes
│  ├─ WeaponData
│  ├─ VehicleData
│  └─ EconomyData
├─ Assets
│  ├─ Weapons
│  ├─ Vehicles
│  └─ Effects

ServerScriptService
├─ GameService
├─ RoundService
├─ RoleService
├─ LootService
├─ ArrestService
├─ WeaponService
├─ VehicleService
├─ PoliceAIService
├─ EconomyService
└─ DataService

StarterPlayerScripts
├─ CameraController
├─ MovementController
├─ WeaponController
├─ VehicleController
├─ HUDController
├─ MinimapController
└─ EffectsController
```

## Regras técnicas
- Servidor decide dinheiro, dano, prisão, loot e vitória.
- Cliente cuida de câmera, interface e efeitos.
- Nenhum valor importante é confiado ao cliente.
- Sistemas separados, sem um script gigante impossível de manter.
- Configurações de balanceamento centralizadas.
- Versões salvas e changelog a cada entrega.

---

# 6. Cronograma realista

| Etapa | Prazo estimado |
|---|---:|
| Pré-produção | 2 a 3 dias |
| Protótipo Studio | 3 a 5 dias |
| Cidade greybox + sistemas | 1 a 2 semanas |
| Armas + veículos + IA | 1 a 2 semanas |
| Arte + animação + áudio | 2 a 3 semanas |
| Progressão + monetização | 1 semana |
| QA + beta | 1 a 2 semanas |
| Lançamento | Após passar nos gates |

**Total:** aproximadamente 8 a 12 semanas de trabalho consistente para uma versão 1.0 séria.

Não é um jogo de uma tarde. É um produto.

---

# 7. Primeira sprint — começar agora

## Sprint 1: Fundação
1. Criar o place oficial no Roblox Studio.
2. Definir escala do mapa e personagem.
3. Implementar câmera em terceira pessoa confortável.
4. Implementar sprint e stamina.
5. Criar rua greybox com prédios simples.
6. Criar loot coletável.
7. Criar policial bot perseguidor.
8. Criar zona de fuga.
9. Testar no celular.
10. Gravar vídeo curto e avaliar: está divertido?

## Critério de aprovação da Sprint 1
Se correr do policial, pegar loot e escapar não for divertido ainda no greybox, não avançamos para arte. Corrigimos a base primeiro.

---

# 8. Padrão Rockstar aplicado à nossa escala

Não vamos fingir que temos orçamento da Rockstar. Vamos copiar o que importa:

- Obsessão por game feel
- Mundo coerente e cheio de detalhes com função
- Animação e som tratados como gameplay
- Nada entra só porque “seria legal”
- Testar, cortar, polir e testar de novo
- Lançar quando estiver pronto, não quando estivermos cansados

**Meta:** o melhor jogo de perseguição blocky do Roblox — não o maior, o mais bem acabado.
