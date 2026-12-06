:- encoding(utf8).
:- ensure_loaded('funcionalidade.pro').
:- ensure_loaded('finais.pro').

% cada opção fica perto da cena que ela usa
:- discontiguous processar_escolha5_2/1.

% =============================================================================
%  PRÓLOGO E ATO I — A prova, o surto no CI e a primeira fuga
% =============================================================================


% Esse predicado corresponde a uma pequena introdução do nosso projeto.
introducao_do_jogo :-
    limpar_tela,
    tocar_musica('teclado.mp3'), nl,
    cor_negrito, escrever_lento("Bem-vindo ao protocolo zero! Um jogo desenvolvido por log.studios.", 0.07), tocar_musica('teclado.mp3'),
    escrever_lento("\nCuidado! Suas escolhas são importantes.\n\n Boa Sorte 😀\n\n", 0.07),
    parar_musica, esperar(2),
    cor_reset,
    pausar,
    cena_introducao. % Cena introdução é chamada


% Cena para a introdução da história
cena_introducao :-
    mostrar_ato(ato_titulo_1, "O ÚLTIMO DIA NORMAL"),
    tocar_musica('ambiente1.mp3'), esperar(2),

    caixa_narrador("Higor, um aluno de Ciência da Computação do CI-UFPB, estava se preparando para mais um dia normal de aula"),
    caixa_dialogo("Higor", "Queria tanto jogar GTA VI hoje, será que compensa faltar as aulas de hoje?"),
    caixa_narrador("Higor pensa na possibilidade de se recusar a ter uma bela aventura hoje.\nSerá que é uma boa ideia?"),
    caixa_escolha('Ficar em Casa', 'Ir para o CI', Opcao),

    % Processa a primeira escolha do jogo
    processar_escolha1(Opcao).


% Ficar em Casa. Esse predicado já leva a um final.
processar_escolha1(1) :-
    tocar_musica('ALazyPerson.mp3'),
    esperar(2),
    caixa_dialogo("Higor", "Rapaz, não irei para a aula! Vou é jogar GTA VI!"),
    caixa_narrador("Higor decide faltar para jogar GTA VI o dia todo! Então depois de algumas horas rolando a for you do tik tok ele liga\no PC para enfim jogar o tão esperado GTA VI, porém para tristeza dele, GTA VI foi lançado apenas para console...\nEntão ele passa 30 minutos chorando enquanto olhava pela janela do seu quarto o mundo sendo destruído."),
    mostrar_final(lazy).

% Ir para o CI
processar_escolha1(2) :-
    tocar_musica('ambiente1.mp3'), esperar(2),
    caixa_narrador("Higor lembrou que teria uma prova de arquitetura de computadores."),
    caixa_dialogo("Higor", "Droga! Hoje tem aquela prova de codar em assembly! Não posso faltar..."),
    caixa_narrador("Como Higor estava atrasado ele acabou esquecendo algo e então ele apenas tateia em cima de sua cama com as suas mãos\ne pega a primeira coisa que sente e que sabe que não é roupa suja.\nO que Higor pega em cima da cama?"),
    caixa_escolha('Machado', 'Walkie-Talkie', Opcao),

    % História segue dependendo do item
    processar_escolha2(Opcao).


processar_escolha2(1) :-
    pegar_item(machado),
    tocar_musica('ambiente1.mp3'), esperar(2),
    caixa_dialogo("Higor", "Ué, o que o machado do meu pai está fazendo na minha cama? Ah... vai isso mesmo então..."),
    item_adicionado('MACHADO DE ASSIS ADICIONADO AO INVENTÁRIO!'),

    caixa_narrador("Levar um machado para a aula é algo bem diferente, né? Pois bem, não julgarei..."),
    caixa_dialogo("Higor", "Narrador, não quebre a quarta parede, essa história é do pessoal que tá jogando..."),
    caixa_narrador("Certo, certo... vamos continuar então, não está mais aqui quem falou..."),

    caixa_dialogo("Higor", "Cara! Estou muito atrasado, e você ainda me atrapalha."),
    caixa_narrador("Desculpe, poxa... eu tô fazendo o meu melhor 🥺"),

    cena_prova(machado).

