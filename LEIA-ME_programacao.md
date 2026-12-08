# Mimetix — programação da fase 1 (Godot 4.3)

Abra o projeto na Godot 4.3 e aperte **F5**. A cena principal já é `cenas/fase_1.tscn`.

## Controles
A / D ou setas = andar · E ou Espaço = copiar a aparência do alvo · Enter / Espaço / toque = reiniciar (depois do fim).

## Scripts (pasta `scripts/`)
| Arquivo | Nó | O que faz |
|---|---|---|
| jogador.gd | jogador (CharacterBody2D) | andar, copiar aparência, esconder |
| alvo.gd | alvo (CharacterBody2D) | patrulha, distração, visão para a frente |
| esconderijo.gd | esconderijo (Area2D) | marca o alien como escondido |
| porta.gd | porta (Area2D) | saída; só vence com a aparência copiada |
| jogo.gd | Jogo (Node) | suspeita, vitória, derrota, reinício |
| hud.gd | HUD (CanvasLayer) | barra de suspeita e mensagens |
| acoes.gd | (sem nó) | cria as teclas sozinho |

## O que mudou na fase_1.tscn
- `inimigo` (Sprite2D) virou `alvo` (CharacterBody2D) com o mesmo desenho, e foi movido de x=1393 para **x=1200** (placeholder).
- `esconderijo` virou Area2D (mesmo desenho e posição). Ele já fica na frente do alien pela ordem dos nós.
- Novos: `porta` (placeholder em x=1500, usa `porta1.png`), `Jogo`, `HUD`.
- O `chao` e o `jogador` continuam iguais (o alien agora usa gravidade).

## Atualização
- Alvo patrulha o mapa inteiro (`x_min` 90 a `x_max` 1494) e passa por trás do esconderijo sem colidir; o alien escondido não é visto.
- Nó `paredes` (esquerda, direita, teto) impede o alien de sair da tela.
- Detecção mais rápida: `Jogo.subida_por_seg` = 65 (~1,5 s para ser pego).

- Tela de **GAME OVER** (nó `HUD/TelaGameOver`): aparece com fade quando o alien é detectado, o alvo congela, e a dica de reiniciar pisca depois de 1 s (`Jogo.atraso_reinicio`). Texto, cor e tamanho se editam no Inspetor.
- Barra de suspeita agora tem fundo e preenchimento vermelho visíveis.

## Para o level design
- Todos os números aparecem no Inspetor: velocidade, alcance de visão, `x_min`/`x_max` da patrulha, tempos de distração.
- Mais móveis: duplique o nó `esconderijo` (Ctrl+D) e mova.
- `mostrar_visao` no alvo desenha o cone de visão (desligue no final).
- Se um desenho olhar para a esquerda, marque `arte_olha_para_esquerda`.

## Mecânicas extras (desligadas)
- `alvo.chance_virar` (ex.: 0.15): o alvo para e olha para trás.
- `jogador.tempo_disfarce` (ex.: 15): a aparência copiada acaba depois de N segundos.

## Se aparecer erro de "Could not find type"
Os scripts não usam mais `class_name`, então esse erro não deve mais acontecer. Se acontecer, apague scripts antigos que sobraram (`Jogador.gd`, `Chefe.gd`, `Alvo.gd` com maiúscula) e use **Projeto → Recarregar projeto atual**.

## Teste feito
Rodei a fase na Godot 4.3 (headless) com um teste automático: pousar no chão, andar, esconder, roubo (longe / alvo olhando / alvo distraído), vitória na porta, derrota por suspeita e "escondido não é visto". Tudo passou.

Obs.: os arquivos do Construct 3 (`project.c3proj`, `layouts/`, `eventSheets/`, `timelines/`, `flowcharts/`, `icons/`, `llm-context.md`) são sobras e podem ser apagados.
