:- encoding(utf8).
:- ensure_loaded('funcionalidade.pro').

% =============================================================================
%  FINAIS, ESTATÍSTICAS, GALERIA, CONFIGURAÇÕES E CRÉDITOS
% =============================================================================

% -----------------------------------------------------------------------------
%  final_info(Id, Nome, Arte, Musica, Tipo, MensagemPadrao)
%    Id      -> nome interno usado no código
%    Nome    -> como aparece para o jogador
%    Arte    -> predicado que desenha o título em ASCII (artsASCII.pro)
%    Musica  -> música que toca no final
%    Tipo    -> derrota, sobreviveu ou vitoria (muda a cor e o resumo)
% -----------------------------------------------------------------------------
final_info(lazy, "A Lazy Person", ending_1, 'ALazyPerson.mp3', derrota,
    "Você foi uma pessoa muito preguiçosa...").

final_info(friends, "Friends Even in Death", ending_2, 'FriendsInDeath.mp3', derrota,
    "Você pode até ter perdido... mas em nenhum momento abandonou aqueles\nque eram especiais para você.\nMuito bem, estou orgulhoso de você...").

final_info(runner, "The Runner", ending_3, 'TheRunnerAndTheCrush.mp3', sobreviveu,
    "Você se esforçou para garantir sua sobrevivência...").

final_info(crash, "The Crash", ending_4, 'TheRunnerAndTheCrush.mp3', derrota,
    "Dirigir um ônibus não é tão parecido com dirigir um carro...\nE o muro do CI continua lá.").

final_info(guilt, "The Guilt", ending_guilt, 'FriendsInDeath.mp3', derrota,
    "Os infectados não foram mais rápidos que a culpa.\nAlgumas escolhas voltam para cobrar o preço... no pior momento possível.").

final_info(darkness, "The Darkness", ending_darkness, 'TypeMoon-14.mp3', derrota,
    "Sem luz, sem chance. A Éden sabia que vocês estavam chegando...\nAfinal, vocês mesmos avisaram ela pelo celular.").

final_info(singularity, "The Singularity", ending_singularity, 'TypeMoon-14.mp3', derrota,
    "A humanidade teve sua oportunidade.\nAgora, uma nova ordem será estabelecida.").

final_info(protocolo, "Protocolo Éden", ending_protocolo, 'TypeMoon-15.mp3', vitoria,
    "Vocês desligaram a Éden.\nO mundo ainda precisa se recuperar, mas o futuro voltou a ser uma escolha humana.").

final_info(price, "A Price for Eden", ending_price, 'dokiTriste.mp3', vitoria,
    "A Éden foi derrotada, mas a vitória teve um preço que ninguém vai esquecer.").

final_info(humanity, "Humanity", ending_humanity, 'TypeMoon-15.mp3', vitoria,
    "FINAL ESPECIAL\nTodos sobreviveram. A ameaça da Éden chegou ao fim,\ne a humanidade finalmente terá a oportunidade de decidir seu próprio futuro.").

final_info(sacrifice, "The Sacrifice", ending_sacrifice, 'dokiTriste.mp3', vitoria,
    "FINAL ESPECIAL\nHigor deu a vida para que os outros terminassem o que começaram.\nTrês sobreviventes carregam a lembrança daquele que tornou tudo possível.").


% -----------------------------------------------------------------------------
%  [NOVO] Chance de cada final
%  chance(Id, Caminhos, Porcentagem)
%    Caminhos     -> quantos dos 56 caminhos da árvore levam a esse final
%    Porcentagem  -> chance de chegar nele escolhendo tudo no aleatório
%  (calculado a partir da árvore de decisões completa do jogo)
% -----------------------------------------------------------------------------
total_caminhos(56).

chance(lazy,        1, 50.00).
chance(friends,     1,  6.25).
chance(runner,     10, 16.41).
chance(crash,      10, 16.41).
chance(guilt,       2,  1.56).
chance(darkness,   10,  2.73).
chance(singularity, 8,  2.34).
chance(protocolo,   7,  1.95).
chance(price,       2,  0.59).
chance(humanity,    4,  1.37).
chance(sacrifice,   1,  0.39).