processar_escolha2(2) :-
    pegar_item(walkie),
    tocar_musica('ambiente1.mp3'),
    caixa_dialogo("Higor", "Legal, bem que eu queria mostrar isso pro Kaio!"),
    item_adicionado('WALKIE-TALKIE ADICIONADO AO INVENTÁRIO!'),

    caixa_narrador("Levar um Walkie-Talkie de brinquedo que recebeu de Assis 3 anos atrás, como se isso fosse ser útil..."),
    caixa_dialogo("Higor", "Ei! Me lembro que fiquei muito feliz com esse presente!"),
    caixa_dialogo("Higor", "Além disso, Narrador, não quebre a quarta parede cara, deixa o pessoal jogar!"),

    caixa_narrador("Tudo bem, eu entendi :3"),
    caixa_dialogo("Higor", "Caramba! Olha só, vou perder tempo com você e acabo me atrasando!"),
    caixa_narrador("Desculpe, poxa... Eu estou fazendo o meu máximo 😭"),

    cena_prova(walkie).


% [MELHORIA] Antes essa cena (prova + gritos) estava copiada duas vezes, uma para
% cada item. Agora fica num lugar só e só as falas diferentes dependem do item.
cena_prova(Item) :-
    caixa_narrador("Higor se apressa o mais rápido que pode para o Centro de Informática"), tocar_musica('correndo.mp3'), pausar, parar_musica,

    caixa_narrador("Algum tempo depois..."), tocar_musica('TypeMoon-6.mp3'), esperar(2),

    caixa_dialogo("Higor", "Que prova do cão menino..."),
    caixa_dialogo("Prof. Pômulo", "Pessoal, acabei de corrigir as provas..."),
    caixa_narrador("Pômulo é o professor de Arquitetura de Computadores da turma do 2° Período."),
    caixa_dialogo("Kaio", "E aí, Higor, como foi a prova, cara?"),
    caixa_dialogo("Higor", "Acho que não fui bem, mano..."),
    caixa_dialogo("Kaio", "Você é sempre pessimista, né, Higor?"),
    caixa_dialogo("Prof. Pômulo", "Pessoal, já venho aqui anunciar que estou desapontado com as notas... Kaio, você tirou 3."),
    caixa_dialogo("Kaio", "Passei a madrugada estudando pra isso, que droga!"),
    caixa_dialogo("Prof. Pômulo", "Foi a maior nota."),

    caixa_narrador("😭 😭 😭 😭 😭 😭 😭 😭"),

    caixa_dialogo("Kaio", "Ah, poderia ser bem pior, né, Higor..."),
    (   Item == machado
    ->  caixa_dialogo("Higor", "Kaio, você sabia que às vezes eu repenso sobre a nossa relação de amizade?")
    ;   caixa_dialogo("Higor", "Kaio, acho que você está me convencendo que o machado teria bem mais utilidade..."),
        caixa_dialogo("Kaio", "Machado?? Do que você tá falando, mano?"),
        caixa_dialogo("Higor", "Besteira, esquece...")
    ),
    caixa_narrador("Prof Pômulo estava a falar o restante das notas quando um barulho estranho o interrompeu..."),
    tocar_musica('quebrando.mp3'), esperar(2), parar_musica,
    caixa_dialogo("Prof. Pômulo", "O que será que foi isso? Um momento, turma."),
    caixa_narrador("Pômulo sai para averiguar o que causou aquele barulho"), tocar_musica('andando.mp3'), pausar,

    caixa_narrador("E pouco tempo depois..."), esperar(3), tocar_musica('gritoPomulo.mp3'), esperar(5), tocar_musica('TypeMoon-14.mp3'), esperar(3),
    caixa_dialogo("Kaio", "O que foi isso??!"), caixa_dialogo("Higor", "Eu não sei, cara!"),

    caixa_narrador("Alguns estudantes correram para ver o que tinha acontecido\noutros ficaram paralisados..."),

    caixa_dialogo("Kaio", "O que a gente faz, cara?!"),

    caixa_escolha('Ficar na sala', 'Sair da sala', Opcao),

    processar_escolha3(Opcao).



