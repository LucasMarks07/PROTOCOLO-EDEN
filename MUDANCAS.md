# O que mudou no código

No código, toda mudança tem um comentário `% [CORREÇÃO]`, `% [MELHORIA]` ou `% [NOVO]` logo acima. Dá para achar todas com Ctrl+F.

## Bugs corrigidos

| # | Problema | Onde estava | Correção |
|---|---|---|---|
| 1 | Erro de sintaxe: seguir o Miguel depois de abandonar o Kaio quebrava o jogo | `processar_escolha4_2(1)` | Virou `chegada_liepe_sozinho` em `ato_2.pro` |
| 2 | Errar o 2º minigame de uma cena travava o jogo, porque a mesma variável `Resultado` era usada em todos os minigames | `minigame_fugir/4` | Novo `minigame/2` + `checkpoint/1` (explicado abaixo) |
| 3 | Machado + "Sair da sala" quebrava antes do minigame, porque `obter_numero` não tinha número salvo | `salvar_numero` | Não é mais necessário: o checkpoint sabe qual cena reiniciar |
| 4 | O circular travava | `tocar_musica('dangarompaAction2')` | Adicionado o `.mp3` |
| 5 | Menu [2] fechava o jogo | `processar_menu(2)` não existia | Agora abre a tela "Detalhes e finais" |
| 6 | Texto aparecia duplicado quando algo falhava | `escrever_lento/2` | Adicionado `!` na primeira cláusula |
| 7 | Códigos de cor apareciam como texto (`[H`, `[0m`) | `limpar_tela` e `ato_titulo_1` | Escapes corrigidos |

## Como o minigame funciona agora

```prolog
minigame("Desviar", 4)      % acertou a frase dentro de 4 s -> continua
                            % errou -> lança a exceção falhou_minigame

checkpoint(fuga_de_carro)   % roda a cena; se pegar falhou_minigame,
                            % mostra "WASTED" e roda a mesma cena de novo
```

Para criar uma cena com minigame, coloque o trecho num predicado e chame com `checkpoint(nome_da_cena)`. Não precisa mais de `salvar_numero` nem de `minigame_result`.

## Grupo: quem está vivo

Em vez de duplicar cada cena ("com Kaio", "sem Kaio"...), o jogo guarda quem está junto com o Higor:

```prolog
entrar_grupo(kaio)     sair_grupo(miguel)     com(kaio)     sem(kaio)
```

- `se(com(kaio), caixa_dialogo("Kaio", "..."))` mostra a fala só se o Kaio estiver vivo.
- `fala([miguel, higor], "Texto")` faz falar o Miguel se ele estiver no grupo; se não estiver, o Higor. É usado nas falas do roteiro que mudam de dono dependendo de quem sobreviveu.

## Cenas em formato de roteiro

As cenas longas do Ato III usam `cena/1`, que fica parecido com o roteiro escrito:

```prolog
cena([
    n("Texto do narrador"),
    "Marina":"Fala da Marina",
    eden("Fala da Éden"),          % caixa roxa, em maiúsculas
    musica('arquivo.mp3'),
    acao(checkpoint(minha_cena))   % chama qualquer predicado
])
```

## Outras melhorias

- **`tocar_musica` nunca derruba o jogo.** Se a música falhar (arquivo faltando, ou o computador não é Windows), o jogo continua em silêncio.
- **Menu em laço (`repeat`).** Os finais não chamam mais `iniciar` de dentro da partida, então a pilha não cresce.
- **Carregamento.** `ensure_loaded` com caminho relativo à pasta `src`: cada arquivo é carregado uma vez só.
- **Acentos.** `:- encoding(utf8).` em todos os arquivos.
- **Quebra de linha.** Falas e narrações longas quebram em várias linhas dentro da caixa, sem estourar a tela.
- **Menos espera.** As esperas depois de cada escolha caíram de 3–4 s para 1 s.
- **Texto da prova.** A cena da prova (que estava copiada duas vezes) virou `cena_prova(Item)`.
- **Galeria de finais.** Fica salva em `finais_salvos.txt` (ignorado pelo git) e aparece no menu.
- **Erros de digitação.** Corrigidos nos textos (ex.: "atrassado", "baisebol", "orda", "Igor").

## O que foi escrito do zero (seguindo o roteiro)

- **Ato I.** Fuga com o Kaio (carro e circular) e fuga depois de discutir com o Miguel.
- **Ato II (`ato_2.pro`).** Miguel no Liepe, os dois planos, The Guilt, sala da Katiane, Marina, lanterna/carga e a escolha da rota.
- **Ato III (`ato_3.pro`).** Caminho do celular e do walkie-talkie, The Darkness, The Singularity (com epílogo), os 6 finais pela manutenção e os 3 sacrifícios no bloco central.
- **Minigames novos.** "Ficar parado sem respirar" (plano do silêncio), fuga no corredor, fuga no bloco central e o hack final do resfriamento (`sudo systemctl stop resfriamento-quantico`).
- **Artes ASCII novas.** ATO II, ATO III e os 7 finais novos, no mesmo estilo de letra dos finais que já existiam.

---

# Versão 2

