:- encoding(utf8).          % [CORREÇÃO] garante que acentos e caixas funcionem em qualquer sistema
:- ensure_loaded('artsASCII.pro').
:- ensure_loaded('audio.pro').

% =============================================================================
%  ESTADO DO JOGO
%  tem_item/1  -> itens do inventário (machado, walkie, lanterna, carga)
%  no_grupo/1  -> quem está com Higor agora (kaio, miguel, marina)
%  rota/1      -> caminho escolhido no mapa (manutencao ou bloco)
% =============================================================================
:- dynamic tem_item/1.
:- dynamic no_grupo/1.
:- dynamic rota/1.


% =============================================================================
%  [NOVO] VELOCIDADE DO JOGO
%  O jogador escolhe a velocidade no menu CONFIGURAÇÕES (1.0x, 1.5x, 2x, 3x).
%  Toda espera do jogo (texto letra por letra, pausas, efeitos) passa por
%  esperar/1, que divide o tempo pela velocidade.
% =============================================================================
:- dynamic velocidade/1.
velocidade(1.0).

fator_tempo(Fator) :-
    velocidade(V),
    Fator is 1 / V.

esperar(Segundos) :-
    fator_tempo(Fator),
    Tempo is Segundos * Fator,
    sleep(Tempo).


% =============================================================================
%  ENTRADA DO JOGADOR
% =============================================================================

% [NOVO] Lê uma linha do teclado. Se a entrada acabar (Ctrl+D), sai do jogo
% em vez de ficar repetindo "Opção inválida" para sempre.
ler_linha(Texto) :-
    read_line_to_string(user_input, Lido),
    (   Lido == end_of_file
    ->  nl, write('Fim da entrada. Saindo...'), nl, halt
    ;   Texto = Lido
    ).


% [NOVO] Igual ao ler_linha, mas ignora linhas vazias. Usado nos minigames:
% se o jogador apertou ENTER antes da hora (enquanto o texto ainda aparecia),
% esse ENTER fica guardado e não pode contar como resposta errada.
ler_resposta(Texto) :-
    ler_linha(Lido),
    (   normalize_space(string(""), Lido)
    ->  ler_resposta(Texto)
    ;   Texto = Lido
    ).


% =============================================================================
%  TEXTO
% =============================================================================

% Efeito Datilógrafo
% [CORREÇÃO] o "!" impede que o Prolog use a segunda cláusula quando algo
% falha depois, o que fazia o texto aparecer duas vezes.
escrever_lento(Texto, 0.06) :- !,
    write('\e[32m'),
    string_chars(Texto, ListChar),
    imprimir_chars(ListChar, 0.06),
    write('\e[0m').

escrever_lento(Texto, Velocidade) :-
    string_chars(Texto, ListChar),
    imprimir_chars(ListChar, Velocidade).


% Imprime letra por letra
imprimir_chars([], _) :- !.
imprimir_chars([Char | Resto], Velocidade) :-
    write(Char),
    flush_output,
    esperar(Velocidade),
    imprimir_chars(Resto, Velocidade).


% Essa função aguarda o usuário pressionar ENTER para continuar
% [MELHORIA] os pontinhos eram 0.7 s cada (2,1 s por caixa). Agora 0.25 s x fator_tempo.
pausar :-
    nl, escrever_lento("...", 0.25),
    ler_linha(_).


% Repetir Char
repetir_char(_, N) :- N =< 0, !.
repetir_char(Char, N) :-
    write(Char),
    N1 is N - 1,
    repetir_char(Char, N1).


% [NOVO] Quebra um texto em linhas de no máximo Max caracteres, sem cortar
% palavras. Respeita os "\n" que já existem no texto.
% Ex.: quebrar_texto("a b c", 3, L) -> L = ["a b", "c"]
quebrar_texto(Texto, Max, Linhas) :-
    split_string(Texto, "\n", "", Paragrafos),
    maplist(quebrar_paragrafo(Max), Paragrafos, Listas),
    append(Listas, Linhas).

quebrar_paragrafo(Max, Paragrafo, Linhas) :-
    split_string(Paragrafo, " ", "", Palavras0),
    exclude(==(""), Palavras0, Palavras),
    (   Palavras == []
    ->  Linhas = [""]
    ;   juntar_palavras(Palavras, Max, "", Linhas)
    ).