% ----------------------------------------------------------------------------- FICAR NA SALA
processar_escolha3(1) :-
    tocar_musica('TypeMoon-14.mp3'), esperar(3),
    caixa_dialogo("Higor", "Cara... acho melhor ficarmos na sala, a gente não sabe qual o perigo que tem lá fora."),
    caixa_dialogo("Kaio", "Ok..."),

    caixa_narrador("A turma decidiu barricar a porta com a mesa do professor, quando de repente..."), tocar_musica('romuloZumbi.mp3'), caixa_dialogo("Kaio", "    !    "), caixa_dialogo("Higor", "    !    "), esperar(6),
    pausar, tocar_musica('romuloQuebrando.mp3'), esperar(4), tocar_musica('romuloQuebrando2.mp3'), esperar(3), tocar_musica('TypeMoon-14.mp3'), esperar(3),
    caixa_narrador("Pômulo dá um chute na porta, quebrando-a. Porém Pômulo não parecia estar bem, ele estava dando leves tremedeiras\nseus olhos estavam vermelhos, parece que ele tinha entrado em luta corporal com alguém\nalém de uma marca de mordida sangrando em seu braço"),

    caixa_narrador("E sem mais nem menos Pômulo soltou um grunhido que foi seguido pela invasão de\nvárias pessoas com os mesmos sintomas de Pômulo e começaram a atacar os alunos"),

    caixa_dialogo("Higor", "Kaio! Corre, mano, por aqui!"), caixa_dialogo("Kaio", "Tô logo atrás! Corre!"),

    caixa_narrador("Higor e Kaio tentaram sair da sala no meio daquele caos, mas quando Higor chegou à porta\nalgo puxou Kaio, derrubando-o no chão"),
    caixa_dialogo("Kaio", "Ahhh, me larga, seu verme!"),

    caixa_dialogo("Higor", "Kaio..."), esperar(2),
    caixa_escolha('Ajudar Kaio', 'Abandonar Kaio', Opcao),

    processar_escolha3_2(Opcao).


% ----------------------------------------------------------------------------- SAIR DA SALA
processar_escolha3(2) :-
    entrar_grupo(kaio),
    tocar_musica('TypeMoon-14.mp3'), esperar(2),
    caixa_dialogo("Higor", "Mano... vamos sair daqui logo, porque aqui não tem para onde fugir."),
    caixa_dialogo("Kaio", "Beleza, mano! Mas a gente vai ter que passar por esses monstros!"),

    caixa_narrador("Higor e Kaio estão escondidos no canto da sala atrás de cadeiras, eles não sabem bem o que fazer...\nMas precisam sair da sala o mais rápido possível!"),

    caixa_dialogo("Kaio", "Cara, tive uma ideia..."), caixa_dialogo("Higor", "Então fale, rápido!!"),

    caixa_dialogo("Kaio", "Esses zumbis são bem lerdos, eu acho que posso distrair eles, contudo você vai ter que acertar eles com isso..."),

    caixa_narrador("Kaio mostra um taco de beisebol"), caixa_dialogo("Higor", "Você é doido, sabia? Tô achando que a amizade acaba aqui..."), caixa_dialogo("Kaio", "KKK, não sei por quê, mas tô me sentindo em um jogo..."),
    caixa_dialogo("Higor", "Mas é um jogo..."), caixa_dialogo("Kaio", "É um jogo?"), caixa_dialogo("Higor", "Esquece, esquece. Vamos terminar com isso!"), caixa_narrador("Higor pega o taco e fica à espreita de Kaio, ambos indo em direção à saída..."),
    caixa_dialogo("Kaio", "Cara, sério, tô confiando em ti"), caixa_dialogo("Higor", "Fica tranquilo..."), esperar(2), caixa_dialogo("Kaio", "Se tu errar, eu morro, desgraçado!!!"), caixa_dialogo("Higor", "Ei, por favor. Não faz a classificação indicativa subir..."),
    parar_musica,

    % [CORREÇÃO] se o jogador perder, só essa luta recomeça (antes o jogo travava no 2º minigame)
    checkpoint(luta_na_sala),

    caixa_dialogo("Higor", "Agora chega de papo! Rumbora!"), tocar_musica('dangarompaAction.mp3'), esperar(3), caixa_narrador("Higor e Kaio saem desesperados da sala e percebem que o CI estava no mais completo caos\npessoas sendo atacadas, conhecidos que pareciam estar loucos e gritaria por toda a parte"),
    caixa_narrador("Higor e Kaio veem uma pessoa conhecida que parecia estar fugindo de alguns infectados\nvocês conhecem ele! Era Miguel Lisboa"),

    caixa_escolha('Seguir Miguel Lisboa', 'Tentar fugir do CI', Opcao),

    processar_escolha4(Opcao).


