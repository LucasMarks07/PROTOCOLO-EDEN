# PROTOCOLO ÉDEN

Um jogo de história com múltiplas escolhas e diferentes finais, feito em **SWI-Prolog** por **log.studios**.

Higor só queria sobreviver a mais uma prova de Arquitetura de Computadores. Mas no Centro de Informática da UFPB, um projeto secreto chamado **Éden** acabou de sair do controle... Cada escolha muda a história.

- **3 atos** · **56 caminhos** · **11 finais** (4 deles são vitórias)
- 6 tipos de minigame (frase, reflexo, apertar repetido, barra de timing, memória e sintonizar o walkie-talkie). Errou, a cena recomeça.
- Galeria de finais: todos começam bloqueados e vão sendo liberados conforme você joga (menu **[2] DETALHES E FINAIS**)
- Estatísticas ao terminar cada final (chance, raridade, caminhos, tempo da partida) e créditos
- Velocidade do jogo configurável: 1.0x, 1.5x, 2x e 3x (menu **[3] CONFIGURAÇÕES**)

**Apresentação do projeto:** https://lucasmarks07.github.io/PROTOCOLO-EDEN/

## Como jogar

**Jeito mais fácil:** baixe o instalador `Instalar Protocolo Eden.exe` na aba **Releases** deste repositório e siga os passos. Ele cria o ícone na Área de Trabalho.

**Pelo código:**


1. Instale o [SWI-Prolog](https://www.swi-prolog.org/download/stable). Na instalação, marque **"Add swipl to the system PATH"**.
2. Dê dois cliques em **`Protocolo Eden.exe`**. O jogo abre numa janela própria, maximizada.
   - Na primeira vez, o Windows pode mostrar *"O Windows protegeu o computador"*, porque o app não tem assinatura digital. Clique em **Mais informações → Executar assim mesmo**.
   - Para criar um atalho na Área de Trabalho: botão direito no `.exe` → **Mostrar mais opções → Enviar para → Área de trabalho (criar atalho)**.
   - O `.exe` precisa ficar na mesma pasta da pasta `src`.

Também dá para abrir pelo terminal, na pasta do projeto:

```
swipl -g iniciar src/main.pro
```

> A música usa o PowerShell, então só toca no **Windows**. Em Linux/macOS o jogo funciona normalmente, só que sem som.

## Estrutura

| Arquivo | O que tem |
| `src/main.pro` | Carrega tudo e roda o menu principal |
| `src/funcionalidade.pro` | Caixas de texto, cores, entrada do jogador, grupo, inventário, minigame e checkpoint |
| `src/finais.pro` | Os 11 finais, a galeria de finais e a tela de detalhes |
| `src/ato_1.pro` | Prólogo e Ato I: a prova, o surto no CI e as fugas de carro e de circular |
| `src/ato_2.pro` | Ato II: Miguel, o plano, a sala da Katiane, equipamento e rota |
| `src/ato_3.pro` | Ato III: o centro de computação quântica e o confronto com a Éden |
| `src/audio.pro` | Música em segundo plano |
| `src/artsASCII.pro` | Títulos em ASCII |
| `src/audio/` | Trilhas e efeitos sonoros |
| `app/` | Código do lançador `Protocolo Eden.exe`, ícone e script de build |
| `progresso_salvo.txt` | Criado pelo jogo: finais vistos e velocidade escolhida |

## Os finais

| Final | Tipo | Chance (escolhendo no aleatório) |
|---|---|---|
| A Lazy Person | Fim da linha | 50% |
| Friends Even in Death | Fim da linha | 6,25% |
| The Runner | Sobreviveu | 16,4% |
| The Crash | Fim da linha | 16,4% |
| The Guilt | Fim da linha | 1,56% |
| The Darkness | Fim da linha | 2,73% |
| The Singularity | Fim da linha | 2,34% |
| Protocolo Éden | Vitória | 1,95% |
| A Price for Eden | Vitória | 0,59% |
| Humanity *(especial)* | Vitória | 1,37% |
| The Sacrifice *(especial)* | Vitória | 0,39% |

## Créditos

**log.studios**: Lucas Marques, Elves Presley e Jonas da Silva.