juntar_palavras([], _, Atual, [Atual]).
juntar_palavras([P | Ps], Max, "", Linhas) :- !,
    juntar_palavras(Ps, Max, P, Linhas).
juntar_palavras([P | Ps], Max, Atual, Linhas) :-
    string_length(Atual, TamAtual),
    string_length(P, TamP),
    (   TamAtual + 1 + TamP =< Max
    ->  atomics_to_string([Atual, " ", P], NovaAtual),
        juntar_palavras(Ps, Max, NovaAtual, Linhas)
    ;   Linhas = [Atual | Resto],
        juntar_palavras([P | Ps], Max, "", Resto)
    ).


% Para textos da narração
% [MELHORIA] textos longos agora quebram em várias linhas
caixa_narrador(Fala) :-
    repetir_char('─', 120), nl,
    quebrar_texto(Fala, 115, Linhas),
    forall(member(Linha, Linhas), (escrever_lento(Linha, 0.06), nl)).

% [NOVO] Narração com format: narrar("~w chegam à sala", [Nomes])
narrar(Formato, Args) :-
    format(string(Texto), Formato, Args),
    caixa_narrador(Texto).


% Caixa de diálogo adaptável à fala do personagem
% [MELHORIA] falas longas viram várias linhas dentro da mesma caixa
caixa_dialogo(Personagem, Fala) :-
    caixa_dialogo_cor('\e[33m', Personagem, Fala).

% [NOVO] A ÉDEN fala numa caixa magenta, em letras maiúsculas, como um terminal
caixa_eden(Fala) :-
    string_upper(Fala, FalaMaiuscula),
    caixa_dialogo_cor('\e[35m', "ÉDEN", FalaMaiuscula).

caixa_dialogo_cor(Cor, Personagem, Fala) :-
    quebrar_texto(Fala, 90, Linhas),
    maplist(string_length, Linhas, Tamanhos),
    max_list(Tamanhos, TamFala),
    string_length(Personagem, TamNome),

    Largura is max(TamFala + 4, TamNome + 2),
    EspacosNome is Largura - TamNome - 1,

    nl,
    write(Cor), write('┌'), repetir_char('─', Largura), write('┐\e[0m'), nl,

    write(Cor), write('│\e[0m \e[1m'), write(Cor), write(Personagem), write('\e[0m'),
    repetir_char(' ', EspacosNome), write(Cor), write('│\e[0m'), nl,

    write(Cor), write('├'), repetir_char('─', Largura), write('┤\e[0m'), nl,

    forall(member(Linha, Linhas),
           (   string_length(Linha, TamLinha),
               EspacosFala is Largura - TamLinha - 2,
               write(Cor), write('│\e[0m '), escrever_lento(Linha, 0.03),
               repetir_char(' ', EspacosFala),
               write(Cor), write(' │\e[0m'), nl
           )),

    write(Cor), write('└'), repetir_char('─', Largura), write('┘\e[0m'), nl,
    pausar.


% [NOVO] Roda uma cena escrita como lista, igual a um roteiro:
%   cena([ n("Texto do narrador"),
%          "Marina":"Fala da Marina",
%          eden("Fala da Éden"),
%          musica('arquivo.mp3'),
%          acao(QualquerPredicado) ]).
cena([]).
cena([Linha | Resto]) :-
    linha_cena(Linha),
    cena(Resto).

linha_cena(n(Texto))     :- !, caixa_narrador(Texto).
linha_cena(eden(Texto))  :- !, caixa_eden(Texto).
linha_cena(musica(Arq))  :- !, tocar_musica(Arq).
linha_cena(espera(Seg))  :- !, esperar(Seg).
linha_cena(acao(Goal))   :- !, call(Goal).
linha_cena(Quem:Texto)   :- caixa_dialogo(Quem, Texto).


% Mensagem de item no inventário
item_adicionado(Texto) :-
    nl, cor_ciano, cor_negrito, write(Texto), cor_reset, nl.


% =============================================================================
%  GRUPO (quem está vivo e junto com Higor)
% =============================================================================