## Tempo de jogo
- **`esperar/1` + `fator_tempo(0.4)`.** Toda espera do jogo (texto, `sleep`, efeitos) agora passa por um fator só. Para deixar mais rápido ou mais lento, é só mudar um número.
- **Pontinhos.** Os "..." de cada caixa caíram de 2,1 s para 0,3 s.
- **Aviso de minigame.** Agora é 1 linha curta.
- **Resultado.** Média de ~21 → ~17 min. Partida mais longa de ~32 → ~26 min. O resto é tempo de leitura do texto.

## Fuga do CI (Pômulo)
- **Os dois caminhos.** A batalha contra o Pômulo acontece tanto de **carro** quanto de **circular**.
- **Menos minigames.** Agora são 2 contra os zumbis (apertar repetido + frase) e 2 contra o Pômulo (barra de timing + reflexo).
- **Carro.** Escapa → **The Runner**.
- **Circular.** Higor não sabe dirigir ônibus, bate no muro onde o Pômulo estava e morre → **The Crash** (como no roteiro original).
- **Nome do final.** "The Crush" virou "The Crash" (id `crash`, arte ASCII nova).

## Minigames novos (em `funcionalidade.pro`)

| Predicado | O que o jogador faz | Onde aparece |
|---|---|---|
| `minigame(Frase, Tempo)` | Digita a frase | Sala (nuca, "67"), fuga ("eU nAo qUeRo mOrREr"), final (`sudo systemctl...`) |
| `qte(Tecla, Limite)` | Aperta a tecla quando aparecer, sem ENTER | Sala, plano da distração, muro do Pômulo, bloco central |
| `apertar_repetido(N, Seg)` | Aperta ESPAÇO N vezes no tempo | Zumbi agarrando a perna |
| `barra_timing` | Aperta quando o cursor está no verde | Carro voando do Pômulo |
| `memoria(N, Seg)` | Decora setas e repete com W A S D | Plano do silêncio |
| `sintonizar_walkie` | Acha a frequência (10–99) em 6 tentativas, com dicas: par, primo, algarismo... | Caminho do walkie-talkie |

- **Teclas sem ENTER.** `qte`, `apertar_repetido` e `barra_timing` usam `get_single_char`, que lê a tecla sem precisar de ENTER.
- **Animação da barra.** A `barra_timing` usa uma thread para desenhar a animação enquanto espera a tecla.

## Teclado
- **ENTER apertado antes da hora.** Nos minigames, um ENTER apertado enquanto o texto ainda aparecia é ignorado (`ler_resposta/1` e `ler_tecla/1`). Antes, ele contava como resposta errada.
- **`|: ` na tela.** O Prolog não mostra mais o `|: ` a cada ENTER: o `iniciar` agora chama `prompt(_, '')`.

## Português
- **Correções.** Vírgulas antes de quem está sendo chamado ("E aí, Higor, como foi a prova, cara?"), crase, hífen ("Bem-vindo", "recém-chegada"), pronomes ("quebrando-a", "derrubando-o"), palavras que faltavam ("Cala a boca", "para a aula").
- **Gírias mantidas.** As gírias dos personagens ficaram como estavam ("Tomamo no papero", "Pule não pra tu ver"...).

---

# Versão 3: o app

- **`Protocolo Eden.exe`.** Um lançador com ícone próprio, feito em C (código em `app/launcher.c`). Ele:
  1. procura o SWI-Prolog instalado (no PATH, no registro do Windows ou na pasta padrão);
  2. abre o jogo no Windows Terminal, maximizado e com o título "Protocolo Éden";
  3. se não tiver Windows Terminal, abre no console comum;
  4. se o SWI-Prolog não estiver instalado, oferece abrir a página de download.
  - Para recompilar: `app/build.sh`, no Linux com `mingw-w64`.
- **Menu.** [1] Jogar · [2] Detalhes e finais · [3] Configurações · [4] Sair.
- **Configurações.** Velocidade 1.0x (padrão), 1.5x, 2x ou 3x. Fica salva em `progresso_salvo.txt`.
  - `fator_tempo` agora é calculado a partir de `velocidade/1`.
- **Galeria.** Os finais começam bloqueados, mostrando só a raridade. Quando um final é desbloqueado, aparecem o tipo, a chance e quantas vezes o jogador já o viu.
- **Depois de cada final.**
  - Estatísticas: chance escolhendo no aleatório, raridade (Comum / Incomum / Raro / Raríssimo), caminhos que levam ao final, decisões e tempo da partida, vezes visto e progresso de finais.
  - Aviso de "novo final desbloqueado" e de "todos os finais descobertos".
  - Créditos: Lucas Marques, Elves Presley e Jonas da Silva.
- **Título da janela.** O jogo define o título do terminal como "Protocolo Éden".

## Correção: o jogo minimizava a cada escolha
- **Causa.** O `tocar_musica` abria o PowerShell com `-WindowStyle Hidden`. Rodando no terminal, o PowerShell usava a mesma janela do jogo e, ao se esconder, minimizava o jogo.
- **Correção.** `process_create(..., [window(false)])`: o PowerShell roda sem janela nenhuma.

## Lançador mais esperto
- **Funciona fora da pasta.** O `Protocolo Eden.exe` agora funciona mesmo copiado para outro lugar, como a Área de Trabalho.
- **Onde ele procura o jogo, nesta ordem:**
  1. a pasta do próprio `.exe`;
  2. uma subpasta `PROTOCOLO-ZERO-main`;
  3. a última pasta onde o jogo abriu, guardada no registro em `HKCU\Software\log.studios\Protocolo Eden`;
  4. Downloads, Documentos e Área de Trabalho.