luta_na_sala :-
    caixa_dialogo("Higor", "Agora o assunto é sério!"), esperar(2), tocar_musica('dangarompaAction2.mp3'),
    aviso_minigame,

    caixa_dialogo("Kaio", "Ei zumbi seboso, olha aqui!"), caixa_narrador("Kaio rebola na frente do zumbi que faz uma cara bem estranha...\nE logo depois avança bem rápido"),
    caixa_dialogo("Kaio", "É agora, Higor! Se liga!"), caixa_dialogo("Higor", "Certo..."),

    minigame("Acerta na Nuca!", 7), caixa_narrador("Higor acerta a nuca do zumbi com muito estilo. Ele cai no chão mole..."), caixa_dialogo("Higor", "Toma essa!"), caixa_dialogo("Kaio", "Boaaaa"),

    caixa_dialogo("Kaio", "Se liga, Higor, lá vem mais um!"), caixa_narrador("Mais um zumbi, dessa vez bem rápido, avança em Kaio. Ele não se preparou..."),

    caixa_dialogo("Kaio", "Droga!"), qte(f, 1.0),
    caixa_narrador("Higor agilmente empurra Kaio, desvia do ataque do zumbi e, no momento\nem que o zumbi tentou acertar Kaio, Higor acertou o braço dele com o taco"),
    caixa_dialogo("Kaio", "Caramba... tu é o cara..."), caixa_dialogo("Higor", "Nem sei como eu fiz isso..."), caixa_dialogo("Kaio", "Cara, vamos, só falta aquela horda ali"), caixa_narrador("Ambos avançam em direção à horda de zumbis, eles estavam atacando outros estudantes..."),

    caixa_dialogo("Kaio", "Olha aqui! Um lanche novinho pra vocês!"), caixa_narrador("Kaio acena e dá pulinhos para os ciberzumbis, eles até olham incrédulos...\nLogo depois todos avançam!"),

    caixa_dialogo("Higor", "Fedeu"), caixa_dialogo("Kaio", "Tomamo no papero..."), caixa_narrador("É... agora já era... 😨 😨"), caixa_dialogo("Higor", "Narrador, mais ajuda quem não atrapalha..."), caixa_dialogo("Higor", "Tô confiando em ti, cara"), caixa_dialogo("Kaio", "Em mim?!"), caixa_dialogo("Higor", "Calado! Isca viva. Não em você..."),

    caixa_narrador("Todos chegam e pulam em direção a eles..."),

    minigame("Pular pra cima, girar para esquerda, acertar a nuca do quarto, se abaixar, rasteira no quinto, desviar da garra do sexto e fazer 67", 45), caixa_dialogo("Kaio", "Cara... que isso que tu fez no final?"), caixa_dialogo("Higor", "Sei lá, os cara que programou não tavam bem das ideias...").



% ----------------------------------------------------------------------------- AJUDAR OU ABANDONAR KAIO
processar_escolha3_2(1) :-
    tocar_musica('TypeMoon-14.mp3'), esperar(3),
    caixa_dialogo("Higor", "KAIOOO! NÃO VOU DEIXAR VOCÊ!"),

    caixa_narrador("Higor corre em direção a Kaio, que estava sendo atacado pelo monstro similar a uma biomáquina"), parar_musica,

    caixa_dialogo("Higor", "Eu vou... eu vou..."), esperar(5),

    (   tem_item(machado)
    ->  kaio_salvo_pelo_machado
    ;   kaio_sem_arma
    ).

% Abandonar Kaio
processar_escolha3_2(2) :-
    tocar_musica('FriendsInDeath.mp3'), esperar(5),

    caixa_narrador("Higor está com medo, ele quer ajudar seu amigo... mas suas pernas não obedecem..."),
    caixa_dialogo("Higor", "Kaio...."), caixa_dialogo("Higor", "Desculpe, Kaio..."),

    caixa_narrador("Higor sai da sala...\nAo fundo foi possível notar um grito de desespero de Kaio..."),
    caixa_narrador("Contudo, Higor rejeitou a realidade no fundo da sua alma...\nAgora, do lado de fora da sala, no corredor destruído..."),

    caixa_dialogo("Higor", "O que eu faço agora... Estou perdido..."), caixa_narrador("Higor vê uma pessoa conhecida que parecia estar fugindo de alguns infectados, você conhece ele! Era Miguel Lisboa"),

    caixa_escolha('Seguir Miguel Lisboa', 'Tentar fugir do CI', Opcao),

    processar_escolha4_2(Opcao).


