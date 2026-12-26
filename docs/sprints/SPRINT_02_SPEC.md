# Sprint 2 — Especificação: Armas, Carros e Cidade Viva

> Preparada enquanto o teste da Sprint 1 aguarda um PC. Nenhum sistema entra sem passar pelo gate da Sprint 1.

## Objetivo da Sprint 2
Transformar a perseguição a pé em perseguição completa: **atirar, entrar no carro, fugir dirigindo e ser caçado por viatura.**

## 1. Armas

### Filosofia
Combate serve à perseguição. Arma boa aqui não é a que mata mais rápido; é a que cria espaço para fugir ou parar um fugitivo.

| Arma | Papel | Dano | Cadência | Pente | Recarga | Alcance |
|---|---|---:|---:|---:|---:|---:|
| Pistola | Inicial, equilibrada | 16 | 0,28s | 12 | 1,1s | Médio |
| SMG | Pressão de perto | 9 | 0,09s | 30 | 1,6s | Curto/médio |
| Escopeta | Parar quem está colado | 7x8 | 0,9s | 5 | 2,2s | Curto |

### Mobile
- Botão ATIRAR grande, lado direito
- Mira assistida: cone generoso + trava suave no alvo mais próximo da mira
- Sem botão de mirar separado na primeira versão: atirar já levanta a arma
- Recuo de câmera leve, hitmarker, som seco e tracer curto

### Segurança
- Cliente pede o tiro; servidor valida distância, cadência, munição e linha de visão
- Dano só no servidor
- Sem headshot instantâneo; cabeça = +50% de dano

## 2. Veículos

| Veículo | Papel | Velocidade | Aceleração | Controle | Vida |
|---|---|---:|---:|---:|---:|
| Carro comum | Fuga padrão | Média | Média | Fácil | 100 |
| Táxi | Ágil na cidade | Média | Alta | Muito fácil | 90 |
| Esportivo | Reta e estilo | Alta | Alta | Difícil | 80 |
| Viatura | Perseguição | Alta | Média | Fácil | 140 |

### Controles mobile
- Botão CARRO contextual para entrar/sair
- Ao dirigir: acelerador e freio grandes, direção por botões ou joystick
- Câmera afasta e sobe automaticamente
- Botão de nitro só no esportivo e na viatura

### Física e feel
- Drift leve, sem capotar por qualquer toque
- Dano visual progressivo: amassado, fumaça, fogo, quebra
- Sirene e luzes na viatura
- Som de motor por rotação, derrapagem e batida

## 3. Cidade viva (expansão do greybox)
- Becos com atalhos e rampas
- Estacionamento com carros roubáveis
- Posto de gasolina como ponto de risco/recompensa
- Bloqueios policiais leves em 4+ estrelas
- Props com função: caixas, lixeiras, barreiras, cones
- Placas e neon originais para leitura rápida do mapa

## 4. Polícia 2.0
- Viatura IA quando faltarem policiais humanos
- Reforço gradual por estrelas
- Policial a pé tenta prisão; viatura tenta encurralar
- Sem teleporte injusto: reforço entra pelas bordas do mapa

## Gate da Sprint 2
- [ ] Atirar no celular acerta sem frustração
- [ ] Entrar no carro leva menos de 2 segundos
- [ ] Dirigir é fácil em 1 minuto
- [ ] Viatura persegue sem travar no cenário
- [ ] Fugir de carro é forte, mas não invencível
- [ ] Performance estável em celular intermediário