raridade(P, "Comum")      :- P >= 10, !.
raridade(P, "Incomum")    :- P >= 2, !.
raridade(P, "Raro")       :- P >= 1, !.
raridade(_, "Raríssimo").

tipo_texto(derrota,    "Fim da linha").
tipo_texto(sobreviveu, "Sobreviveu").
tipo_texto(vitoria,    "Você zerou o jogo!").

cor_do_tipo(derrota)    :- cor_vermelho.
cor_do_tipo(sobreviveu) :- cor_amarelo.
cor_do_tipo(vitoria)    :- cor_ciano.


% -----------------------------------------------------------------------------
%  [NOVO] Dados da partida atual (tempo e número de decisões)
% -----------------------------------------------------------------------------
:- dynamic partida_inicio/1, decisoes/1.

iniciar_partida :-
    retractall(partida_inicio(_)), retractall(decisoes(_)),
    get_time(Agora),
    assertz(partida_inicio(Agora)), assertz(decisoes(0)).

contar_decisao :-
    (   retract(decisoes(N))
    ->  N1 is N + 1, assertz(decisoes(N1))
    ;   assertz(decisoes(1))
    ).

duracao_partida(Texto) :-
    (   partida_inicio(Inicio)
    ->  get_time(Agora),
        Seg is round(Agora - Inicio),
        Min is Seg // 60, Resto is Seg mod 60,
        format(string(Texto), "~w min ~|~`0t~d~2+ s", [Min, Resto])
    ;   Texto = "-"
    ).


% =============================================================================
%  MOSTRAR UM FINAL
% =============================================================================

% Mostra um final com a mensagem padrão
mostrar_final(Id) :-
    final_info(Id, _, _, _, _, Mensagem),
    mostrar_final(Id, Mensagem).

% Mostra um final com uma mensagem específica daquele caminho
mostrar_final(Id, Mensagem) :-
    final_info(Id, _, Arte, Musica, Tipo, _),
    finais_vistos(VistosAntes),
    tocar_musica(Musica), esperar(2),
    nl, nl,
    cor_do_tipo(Tipo), call(Arte), nl,
    repetir_char('─', 102), nl, cor_reset,
    cor_negrito, esperar(1), escrever_lento(Mensagem, 0.05), cor_reset, nl,
    registrar_final(Id),
    pausar,
    tela_estatisticas(Id, VistosAntes),
    tela_creditos,
    pausar.


% [NOVO] Estatísticas que aparecem depois de cada final
tela_estatisticas(Id, VistosAntes) :-
    final_info(Id, Nome, _, _, Tipo, _),
    chance(Id, Caminhos, Pct),
    total_caminhos(TotalCaminhos),
    raridade(Pct, Raridade),
    tipo_texto(Tipo, TipoTexto),
    vezes_visto(Id, Vezes),
    finais_vistos(Vistos), total_finais(Total),
    ( decisoes(D) -> true ; D = 0 ),
    duracao_partida(Duracao),
    PctCaminhos is Caminhos * 100 / TotalCaminhos,

    nl, cor_amarelo, repetir_char('─', 102), nl,
    cor_negrito, write('  ESTATÍSTICAS DO FINAL'), cor_reset, nl,
    cor_amarelo, repetir_char('─', 102), cor_reset, nl, nl,

    write('   Final ............................ '), cor_do_tipo(Tipo), cor_negrito, write(Nome), cor_reset,
    cor_cinza, format("  (~w)", [TipoTexto]), cor_reset, nl,
    format("   Chance de chegar aqui ............ ~2f%  ", [Pct]),
    cor_magenta, cor_negrito, format("[~w]", [Raridade]), cor_reset, nl,
    cor_cinza, write('                                      (escolhendo tudo no aleatório)'), cor_reset, nl,
    format("   Caminhos que levam a este final .. ~w de ~w (~1f%)", [Caminhos, TotalCaminhos, PctCaminhos]), nl,
    ( D =:= 1 -> Palavra = "decisão" ; Palavra = "decisões" ),
    format("   Sua partida ...................... ~w ~w em ~w", [D, Palavra, Duracao]), nl,
    format("   Vezes que você viu este final .... ~w", [Vezes]), nl, nl,

    write('   Finais descobertos  '), barra_progresso(Vistos, Total), format("  ~w de ~w", [Vistos, Total]), nl,
    (   Vistos > VistosAntes
    ->  nl, cor_verde, cor_negrito, write('   ★ NOVO FINAL DESBLOQUEADO!'), cor_reset, nl
    ;   true
    ),
    (   Vistos =:= Total, VistosAntes < Total
    ->  nl, cor_magenta, cor_negrito, write('   ★★★ VOCÊ DESCOBRIU TODOS OS FINAIS DO PROTOCOLO ÉDEN! ★★★'), cor_reset, nl
    ;   true
    ),
    nl.