kaio_salvo_pelo_machado :-
    entrar_grupo(kaio),
    tocar_musica('TypeMoon-14.mp3'), esperar(2),
    caixa_dialogo("Higor", "O Machado!"),
    caixa_narrador("Higor pega o machado em sua bolsa rapidamente...\nMas um zumbi com partes robóticas no rosto o agarra"),
    caixa_dialogo("Higor", "Saiii! Tenho que salvar meu amigoo!"), parar_musica, esperar(2),

    caixa_narrador("Higor consegue se desvencilhar do monstro semelhante a um zumbi, até que..."), esperar(2), pausar,
    tocar_musica('correndo.mp3'), esperar(3), tocar_musica('machadada.mp3'), cor_vermelho, cor_negrito, nl,
    esperar(2), escrever_lento("Sangue", 0.3), nl, escrever_lento("Sangue\n", 0.2), nl, escrever_lento("Sangue", 0.1), nl, escrever_lento("Sangue", 0.07), cor_reset,
    tocar_musica('dokiTriste.mp3'), pausar,

    caixa_dialogo("Higor", "Você está bem, Kaio?"), caixa_dialogo("Kaio", "Muito... o... Obrigado, amigo, doeu um pouco"),

    caixa_narrador("Kaio estava aparentemente bem, o zumbi robô (se é assim que podemos chamar...)\nnão o mordeu, apesar de Kaio ter ficado com marcas por conta do impacto"),
    caixa_dialogo("Kaio", "Estou te devendo uma de verdade..."),

    caixa_narrador("Kaio dá um abraço em Higor..."), caixa_dialogo("Higor", "A gente é amigo há muito tempo, nem passou pela minha cabeça te deixar para trás..."),
    caixa_dialogo("Kaio", "Muito obrigado, você não deveria ter feito isso. Aliás... por que você tá com esse machado!?"),

    caixa_dialogo("Higor", "Sei lá, achei que seria útil na prova..."), caixa_dialogo("Kaio", "Cara, acho que eu é que vou repensar mais na hora de escolher amigos!"),
    tocar_musica('ALazyPerson.mp3'), esperar(2), caixa_dialogo("Kaio", "Espera, esse é o Machado de Assis?!"), esperar(2), caixa_dialogo("Higor", "Basicamente..."),
    caixa_dialogo("Kaio", "Carambolas, que massa! Assis é muito Top!"),

    caixa_narrador("Pra quem não sabe, Assis é o pai de Higor... legal, né? 😂😂"), caixa_dialogo("Kaio", "Opa, e aí, Narrador!"),

    caixa_dialogo("Higor", "Ignora ele, os meninos vão se atrasar no tempo da apresentação..."), esperar(3),
    caixa_dialogo("Kaio", "Que meninos? Tu tá bem?"), caixa_dialogo("Higor", "Deixa pra lá..."),

    caixa_narrador("O clima tava pesado, né, gente? É bom pegar mais leve 😃"), caixa_dialogo("Higor", "NARRADORR!"), caixa_narrador("Tá bom... parei...\nVamos continuar a história!"), tocar_musica('dangarompaAction.mp3'), pausar,

    caixa_narrador("Higor e Kaio vão ao corredor, saindo da sala e escapando dos 'Zumbis'\naté que Higor vê uma pessoa conhecida que parecia estar fugindo de alguns infectados\nvocê conhece ele! Era Miguel Lisboa"),

    caixa_dialogo("Kaio", "Cara, aquele cara ali está em apuros, hein... espera..."), caixa_dialogo("Higor", "Eu acho que conheço ele..."),
    caixa_dialogo("Kaio", "Cara, a gente tem que aproveitar essa brecha pra sair daqui..."), caixa_dialogo("Kaio", "Vamos fugir desse lugar rápido, eu sei um caminho!"),

    caixa_escolha('Seguir Miguel Lisboa', 'Tentar fugir do CI', Opcao),

    processar_escolha4(Opcao).