% [NOVO] Em vez de duplicar cada cena (com Kaio / sem Kaio / com Miguel...),
% o jogo guarda quem está no grupo e as cenas perguntam "com(kaio)?".
entrar_grupo(P) :- ( no_grupo(P) -> true ; assertz(no_grupo(P)) ).
sair_grupo(P)   :- retractall(no_grupo(P)).

com(higor) :- !.                 % Higor é o protagonista: sempre presente
com(P)     :- no_grupo(P).

sem(P) :- \+ com(P).

nome_personagem(higor,  "Higor").
nome_personagem(kaio,   "Kaio").
nome_personagem(miguel, "Miguel").
nome_personagem(marina, "Marina").

% fala([miguel, kaio, higor], "Texto")
% -> quem fala é o primeiro da lista que estiver no grupo.
% Serve para as falas que, no roteiro, mudam de dono dependendo de quem está vivo.
fala([], _).
fala([P | Ps], Texto) :-
    (   com(P)
    ->  nome_personagem(P, Nome),
        caixa_dialogo(Nome, Texto)
    ;   fala(Ps, Texto)
    ).

% Só executa a ação se a condição for verdadeira (deixa as cenas mais limpas)
% Ex.: se(com(kaio), caixa_dialogo("Kaio", "Bora!"))
se(Condicao, Acao) :-
    ( call(Condicao) -> call(Acao) ; true ).

se(Condicao, Entao, Senao) :-
    ( call(Condicao) -> call(Entao) ; call(Senao) ).

% Lista dos nomes de quem está no grupo, em texto: "Higor, Kaio e Marina"
nomes_grupo(Texto) :-
    findall(Nome,
            ( member(P, [higor, kaio, miguel, marina]), com(P), nome_personagem(P, Nome) ),
            Nomes),
    juntar_nomes(Nomes, Texto).

juntar_nomes([A], A) :- !.
juntar_nomes([A, B], Texto) :- !, format(string(Texto), "~w e ~w", [A, B]).
juntar_nomes([A | Resto], Texto) :-
    juntar_nomes(Resto, TextoResto),
    format(string(Texto), "~w, ~w", [A, TextoResto]).

% "os dois", "os três", "os quatro"
os_n(Texto) :-
    findall(P, ( member(P, [higor, kaio, miguel, marina]), com(P) ), Lista),
    length(Lista, N),
    (   N =:= 1 -> Texto = "ele"
    ;   N =:= 2 -> Texto = "os dois"
    ;   N =:= 3 -> Texto = "os três"
    ;   Texto = "os quatro"
    ).


% =============================================================================
%  MINIGAME
% =============================================================================

% [NOVO] Minigame de digitação.
% Se o jogador acertar a frase dentro do tempo, o predicado simplesmente termina.
% Se errar, ele LANÇA a exceção falhou_minigame. Quem pega essa exceção é o
% checkpoint/1 logo abaixo, que reinicia a cena.
% [CORREÇÃO] substitui o minigame_fugir/4 antigo, que usava a mesma variável
% Resultado em todos os minigames (bug 2) e dependia do salvar_numero (bug 3).
minigame(Palavra, Tempo) :-
    nl,
    escrever_lento("Digite: ", 0.07), esperar(1),
    cor_azul, cor_negrito, write(Palavra), nl, cor_reset,
    write('-> '), flush_output,

    get_time(Inicio),
    ler_resposta(Digitado),
    get_time(Fim),
    TempoGasto is Fim - Inicio,
    normalize_space(string(Resposta), Digitado),   % ignora espaços sobrando

    (   Resposta == Palavra, TempoGasto =< Tempo
    ->  cor_ciano, nl, escrever_lento("Great!!", 0.15), nl, cor_reset
    ;   TempoGasto > Tempo
    ->  cor_vermelho, nl, escrever_lento("Loser!! Muito lento...", 0.1), nl, cor_reset,
        throw(falhou_minigame)
    ;   cor_vermelho, nl, escrever_lento("ERRO!! Não foi isso que pediram...", 0.1), nl, cor_reset,
        throw(falhou_minigame)
    ).