barra_progresso(N, Total) :-
    Resto is Total - N,
    write('['), cor_verde, repetir_char('■', N), cor_cinza, repetir_char('□', Resto), cor_reset, write(']').


% [NOVO] Créditos
criadores(["Lucas Marques", "Elves Presley", "Jonas da Silva"]).

tela_creditos :-
    nl, cor_amarelo, repetir_char('─', 102), cor_reset, nl, nl,
    repetir_char(' ', 38), cor_negrito, write('P R O T O C O L O   É D E N'), cor_reset, nl,
    repetir_char(' ', 41), cor_cinza, write('um jogo de log.studios'), cor_reset, nl, nl,
    repetir_char(' ', 47), cor_amarelo, write('criado por'), cor_reset, nl,
    criadores(Nomes),
    forall(member(Nome, Nomes),
           (   string_length(Nome, Tam),
               Espacos is 52 - Tam // 2,
               repetir_char(' ', Espacos), cor_negrito, escrever_lento(Nome, 0.04), cor_reset, nl
           )),
    nl, cor_amarelo, repetir_char('─', 102), cor_reset, nl.


% =============================================================================
%  PROGRESSO SALVO (finais vistos + configurações)
%  Fica no arquivo progresso_salvo.txt, na pasta do jogo.
% =============================================================================
:- dynamic final_visto/2.          % final_visto(Id, QuantasVezes)

total_finais(Total)   :- aggregate_all(count, final_info(_, _, _, _, _, _), Total).
finais_vistos(Vistos) :- aggregate_all(count, final_visto(_, _), Vistos).

vezes_visto(Id, Vezes) :- ( final_visto(Id, Vezes) -> true ; Vezes = 0 ).

registrar_final(Id) :-
    vezes_visto(Id, Antes),
    Depois is Antes + 1,
    retractall(final_visto(Id, _)),
    assertz(final_visto(Id, Depois)),
    salvar_progresso.

arquivo_save(Caminho) :-
    source_file(iniciar, Main),
    file_directory_name(Main, PastaSrc),
    file_directory_name(PastaSrc, PastaRaiz),
    atomic_list_concat([PastaRaiz, '/progresso_salvo.txt'], Caminho).

salvar_progresso :-
    catch(( arquivo_save(Caminho),
            velocidade(V),
            setup_call_cleanup(
                open(Caminho, write, S, [encoding(utf8)]),
                (   format(S, "~q.~n", [config(velocidade(V))]),
                    forall(final_visto(Id, N), format(S, "~q.~n", [final_visto(Id, N)]))
                ),
                close(S)) ),
          _, true).

carregar_progresso :-
    catch(( arquivo_save(Caminho),
            exists_file(Caminho)
          ->  read_file_to_terms(Caminho, Termos, [encoding(utf8)]),
              forall(member(Termo, Termos), carregar_termo(Termo))
          ;   true ),
          _, true).

carregar_termo(final_visto(Id, N)) :-
    final_info(Id, _, _, _, _, _), !,
    retractall(final_visto(Id, _)), assertz(final_visto(Id, N)).
carregar_termo(config(velocidade(V))) :-
    number(V), V > 0, !,
    retractall(velocidade(_)), assertz(velocidade(V)).
carregar_termo(_).