kaio_sem_arma :-
    tocar_musica('TypeMoon-14.mp3'), esperar(2),
    caixa_dialogo("Higor", "Eu não tenho nada aqui pra me ajudar..."),
    caixa_narrador("Higor não tem nada que possa usar como arma e não vê nada útil à sua volta...\nMas mesmo assim..."),
    caixa_dialogo("Higor", "Mas mesmo assim, Kaio é meu melhor amigo!"), parar_musica, esperar(2),

    caixa_narrador("Higor corre em direção a Kaio com todas as forças."), esperar(2), pausar, tocar_musica('correndo.mp3'), esperar(3), parar_musica,
    caixa_dialogo("Higor", "Kaio! Aguenta firme, cara, vou te ajudar!"), caixa_dialogo("Kaio", "Mano, sai daqui, ele já me mordeu, você tem que fugir..."),
    caixa_dialogo("Kaio", "Eu sinto que estou... mudando..."), caixa_dialogo("Higor", "Solta ele, seu zumbi de merda! Cala a boca, Kaio!"), tocar_musica('zumbi1.mp3'),
    caixa_dialogo("Higor", "SOLTAAAA!"), esperar(3), caixa_dialogo("Kaio", "HIGOOR! ATRÁS DE VO..."), tocar_musica('machadada.mp3'), esperar(2), parar_musica,
    caixa_dialogo("Higor", "AHH!"),

    tocar_musica('FriendsInDeath.mp3'), cor_vermelho, escrever_lento("S a n g u e", 0.1), nl, esperar(3),
    escrever_lento("S a n g u e", 0.1), pausar, nl, esperar(5), cor_reset,

    escrever_lento("Que frio...", 0.1), esperar(2), escrever_lento("\nEstou com muito sono...", 0.1), nl, nl,

    mostrar_final(friends).



% ----------------------------------------------------------------------------- CORREDOR
% COM Kaio
processar_escolha4(1) :- seguir_miguel.            % Ato II (ato_2.pro)
processar_escolha4(2) :-
    tocar_musica('dangarompaAction.mp3'), esperar(3),
    caixa_narrador("Higor e Kaio enxergam uma brecha ao perceber que boa parte dos infectados está perseguindo Miguel Lisboa."),
    caixa_dialogo("Kaio", "É agora, Higor! Enquanto eles correm atrás dele!"),
    caixa_dialogo("Higor", "Foi mal, Miguel... cada um por si hoje."),
    caixa_narrador("Eles então conseguem sair do Liepe e se deparam com duas rotas de fuga..."),
    cena_rotas_de_fuga.

% SEM Kaio
% [CORREÇÃO] essa cláusula tinha erro de sintaxe (bug 1) e o Prolog ignorava ela inteira
processar_escolha4_2(1) :- seguir_miguel.          % Ato II (ato_2.pro)
processar_escolha4_2(2) :-
    tocar_musica('dangarompaAction.mp3'), esperar(3),

    caixa_narrador("Higor enxerga uma brecha ao perceber que boa parte dos infectados está perseguindo Miguel Lisboa"),

    caixa_dialogo("Higor", "Tenho que aproveitar essa brecha, não adianta mais salvar ninguém"),
    caixa_dialogo("Higor", "Minha vida em primeiro lugar, o azar é daquele cara!"),

    caixa_narrador("Ele então consegue sair do Liepe e se depara com duas rotas de fuga..."),
    cena_rotas_de_fuga.


% [MELHORIA] As duas rotas de fuga (carro ou circular) agora servem para todo mundo:
% com ou sem Kaio, vindo do corredor ou depois de discutir com o Miguel.
cena_rotas_de_fuga :-
    caixa_dialogo("Higor", "Vamos usar a cabeça! Jogo sério agora!"), caixa_dialogo("Higor", "Tá cheio de zumbi por toda a parte, eu tenho 2 escolhas... "),
    caixa_dialogo("Higor", "Posso tentar fugir de carro. Acho que consigo fazer ligação direta em um desses..."), caixa_dialogo("Higor", "Contudo eu vou ter que passar por todos esses monstros..."),
    caixa_dialogo("Higor", "Eles não são muito rápidos, mas têm muita força individual..."), caixa_dialogo("Higor", "É como se fossem 'metade robôs'"),

    caixa_dialogo("Higor", "Plano B: O circular do CI, acho que tô vendo outros alunos ali... Parecem estar brigando?!"),
    caixa_dialogo("Higor", "Seria mais simples, tem poucos zumbis nesse caminho, o problema é aquele grandão ali..."), esperar(2),

    caixa_narrador("Tinha um zumbi que era bem maior que os demais, um dos seus braços estava completamente com peças robóticas\nEle parecia estar de olho em qualquer um que aparecesse..."),
    caixa_narrador("Era o prof. Pômulo...\nO braço onde ele levou a mordida ficou gigante e com várias partes afiadas..."),
    se(com(kaio), ( caixa_dialogo("Kaio", "Aquele ali é o Pômulo?! Ele já era assustador corrigindo prova..."),
                    caixa_dialogo("Higor", "Agora ele corrige gente.") )),
    caixa_dialogo("Higor", "Vamos lá, independente do que eu escolher... não vai ser fácil..."),

    caixa_escolha('Fugir de carro', 'Fugir de Circular', Opcao),
    processar_escolha5_2(Opcao).



