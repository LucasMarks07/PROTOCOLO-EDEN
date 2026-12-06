:- encoding(utf8).

% [CORREÇÃO] ensure_loaded carrega cada arquivo uma vez só, e o caminho é
% relativo a ESTA pasta (src). O jogo funciona rodando de qualquer lugar.
:- ensure_loaded('audio.pro').
:- ensure_loaded('funcionalidade.pro').
:- ensure_loaded('finais.pro').
:- ensure_loaded('ato_1.pro').
:- ensure_loaded('ato_2.pro').
:- ensure_loaded('ato_3.pro').


% Como jogar:  swipl src/main.pro   e depois   ?- iniciar.
%
% [MELHORIA] O menu agora é um laço (repeat). Quando uma partida termina,
% o predicado da história simplesmente acaba e o laço mostra o menu de novo.
% Antes, cada final chamava iniciar de dentro da partida e a pilha só crescia.
iniciar :-
    prompt(_, ''),          % [CORREÇÃO] tira o "|: " que o Prolog mostrava a cada ENTER
    write('\e]0;Protocolo Éden\a'),   % [NOVO] título da janela do terminal
    carregar_progresso,
    repeat,
        resetar_jogo,
        tocar_musica('menu.mp3'),
        menu_principal,
        ler_opcao(4, Opcao),
        processar_menu(Opcao),
    fail.

processar_menu(1) :-
    iniciar_partida,
    once(introducao_do_jogo).

% [CORREÇÃO] a opção 2 não existia e fechava o jogo (bug 5)
processar_menu(2) :-
    tela_detalhes.

% [NOVO] velocidade do jogo
processar_menu(3) :-
    tela_configuracoes.

processar_menu(4) :-
    write('Saindo'), escrever_lento("...", 1), nl,
    halt.