% -----------------------------------------------------------------------------
%  [NOVO] OUTROS TIPOS DE MINIGAME
%  Todos seguem a mesma regra do minigame/2: se o jogador perder, lançam
%  falhou_minigame e o checkpoint/1 recomeça a cena.
% -----------------------------------------------------------------------------

% Lê UMA tecla, sem precisar de ENTER (get_single_char é do SWI-Prolog)
% ENTER (códigos 10 e 13) é ignorado, pelo mesmo motivo do ler_resposta.
ler_tecla(Tecla) :-
    get_single_char(Codigo),
    (   Codigo =:= -1
    ->  nl, write('Fim da entrada. Saindo...'), nl, halt
    ;   memberchk(Codigo, [10, 13])
    ->  ler_tecla(Tecla)
    ;   char_code(Char, Codigo),
        downcase_atom(Char, Tecla)
    ).

venceu_minigame :-
    cor_ciano, nl, escrever_lento("Great!!", 0.15), nl, cor_reset.

perdeu_minigame(Motivo) :-
    cor_vermelho, nl, escrever_lento(Motivo, 0.03), nl, cor_reset,
    throw(falhou_minigame).


% REFLEXO: espera um tempo aleatório, mostra "APERTE [E]!" e mede a reação.
% qte(e, 1.0) -> o jogador tem 1 segundo para apertar E.
% Se apertar antes da hora, também perde.
qte(Tecla, Limite) :-
    upcase_atom(Tecla, Maiuscula),
    nl, cor_amarelo, write('   Fique pronto... '), cor_reset, flush_output,
    Espera is 1.0 + random_float * 2.0,
    sleep(Espera),                                   % sleep direto: o tempo aqui é parte do desafio
    write('\r'), cor_vermelho, cor_negrito,
    format("   >>> APERTE [~w] AGORA! <<<     ", [Maiuscula]), cor_reset, flush_output,
    get_time(Inicio),
    ler_tecla(Apertada),
    get_time(Fim),
    Reacao is Fim - Inicio,
    nl,
    (   Reacao < 0.06
    ->  perdeu_minigame("Apertou antes da hora!")
    ;   Apertada \== Tecla
    ->  perdeu_minigame("Tecla errada!")
    ;   Reacao > Limite
    ->  format(string(Msg), "Muito lento... (~2f s)", [Reacao]), perdeu_minigame(Msg)
    ;   cor_cinza, format("   reação: ~2f s", [Reacao]), cor_reset,
        venceu_minigame
    ).


% APERTAR REPETIDO: apertar ESPAÇO N vezes dentro do tempo limite.
% O tempo começa a contar no primeiro aperto.
apertar_repetido(Vezes, Limite) :-
    nl, cor_amarelo, cor_negrito,
    format("   Aperte ESPAÇO ~w vezes em ~w segundos! (o tempo começa no 1º aperto)", [Vezes, Limite]),
    cor_reset, nl,
    desenhar_progresso(0, Vezes),
    esperar_espaco,
    get_time(Inicio),
    desenhar_progresso(1, Vezes),
    contar_apertos(1, Vezes),
    get_time(Fim),
    Tempo is Fim - Inicio,
    nl,
    (   Tempo =< Limite
    ->  cor_cinza, format("   ~2f s", [Tempo]), cor_reset, venceu_minigame
    ;   format(string(Msg), "Lento demais! (~2f s)", [Tempo]), perdeu_minigame(Msg)
    ).

esperar_espaco :- ler_tecla(T), ( T == ' ' -> true ; esperar_espaco ).

contar_apertos(N, Total) :- N >= Total, !.
contar_apertos(N, Total) :-
    esperar_espaco,
    N1 is N + 1,
    desenhar_progresso(N1, Total),
    contar_apertos(N1, Total).

desenhar_progresso(N, Total) :-
    Resto is Total - N,
    write('\r   ['), cor_verde, repetir_char('█', N), cor_cinza, repetir_char('·', Resto), cor_reset,
    format("] ~w/~w ", [N, Total]), flush_output.


% BARRA DE TIMING: um cursor vai e volta numa barra. O jogador aperta
% qualquer tecla quando o cursor está na parte verde.
% Uma thread desenha a animação enquanto a principal espera a tecla.
:- dynamic parar_barra/0.