% ----------------------------------------------------------------------------- A FUGA (carro ou circular)
% [MUDANÇA] A batalha contra o Pômulo agora acontece nos DOIS caminhos.
% A diferença está no final:
%   carro    -> Higor escapa                       -> The Runner
%   circular -> dirigir ônibus não é igual a carro  -> The Crash (morte)
% A batalha ficou com 2 minigames contra os zumbis e 2 contra o Pômulo.
processar_escolha5_2(Veiculo) :-
    tocar_musica('dangarompaAction.mp3'), esperar(2),
    (   Veiculo =:= 1
    ->  caixa_dialogo("Higor", "Vou de carro! Ligação direta e pé na tábua."),
        se(com(kaio), caixa_dialogo("Kaio", "Eu desenrolo a ligação direta, Higor! Só me leva até o carro!"))
    ;   caixa_dialogo("Higor", "Vou de circular! Com o ônibus dá pra salvar quem estiver em perigo, tem muito espaço! Além do mais, não deve ser tão diferente de dirigir um carro."),
        se(com(kaio), caixa_dialogo("Kaio", "Só vamo embora daqui logo!!"))
    ),
    caixa_narrador("Mas entre Higor e o estacionamento estava Pômulo, o zumbi cibernético gigante, parado olhando tudo que se move..."),
    caixa_narrador("Então uma pequena baratinha chega aos pés de Pômulo..."), parar_musica, tocar_musica('pomuloEsmaga.mp3'), esperar(3), tocar_musica('dangarompaAction.mp3'), pausar,

    caixa_dialogo("Higor", "Rapaz..."), caixa_narrador("Se ferrou..."), caixa_dialogo("Higor", "Me ferrei..."),
    caixa_narrador("No lugar onde Pômulo bateu com o braço gigante, formou-se uma cratera de 2 metros de diâmetro...\nE não se preocupem, a baratinha não foi atingida. Pômulo usou pouca força só para assustar."),
    caixa_dialogo("Higor", "Narrador, seus comentários não ajudam tanto, sabe..."), caixa_narrador("Não assustaria tanto quanto uma prova em Assembly..."), caixa_dialogo("Higor", "Realmente faz sentido..."),

    caixa_dialogo("Higor", "Prepare-se, Pômulo..."), caixa_narrador("Higor pega um taco de beisebol que estava jogado no chão,\nmuito provavelmente usado por outro estudante..."), caixa_dialogo("Higor", "Boraa!!"),
    se(com(kaio), caixa_dialogo("Kaio", "Eu vou na frente! Não morre, hein!")),

    aviso_minigame,
    checkpoint(fuga_zumbis),
    checkpoint(fuga_pomulo),

    tocar_musica('pomuloBateMuro.mp3'), esperar(2),
    caixa_narrador("Pômulo bate com tudo no muro do CI e fica preso nos escombros!"),
    caixa_dialogo("Higor", "Não acredito... deu certo!"),
    (   Veiculo =:= 1
    ->  final_carro
    ;   final_circular
    ).


fuga_zumbis :-
    caixa_narrador("Higor avança com cuidado, se escondendo nos escombros..."),
    caixa_narrador("Um zumbi que estava no chão agarra sua perna!"),
    caixa_dialogo("Higor", "Solta, bicho feio!!"),

    apertar_repetido(15, 5),

    caixa_narrador("Higor se solta e acerta o zumbi com o taco!"), caixa_dialogo("Higor", "Toma essa, idiota!"),
    caixa_narrador("Higor já está bem próximo quando algo cai em cima dele...\nUm zumbi pulou do teto do CI, derrubando-o no chão! Outros zumbis começam a se aproximar..."),
    caixa_dialogo("Higor", "Soltaaa! Eu não quero morrer!"),

    minigame("eU nAo qUeRo mOrREr, nAO QUeRo MorrEr", 30),

    caixa_narrador("Higor consegue se desvencilhar do zumbi, que cai numa lata de lixo cheia de destroços,\nfazendo um grande barulho, até que...").