% =============================================================================
%  [NOVO] Tela "DETALHES E FINAIS" do menu (opção 2)
% =============================================================================
tela_detalhes :-
    limpar_tela,
    cor_amarelo, repetir_char('─', 102), nl, cor_reset,
    cor_negrito, write('  PROTOCOLO ÉDEN  ·  um jogo de log.studios'), cor_reset, nl,
    cor_amarelo, repetir_char('─', 102), nl, cor_reset, nl,

    escrever_lento("Higor só queria sobreviver a mais uma prova de Arquitetura de Computadores.\nMas no Centro de Informática da UFPB, um projeto secreto chamado Éden acabou de sair do controle...\nCada escolha muda a história. Nem todo caminho tem volta.", 0.005), nl, nl,

    cor_negrito, write('  COMO JOGAR'), cor_reset, nl,
    write('  - Digite o número da opção e aperte ENTER.'), nl,
    write('  - Quando aparecer "...", aperte ENTER para continuar.'), nl,
    write('  - Nos minigames, siga as instruções da tela. Se falhar, a cena recomeça.'), nl, nl,

    total_finais(Total), finais_vistos(Vistos),
    cor_negrito, write('  FINAIS  '), cor_reset, barra_progresso(Vistos, Total),
    format("  ~w de ~w descobertos", [Vistos, Total]), nl, nl,
    forall(final_info(Id, Nome, _, _, Tipo, _), linha_galeria(Id, Nome, Tipo)),
    nl,
    cor_negrito, write('  CRIADO POR  '), cor_reset,
    criadores(Nomes), atomic_list_concat(Nomes, '  ·  ', Juntos), write(Juntos), nl,
    cor_cinza, write('  Feito em SWI-Prolog.'), cor_reset, nl,
    pausar.

linha_galeria(Id, Nome, Tipo) :-
    chance(Id, _, Pct), raridade(Pct, Raridade),
    (   final_visto(Id, Vezes)
    ->  tipo_texto(Tipo, TipoTexto),
        write('   '), cor_do_tipo(Tipo), write('■ '), cor_negrito, format("~w", [Nome]), cor_reset,
        string_length(Nome, Tam), Pontos is 26 - Tam, write(' '), cor_cinza, repetir_char('.', Pontos), cor_reset,
        format(" ~w  ·  ~2f%  ~w  ·  visto ~wx", [TipoTexto, Pct, Raridade, Vezes]), nl
    ;   cor_cinza, write('   □ ?????????????'), repetir_char(' ', 14),
        format("bloqueado  ·  ~w", [Raridade]), cor_reset, nl
    ).


% =============================================================================
%  [NOVO] Tela "CONFIGURAÇÕES" do menu (opção 3)
% =============================================================================
opcao_velocidade(1, 1.0, "Normal (o ritmo pensado para a história)").
opcao_velocidade(2, 1.5, "Rápido").
opcao_velocidade(3, 2.0, "Muito rápido").
opcao_velocidade(4, 3.0, "Turbo (para quem já conhece a história)").

tela_configuracoes :-
    limpar_tela,
    cor_amarelo, repetir_char('─', 102), nl, cor_reset,
    cor_negrito, write('  CONFIGURAÇÕES  ·  Velocidade do jogo'), cor_reset, nl,
    cor_amarelo, repetir_char('─', 102), nl, cor_reset, nl,
    velocidade(Atual),
    format("  Velocidade atual: ~wx", [Atual]), nl, nl,
    write('  Muda a velocidade do texto, das pausas e dos efeitos. Os minigames continuam com o mesmo tempo.'), nl, nl,
    forall(opcao_velocidade(N, V, Desc),
           (   ( V =:= Atual -> cor_verde, cor_negrito, Marca = '●' ; Marca = '○' ),
               format("   [~w] ~w ~wx  -  ~w", [N, Marca, V, Desc]), cor_reset, nl
           )),
    write('   [5] Voltar'), nl,
    ler_opcao(5, Opcao),
    (   opcao_velocidade(Opcao, Nova, _)
    ->  retractall(velocidade(_)), assertz(velocidade(Nova)),
        salvar_progresso,
        nl, cor_verde, format("  Velocidade alterada para ~wx!", [Nova]), cor_reset, nl,
        esperar(1)
    ;   true
    ).