barra_timing :-
    Largura = 31, ZonaIni = 13, ZonaFim = 17, Periodo = 1.3,
    nl, cor_amarelo, cor_negrito, write('   Aperte ESPAÇO quando o cursor estiver no VERDE!'), cor_reset, nl,
    retractall(parar_barra),
    get_time(Inicio),
    thread_create(animar_barra(Inicio, Largura, ZonaIni, ZonaFim, Periodo), Thread, []),
    ler_tecla(_),
    get_time(Fim),
    assertz(parar_barra),
    thread_join(Thread, _),
    Decorrido is Fim - Inicio,
    posicao_barra(Decorrido, Largura, Periodo, Pos),
    desenhar_barra(Pos, Largura, ZonaIni, ZonaFim),
    nl,
    (   between(ZonaIni, ZonaFim, Pos)
    ->  venceu_minigame
    ;   perdeu_minigame("Errou o tempo!")
    ).

% posição do cursor depois de T segundos (vai e volta a cada Periodo)
posicao_barra(T, Largura, Periodo, Pos) :-
    Fase is T / Periodo - floor(T / Periodo),
    (   Fase < 0.5 -> Ida is Fase * 2 ; Ida is (1 - Fase) * 2 ),
    Pos is round(Ida * (Largura - 1)).

animar_barra(Inicio, Largura, ZonaIni, ZonaFim, Periodo) :-
    repeat,
    (   parar_barra
    ->  !
    ;   get_time(Agora),
        T is Agora - Inicio,
        posicao_barra(T, Largura, Periodo, Pos),
        desenhar_barra(Pos, Largura, ZonaIni, ZonaFim),
        sleep(0.03),
        fail
    ).

desenhar_barra(Pos, Largura, ZonaIni, ZonaFim) :-
    write('\r   ['),
    Ultima is Largura - 1,
    forall(between(0, Ultima, I),
           (   I =:= Pos
           ->  cor_negrito, write('█'), cor_reset
           ;   between(ZonaIni, ZonaFim, I)
           ->  cor_verde, write('='), cor_reset
           ;   cor_cinza, write('-'), cor_reset
           )),
    write(']'), flush_output.


% MEMÓRIA: mostra uma sequência de setas por alguns segundos, apaga, e o
% jogador repete usando W A S D.
memoria(Tamanho, Segundos) :-
    findall(T, ( between(1, Tamanho, _), random_member(T, [w, a, s, d]) ), Sequencia),
    nl, cor_amarelo, cor_negrito, write('   Memorize o caminho!   (W = ↑   A = ←   S = ↓   D = →)'), cor_reset, nl,
    write('   '), cor_ciano, cor_negrito,
    forall(member(T, Sequencia), ( seta(T, S), write(S), write('  ') )),
    cor_reset, flush_output,
    sleep(Segundos),
    write('\r'), repetir_char(' ', 60), write('\r'),
    write('   Agora digite a sequência com W A S D e aperte ENTER (ex.: wasd)'), nl,
    write('-> '), flush_output,
    ler_resposta(Digitado),
    string_lower(Digitado, Minusculo),
    split_string(Minusculo, "", " ", [SemBordas]),
    atomic_list_concat(Partes, ' ', SemBordas), atomic_list_concat(Partes, Resposta),
    atomic_list_concat(Sequencia, Certa),
    (   Resposta == Certa
    ->  venceu_minigame
    ;   format(string(Msg), "Caminho errado! Era: ~w", [Certa]), perdeu_minigame(Msg)
    ).

seta(w, '↑'). seta(a, '←'). seta(s, '↓'). seta(d, '→').


% SINTONIZAR O WALKIE-TALKIE: adivinhar a frequência (10 a 99) em 6 tentativas.
% A cada erro aparece "mais alta/mais baixa" e uma dica nova sobre o número.
sintonizar_walkie :-
    random_between(10, 99, Alvo),
    dicas_frequencia(Alvo, Dicas),
    nl, cor_amarelo, cor_negrito,
    write('   📻 Sintonize a frequência secreta (de 10 a 99). Você tem 6 tentativas.'), cor_reset, nl,
    tentar_frequencia(1, 6, Alvo, Dicas).