fuga_pomulo :-
    caixa_dialogo("Higor", "     ?     "), parar_musica, caixa_narrador("Ao longe, Pômulo olhava no fundo dos olhos de Higor..."),
    tocar_musica('gritoZumbiPomulo.mp3'), esperar(3), nl, cor_vermelho, cor_negrito, escrever_lento("WASTED...", 0.3), nl, cor_reset, tocar_musica('dangarompaAction2.mp3'), caixa_narrador("Corre! Ué, cadê ele??"),
    caixa_dialogo("Higor (gritos ao longe)", "Não precisa avisar!!"),

    caixa_narrador("Pômulo avança MUITO RÁPIDO, destruindo tudo pela frente. No caminho, ele chuta um carro, que voa na direção de Higor!"),
    caixa_dialogo("Higor", "Que isso, mano!"),

    barra_timing,

    caixa_narrador("Higor rola para o lado no momento exato, e o carro se estraçalha no chão!"),
    caixa_dialogo("Higor", "Esse cara é muito pesado e muito atrapalhado... hum..."),
    caixa_narrador("Higor corre em direção a uma parede do CI. Pômulo vem atrás, levanta o braço gigante sem tirar os olhos de Higor e..."),

    qte(e, 1.0).


% Carro: Higor escapa
final_carro :-
    caixa_dialogo("Higor", "Agora é só entrar! Vai, liga, liga, liga!"),
    se(com(kaio), caixa_dialogo("Kaio", "Ligou! SÓ BORA!!")),
    parar_musica, tocar_musica('TheRunnerAndTheCrush.mp3'), esperar(3),
    (   com(kaio)
    ->  caixa_narrador("Higor e Kaio conseguem fugir de carro e avisar seus familiares sobre o ocorrido.\nTanto a família de Kaio quanto a família de Higor conseguiram fugir de João Pessoa, mas agora, em quarentena,\neles assistem pela TV ao apocalipse em João Pessoa. As forças armadas foram chamadas e a cidade estava cercada."),
        mostrar_final(runner, "Vocês fugiram juntos e salvaram suas famílias...\nMas, lá no CI, alguém ainda sabia como parar tudo isso.")
    ;   caixa_narrador("Higor consegue fugir de carro. Na estrada, lágrimas começam a descer dos seus olhos..."),
        caixa_dialogo("Higor", "Ué, por que estou chorando?? Ah... é porque eu estou vivo... queria estar com o meu amigo também..."),
        caixa_narrador("Higor e sua família conseguiram fugir de João Pessoa, mas agora, em quarentena, eles assistem pela TV\nao apocalipse em João Pessoa. As forças armadas foram chamadas e a cidade estava cercada."),
        mostrar_final(runner, "Você sobreviveu, mas isso fez você perceber algo que machucou muito:\nvocê era mais forte do que pensava e poderia ter feito mais, salvando aqueles que considera especiais.")
    ).

% Circular: dirigir ônibus não é igual a dirigir carro (roteiro original)
final_circular :-
    (   com(kaio)
    ->  caixa_narrador("Higor e Kaio correm até o circular e Higor assume o volante."),
        caixa_dialogo("Kaio", "Bora, bora, BORA!")
    ;   caixa_narrador("Higor corre até o circular e assume o volante.")
    ),
    caixa_dialogo("Higor", "Primeira marcha... ou essa é a ré?"),
    tocar_musica('quebrando.mp3'), esperar(2),
    (   com(kaio)
    ->  caixa_narrador("A verdade é que era sim diferente dirigir um ônibus. Higor e Kaio batem fortemente no muro do CI...\nbem no lugar onde Pômulo estava preso.")
    ;   caixa_narrador("A verdade é que era sim diferente dirigir um ônibus. Higor bate fortemente no muro do CI...\nbem no lugar onde Pômulo estava preso.")
    ),
    tocar_musica('gritoZumbiPomulo.mp3'), esperar(2),
    caixa_narrador("Os escombros se mexem. Pômulo se levanta. E atrás dele, a horda inteira de infectados vem atraída pelo barulho."),
    (   com(kaio)
    ->  caixa_dialogo("Kaio", "Higor... foi uma honra, mano."),
        caixa_narrador("Eles até conseguem mover o ônibus de novo, mas não o suficiente para escapar da horda de infectados."),
        mostrar_final(crash, "Vocês tentaram salvar todo mundo...\nmas ninguém tinha avisado que ônibus não freia igual a carro.")
    ;   caixa_narrador("Ele até consegue mover o ônibus de novo, mas não o suficiente para escapar da horda de infectados."),
        mostrar_final(crash)
    ).