tentar_frequencia(N, Max, Alvo, _) :-
    N > Max, !,
    format(string(Msg), "O sinal se perdeu... a frequência era ~w.", [Alvo]),
    perdeu_minigame(Msg).
tentar_frequencia(N, Max, Alvo, Dicas) :-
    nl, format("   Tentativa ~w/~w -> ", [N, Max]), flush_output,
    ler_resposta(Texto),
    (   number_string(Chute, Texto), integer(Chute)
    ->  (   Chute =:= Alvo
        ->  cor_ciano, write('   Sinal limpo! Conexão estabelecida.'), cor_reset, nl,
            venceu_minigame
        ;   (   Chute < Alvo
            ->  cor_cinza, write('   kshhh... chiado. A frequência é MAIS ALTA.'), cor_reset, nl
            ;   cor_cinza, write('   kshhh... chiado. A frequência é MAIS BAIXA.'), cor_reset, nl
            ),
            (   nth1(N, Dicas, Dica)
            ->  cor_ciano, format("   Dica da Katiane: ~w", [Dica]), cor_reset, nl
            ;   true
            ),
            N1 is N + 1,
            tentar_frequencia(N1, Max, Alvo, Dicas)
        )
    ;   write('   Isso não é uma frequência. Digite um número.'), nl,
        tentar_frequencia(N, Max, Alvo, Dicas)
    ).

% As dicas, na ordem em que aparecem
dicas_frequencia(Alvo, [D1, D2, D3, D4, D5]) :-
    ( Alvo mod 2 =:= 0 -> D1 = "é um número par." ; D1 = "é um número ímpar." ),
    ( primo(Alvo) -> D2 = "é um número primo." ; D2 = "não é um número primo." ),
    Dezena is Alvo // 10, Unidade is Alvo mod 10,
    random_member(Algarismo, [Dezena, Unidade]),
    format(string(D3), "tem o algarismo ~w.", [Algarismo]),
    Soma is Dezena + Unidade,
    format(string(D4), "a soma dos algarismos dá ~w.", [Soma]),
    format(string(D5), "termina em ~w.", [Unidade]).

primo(N) :-
    N > 1,
    Limite is floor(sqrt(N)),
    \+ ( between(2, Limite, D), N mod D =:= 0 ).


% checkpoint(Cena): roda a cena. Se o jogador perder um minigame dentro dela,
% mostra a tela de derrota e começa a mesma cena de novo.
checkpoint(Cena) :-
    catch(Cena, falhou_minigame, ( tela_wasted, checkpoint(Cena) )).

tela_wasted :-
    tocar_musica('machadada.mp3'), esperar(2),
    nl, cor_vermelho, cor_negrito,
    escrever_lento("W A S T E D", 0.15), nl, cor_reset,
    escrever_lento("Voltando um pouco no tempo... tente de novo!", 0.05), nl,
    pausar.

aviso_minigame :-
    nl,
    cor_amarelo, cor_negrito,
    escrever_lento(">> MINIGAME! Siga as instruções da tela. Se falhar, a cena recomeça...", 0.03),
    cor_reset, nl.


% =============================================================================
%  TELA E CORES
% =============================================================================

% [CORREÇÃO] faltava o \e antes do [H (bug 7)
limpar_tela :-
    write('\e[2J\e[H'),
    flush_output.

cor_amarelo  :- write('\e[33m').
cor_vermelho :- write('\e[31m').
cor_verde    :- write('\e[32m').
cor_ciano    :- write('\e[36m').
cor_azul     :- write('\e[34m').
cor_magenta  :- write('\e[35m').
cor_cinza    :- write('\e[90m').
cor_negrito  :- write('\e[1m').
cor_italico  :- write('\e[3m').
cor_reset    :- write('\e[0m').


% Função para ler uma opção válida em um intervalo informado (menu)
% [MELHORIA] espera menor depois de escolher (era 3 segundos)
ler_opcao(Max, Opcao) :-
    nl, nl,
    cor_amarelo, cor_negrito, write('-> '), cor_reset,
    ler_linha(Texto),
    tocar_musica('start.mp3'), esperar(1), parar_musica,
    (   number_string(Num, Texto),
        integer(Num),
        Num >= 1,
        Num =< Max
    ->  Opcao = Num
    ;   nl,
        cor_amarelo, cor_negrito, write('Opção inválida. Tente novamente...'), cor_reset,
        ler_opcao(Max, Opcao)
    ).

% Leitura das escolhas da história
% [CORREÇÃO] o som de escolha tocava duas vezes e esperava 4 segundos
ler_opcao(Max, Opcao, escolha) :-
    nl, nl,
    cor_ciano, cor_negrito, write('-> '), cor_reset,
    ler_linha(Texto),
    (   number_string(Num, Texto),
        integer(Num),
        Num >= 1,
        Num =< Max
    ->  tocar_musica('selectChoice.mp3'), esperar(1), parar_musica,
        contar_decisao,
        Opcao = Num
    ;   nl,
        cor_amarelo, cor_negrito, write('Opção inválida. Tente novamente...'), cor_reset,
        ler_opcao(Max, Opcao, escolha)
    ).


% Exibir o menu principal - Aqui está toda a lógica de apresentação do Menu Inicial
menu_principal :-
    limpar_tela, cor_reset,

    cor_amarelo,
    write('┌'), repetir_char('─', 100), write('┐'), nl, nl,
    menu_titulo, nl, nl,

    repetir_char(' ', 40), cor_negrito, write("A Story Game"), cor_reset, nl,

    cor_amarelo, write('└'), repetir_char('─', 100), write('┘'), nl,
    repetir_char('\n', 3),

    total_finais(Total), finais_vistos(Vistos),
    repetir_char(' ', 40), cor_cinza, velocidade(V), format("Finais descobertos: ~w de ~w   ·   Velocidade: ~wx", [Vistos, Total, V]), cor_reset, nl, nl,

    repetir_char(' ', 40), cor_negrito, write('[1] - JOGAR'), nl, nl,
    repetir_char(' ', 40), write('[2] - DETALHES E FINAIS'), nl, nl,
    repetir_char(' ', 40), write('[3] - CONFIGURAÇÕES'), nl, nl,
    repetir_char(' ', 40), write('[4] - SAIR'), cor_reset, nl, nl,
    nl, nl,
    cor_amarelo, repetir_char('─', 102),

    cor_reset.


% Duas opções de escolha
caixa_escolha(Escolha1, Escolha2, Opcao) :-
    string_length(Escolha1, Len1),
    string_length(Escolha2, Len2),
    Largura is max(Len1, Len2),
    LarguraMax is Largura + 20,
    desenhar_caixa(1, Escolha1, LarguraMax),
    desenhar_caixa(2, Escolha2, LarguraMax),
    ler_opcao(2, Opcao, escolha).

desenhar_caixa(Num, Texto, LarguraMax) :-
    format(string(LinhaTexto), '[~w] - ~w', [Num, Texto]),
    string_length(LinhaTexto, LenAtual),
    Espacos is LarguraMax - LenAtual - 1,
    cor_ciano, nl, nl,
    write('┌'), repetir_char('─', LarguraMax), write('┐'), nl,
    write('│ '), cor_negrito, write(LinhaTexto), repetir_char(' ', Espacos), cor_reset, cor_ciano, write('│'), nl,
    write('└'), repetir_char('─', LarguraMax), write('┘'), cor_reset.


% Título de ato com linha embaixo
mostrar_ato(Arte, Subtitulo) :-
    limpar_tela,
    cor_cinza, call(Arte), cor_reset, nl,
    cor_amarelo, repetir_char('─', 102), cor_reset, nl,
    repetir_char(' ', 2), cor_negrito, write(Subtitulo), cor_reset, nl,
    pausar.


% =============================================================================
%  INVENTÁRIO
% =============================================================================

% Você pegou um item aqui
pegar_item(Item) :-
    ( tem_item(Item) -> true ; assertz(tem_item(Item)) ).

% Resetar o inventário
resetar_inventario :-
    retractall(tem_item(_)).

% [NOVO] Zera tudo antes de uma nova partida
resetar_jogo :-
    resetar_inventario,
    retractall(no_grupo(_)),
    retractall(rota(_)).
