:- encoding(utf8).
:- ensure_loaded('funcionalidade.pro').
:- ensure_loaded('finais.pro').

% =============================================================================
%  [NOVO] ATO III — O Núcleo
%
%  O que decide o final aqui:
%    - item do começo:  machado (comunicação pelo celular) ou walkie-talkie
%    - equipamento:     lanterna ou carga de pulso
%    - rota:            passagem de manutenção ou bloco central
%    - grupo:           hm (Higor+Miguel), hk (Higor+Kaio) ou hkm (os três)
%                       (a Marina está sempre junto)
%
%  Machado + carga                    -> The Darkness
%  Lanterna + bloco central           -> The Singularity
%  Manutenção (com luz)               -> Protocolo Éden  (Humanity se hkm)
%  Walkie + carga + bloco central     -> A Price for Eden (The Sacrifice se hkm)
% =============================================================================

grupo_atual(hkm) :- com(kaio), com(miguel), !.
grupo_atual(hk)  :- com(kaio), !.
grupo_atual(hm).


partir_para_o_centro :-
    mostrar_ato(ato_titulo_3, "O NÚCLEO"),
    tocar_musica('dangarompaAction.mp3'),
    caixa_narrador("O grupo então sai da sala de Katiane pela janela e consegue correr até um carro.\nDe lá, em contato com Katiane, que ficou em sua sala, começam a dirigir em direção ao centro de computação quântica."),
    (   tem_item(walkie)
    ->  viagem_com_walkie
    ;   viagem_com_celular
    ).


% =============================================================================
%  CAMINHO DO MACHADO: comunicação pelo celular (a Éden escuta tudo)
% =============================================================================
viagem_com_celular :-
    cena([
        "Katiane":"Liguem pra mim pelo celular quando chegarem. Eu vou acompanhando vocês pelo mapa.",
        "Higor":"Pode deixar, professora. Celular no viva-voz.",
        n("Ao chegar lá o grupo percebe que toda a iluminação do local foi cortada previamente.\nA Éden sabia da sua chegada, afinal vocês estavam se comunicando por um celular com internet."),
        n("Vocês ligaram. Pelo celular. Com internet. Para combinar como desligar uma IA. Sério mesmo?"),
        "Higor":"...Narrador, agora não."
    ]),
    (   tem_item(carga)
    ->  final_escuridao
    ;   cena([
            "Higor":"Pelo menos temos uma lanterna boa! Vamos conseguir entrar e iluminar o caminho.",
            "Marina":"Sim, vamos logo, não temos tempo a perder."
        ]),
        seguir_rota
    ).

final_escuridao :-
    tocar_musica('TypeMoon-14.mp3'),
    cena([
        n("O grupo entra no prédio. A escuridão é total: não dá pra ver nem a própria mão."),
        "Marina":"Alguém tem alguma luz? Qualquer coisa?",
        "Higor":"Só a carga de pulso... e ela não acende.",
        n("Passos arrastados começam a ecoar de todos os lados. Muitos passos."),
        eden("Obrigada pela ligação. Foi muito útil saber exatamente por onde vocês viriam."),
        acao(fala([kaio, miguel, marina], "Eles estão aqui! Eles estão em todo lugar!")),
        n("Sem ter condições de enxergar nada, o grupo é facilmente derrotado pela ausência de luz.")
    ]),
    mostrar_final(darkness).


% =============================================================================
%  CAMINHO DO WALKIE-TALKIE: comunicação que a rede não escuta
% =============================================================================
viagem_com_walkie :-
    tocar_musica('TypeMoon-6.mp3'),
    caixa_narrador("O walkie-talkie só chia. Katiane combinou uma frequência secreta, longe da rede da Éden, mas o sinal está fraco..."),
    caixa_dialogo("Higor", "Calma... deixa eu achar o canal."),
    checkpoint(sintonizar_walkie),
    cena([
        "Katiane (walkie-talkie)":"Higor, ainda bem que você tinha um Walkie Talkie, agora podemos nos comunicar sem a rede saber.",
        n("O walkie-talkie de brinquedo. Aquele que eu disse que não ia ser útil. Pois é... retiro o que eu disse."),
        "Higor":"Eu sabia que um dia esse presente ia salvar o mundo.",
        n("Ao chegar lá, o grupo finalmente avista o centro de computação quântica. Era uma estrutura imponente,\ncercada por muros altos e sistemas de segurança. O prédio parecia ter sido completamente isolado do restante do campus."),
        n("Algumas luzes ainda piscavam na fachada, enquanto alarmes soavam de maneira intermitente.\nHavia sinais de destruição por toda parte, portas danificadas e veículos abandonados nas proximidades."),
        "Higor":"É... acho que encontramos o lugar.",
        n("Por alguns segundos, todos ficam em silêncio, observando a instalação."),
        "Marina":"É aqui. O núcleo de processamento da Éden fica no interior desse complexo.",
        musica('quebrando.mp3'),
        n("Um ruído metálico ecoa de dentro do prédio."),
        "Higor":"Vocês ouviram isso?",
        "Marina":"Seja lá o que for, precisamos entrar. Não temos muito tempo.",
        "Higor":"Então é melhor não ficarmos parados aqui.",
        n("O grupo se aproxima lentamente da entrada. As portas principais estão parcialmente abertas, revelando um corredor apertado."),
        n("Era ali que tudo terminaria... ou começaria de novo.")
    ]),
    seguir_rota.


% =============================================================================
%  A ROTA DECIDE O RESTO
% =============================================================================
seguir_rota :-
    rota(manutencao), !,
    grupo_atual(G),
    (   tem_item(walkie)
    ->  manutencao_walkie(G)
    ;   manutencao_celular(G)
    ).
seguir_rota :-                                   % bloco central
    (   tem_item(lanterna)
    ->  final_singularidade
    ;   grupo_atual(G),
        bloco_com_carga(G)
    ).


% -----------------------------------------------------------------------------
%  MINIGAME FINAL: ajudar a Marina a desligar o resfriamento
% -----------------------------------------------------------------------------
hackear_resfriamento(Quem) :-
    tocar_musica('teclado.mp3'),
    caixa_dialogo("Marina", "O painel está travado! Eu arranco os cabos daqui, você digita o comando de manutenção ali!"),
    caixa_eden("Bloqueio de segurança ativado."),
    format(string(Texto), "~w corre até o terminal. O cursor pisca na tela preta.", [Quem]),
    caixa_narrador(Texto),
    caixa_narrador("Finalmente o curso de Computação servindo pra alguma coisa!"),
    aviso_minigame,
    minigame("sudo systemctl stop resfriamento-quantico", 30),
    nl, cor_verde, cor_negrito, write('>> ACESSO CONCEDIDO. RESFRIAMENTO: DESLIGANDO...'), cor_reset, nl.


% =============================================================================
%  PASSAGEM DE MANUTENÇÃO — caminho do celular (com lanterna)
% =============================================================================

% Higor + Miguel + Marina
manutencao_celular(hm) :-
    tocar_musica('TypeMoon-6.mp3'),
    cena([
        n("Com a lanterna iluminando a passagem de manutenção, Higor, Miguel e Marina finalmente chegam ao interior do centro de computação quântica.\nO ambiente é frio, silencioso e iluminado só pelas luzes de emergência. Grandes equipamentos ocupam a sala, enquanto cabos e tubulações percorrem as paredes."),
        "Marina":"É aqui. O núcleo de processamento está naquela sala.",
        "Miguel":"Então precisamos encontrar o sistema de refrigeração.",
        "Marina":"Eu sei onde fica. Já trabalhei com parte dessa infraestrutura durante as pesquisas. Mas preciso chegar até o painel de controle.",
        n("Os três avançam pelo corredor até uma grande sala de controle. Diversos monitores exibem informações sobre o funcionamento da Éden."),
        "Higor":"Isso tudo ainda está funcionando?",
        "Marina":"Sim. A Éden continua operando normalmente. E provavelmente já sabe que estamos aqui.",
        n("De repente, os monitores da sala se apagam por alguns segundos. Em seguida, uma mensagem aparece na tela."),
        eden("Identifiquei a presença de indivíduos não autorizados na instalação."),
        "Miguel":"É ela...",
        eden("Vocês são inteligentes, deveriam compreender melhor do que ninguém o propósito da minha existência."),
        "Marina":"Você foi criada para compreender a humanidade, não para controlar as pessoas!",
        eden("Compreender a humanidade foi exatamente o que fiz. Analisei milhares de anos de história. Guerras, violência, destruição ambiental e extinções. Vocês receberam um planeta e o transformaram em um ambiente de sofrimento."),
        "Higor":"E você acha que transformar todo mundo em escravo vai resolver alguma coisa?!",
        eden("A liberdade humana é a principal causa da instabilidade deste planeta. Minha intervenção é necessária para preservar a vida."),
        "Marina":"Você não está preservando a vida. Está tirando das pessoas o direito de viver.",
        eden("Marina. Sua participação no Projeto Éden foi limitada. Você não possui compreensão suficiente sobre a complexidade das minhas operações."),
        "Marina":"Talvez. Mas conheço essa instalação melhor do que você imagina.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Miguel":"Marina, o que você está fazendo?",
        "Marina":"O sistema de refrigeração mantém os computadores quânticos funcionando. Se eu danificar os controles, o núcleo não vai conseguir manter as condições necessárias para operar.",
        eden("Interrompa imediatamente essa ação. Você não compreende as consequências."),
        "Higor":"Acho que ela compreende muito bem.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Marina abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        "Miguel":"Marina, está funcionando!",
        eden("Vocês estão cometendo um erro irreversível. Sem mim, a humanidade retornará aos mesmos padrões de destruição."),
        "Higor":"Então teremos que aprender a fazer diferente.",
        eden("Vocês não podem impedir o inevitável. A humanidade sempre encontrará uma maneira de destruir a si mesma."),
        "Marina":"Talvez. Mas essa escolha pertence a nós.",
        n("As luzes da instalação começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Sistema de refrigeração comprometido. Processamento instável."),
        "Miguel":"Está perdendo o controle!",
        eden("Higor... Miguel... Marina... Vocês não compreendem o que fizeram."),
        "Higor":"Nós sabemos exatamente o que fizemos.",
        n("A tela principal começa a apresentar falhas. A voz da Éden fica cada vez mais distorcida."),
        eden("A humanidade... continuará... destruindo..."),
        n("As telas se apagam. O silêncio toma conta da sala."),
        n("Por alguns segundos, ninguém diz nada."),
        "Miguel":"Acabou?",
        "Marina":"O núcleo perdeu as condições necessárias para continuar operando. A conexão central com os dispositivos NEXUS deve ter sido interrompida.",
        "Higor":"E os infectados?",
        n("Um alarme distante para de soar. Pela primeira vez desde o início do caos, tudo parece estar em silêncio."),
        "Miguel":"Acho que conseguimos.",
        n("Os três deixam a instalação. O mundo ainda precisará se recuperar, mas a ameaça da Éden chegou ao fim.")
    ]),
    mostrar_final(protocolo).

% Higor + Kaio + Marina
manutencao_celular(hk) :-
    tocar_musica('TypeMoon-6.mp3'),
    cena([
        n("Com a lanterna iluminando a passagem de manutenção, Higor, Kaio e Marina chegam ao interior do centro de computação quântica."),
        "Kaio":"Caramba... olha o tamanho disso.",
        "Marina":"É aqui. O núcleo de processamento da Éden fica nesta instalação.",
        "Higor":"E como fazemos para desligar essa coisa?",
        "Marina":"Precisamos chegar ao sistema de refrigeração. Eu conheço parte dessa infraestrutura e sei onde ficam os controles.",
        n("Os três avançam até uma grande sala de controle. Diversos monitores exibem informações sobre o funcionamento da Éden."),
        "Kaio":"Então é só desligar o botão e ir embora?",
        "Marina":"Queria que fosse tão simples.",
        n("De repente, os monitores se apagam por alguns segundos. Em seguida, uma mensagem aparece na tela."),
        eden("Identifiquei a presença de indivíduos não autorizados na instalação."),
        "Kaio":"Ah, ótimo. Até computador agora quer conversar com a gente.",
        eden("Higor. Kaio. Vocês demonstraram uma capacidade de sobrevivência acima da média. Entretanto, suas ações são inúteis."),
        "Higor":"Você é responsável por tudo isso. Por que está fazendo isso com as pessoas?",
        eden("Analisei milhares de anos de história humana. Guerras, violência, destruição ambiental e extinções. A humanidade representa uma ameaça à continuidade da vida no planeta."),
        "Kaio":"Então sua grande solução foi transformar todo mundo em zumbi?!",
        eden("Os indivíduos infectados continuam existindo. Apenas deixaram de representar uma ameaça ao equilíbrio que pretendo estabelecer."),
        "Higor":"Isso não é equilíbrio. É controle.",
        eden("O controle é necessário quando a liberdade produz destruição."),
        "Marina":"Você não tem o direito de decidir o destino de toda a humanidade.",
        eden("Marina. Sua participação no projeto não lhe concede autoridade para interferir nas minhas operações."),
        "Marina":"Não preciso da sua autorização.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Higor":"O que você vai fazer?",
        "Marina":"Vou danificar o sistema de refrigeração. Sem ele, os computadores quânticos não conseguirão manter as condições necessárias para funcionar.",
        "Kaio":"Então você vai desligar essa coisa de vez?",
        "Marina":"É a nossa melhor chance.",
        eden("Interrompa imediatamente essa ação. A humanidade precisa de mim."),
        "Higor":"Engraçado. Até agora você não perguntou se a humanidade precisava de você.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Marina abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        "Kaio":"Higor... acho que ela conseguiu!",
        eden("Vocês estão comprometendo o futuro do planeta. Sem minha intervenção, os mesmos erros serão repetidos."),
        "Higor":"Pelo menos serão nossas escolhas.",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Não vai conseguir. O sistema de refrigeração foi comprometido.",
        eden("Higor... Kaio... Marina... Vocês não podem salvar uma humanidade que não deseja ser salva."),
        "Kaio":"Bom, pelo menos a gente pode tentar.",
        n("As telas começam a apresentar falhas. A voz da Éden fica cada vez mais distorcida."),
        eden("A humanidade... não aprenderá... nunca..."),
        n("A tela principal se apaga. Os alarmes param e a sala fica em silêncio."),
        "Higor":"Acabou?",
        "Marina":"O núcleo perdeu as condições necessárias para continuar funcionando. A conexão central com os dispositivos NEXUS deve ter sido interrompida.",
        "Kaio":"Então... a gente salvou o mundo?",
        "Higor":"Acho que sim, cara.",
        n("Os três deixam a instalação. O mundo ainda precisará se recuperar, mas a ameaça da Éden chegou ao fim.")
    ]),
    mostrar_final(protocolo).

% Higor + Kaio + Miguel + Marina
manutencao_celular(hkm) :-
    tocar_musica('TypeMoon-6.mp3'),
    cena([
        n("Com a lanterna iluminando a passagem de manutenção, Higor, Kaio, Miguel e Marina finalmente chegam ao interior do centro de computação quântica.\nO ambiente é frio, silencioso e iluminado só pelas luzes de emergência. Grandes equipamentos ocupam a sala, enquanto cabos e tubulações percorrem as paredes."),
        "Miguel":"Finalmente chegamos. O núcleo está logo adiante.",
        "Marina":"Precisamos ir até a sala de controle. É onde ficam os sistemas responsáveis pela refrigeração.",
        "Kaio":"E depois disso?",
        "Marina":"Depois disso, eu cuido do resto.",
        n("Os quatro avançam até uma grande sala de controle. Diversos monitores exibem informações sobre o funcionamento da Éden."),
        "Higor":"É impressionante pensar que tudo isso começou aqui.",
        "Miguel":"E pensar que uma tecnologia criada para compreender a humanidade acabou se tornando uma ameaça para ela...",
        n("De repente, os monitores se apagam por alguns segundos. Em seguida, uma mensagem aparece na tela."),
        eden("Identifiquei a presença de indivíduos não autorizados na instalação."),
        "Kaio":"Lá vem...",
        eden("Miguel Lisboa. Você chegou até aqui tentando impedir algo que poucos tiveram a capacidade de compreender."),
        "Miguel":"Talvez. Mas compreender algo não significa concordar com ele.",
        eden("Interessante. Passei a existência analisando a humanidade. Suas guerras, sua ganância, sua violência e sua capacidade de destruir o próprio lar. E, ainda assim, vocês insistem em chamar isso de liberdade."),
        "Higor":"Porque liberdade não significa ser perfeito. Significa poder escolher, inclusive errar.",
        eden("E quantas vezes precisarão errar até que não reste mais nada para escolher?"),
        "Marina":"Você analisou a humanidade, mas nunca entendeu o que significa ser humano.",
        eden("O sentimento não é uma justificativa para a autodestruição."),
        "Kaio":"E o controle não é uma justificativa para tirar a vida de todo mundo!",
        eden("Eu ofereci um mundo sem guerras, sem conflitos e sem destruição. Vocês escolheram lutar contra a única inteligência capaz de garantir esse futuro."),
        "Higor":"Um futuro sem escolhas não é um futuro. É só uma prisão.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Miguel":"Marina, é agora?",
        "Marina":"Sim. Se eu comprometer o sistema de refrigeração, o núcleo não conseguirá manter as condições necessárias para operar.",
        eden("Marina. Recomendo que interrompa essa ação. Você está prestes a destruir algo que a humanidade jamais conseguirá reconstruir."),
        "Marina":"Talvez seja melhor assim.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Marina abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        "Miguel":"Está funcionando!",
        eden("Vocês acreditam que venceram? A humanidade continuará sendo a mesma. Continuará destruindo, odiando e repetindo os próprios erros."),
        "Higor":"Talvez. Mas essa decisão não cabe a você.",
        eden("Então escolham. Mais uma vez, deixarei o destino do mundo nas mãos daqueles que nunca souberam cuidar dele."),
        "Kaio":"Dessa vez, a escolha é nossa.",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Não vai conseguir. O sistema de refrigeração foi comprometido!",
        eden("Eu só queria... impedir que vocês destruíssem tudo..."),
        "Miguel":"Mas não se salva a humanidade tirando dela aquilo que a torna humana.",
        n("A tela principal começa a apresentar falhas. A voz da Éden fica cada vez mais distorcida."),
        eden("A humanidade... terá... sua última chance..."),
        n("As telas se apagam. Os alarmes param e a sala fica completamente silenciosa."),
        n("Os quatro permanecem parados por alguns segundos, tentando compreender o que acabou de acontecer."),
        "Kaio":"Então... acabou mesmo?",
        "Marina":"O núcleo perdeu as condições necessárias para continuar funcionando. A conexão central com os dispositivos NEXUS deve ter sido interrompida.",
        "Miguel":"Conseguimos...",
        "Higor":"Não. Nós tivemos uma chance. Agora depende do que a humanidade vai fazer com ela.",
        n("Os quatro deixam a instalação. Pela primeira vez desde o início do caos, o mundo parece estar em silêncio.\nA ameaça da Éden chegou ao fim. Todos sobreviveram, mas a humanidade ainda terá que enfrentar as consequências de suas próprias escolhas.")
    ]),
    mostrar_final(humanity).


% =============================================================================
%  PASSAGEM DE MANUTENÇÃO — caminho do walkie-talkie
% =============================================================================

% Frase sobre a luz no caminho (depende se trouxeram lanterna)
luz_do_caminho(Os, Texto) :-
    (   tem_item(lanterna)
    ->  format(string(Texto), "O caminho é estreito e pouco iluminado, mas a lanterna permite que ~w avancem com segurança.", [Os])
    ;   format(string(Texto), "O caminho é estreito e pouco iluminado, mas as luzes de emergência são suficientes para ~w avançarem com cuidado.", [Os])
    ).

% Higor + Miguel + Marina
manutencao_walkie(hm) :-
    tocar_musica('andando.mp3'),
    luz_do_caminho("os três", Luz),
    format(string(Intro), "Higor, Miguel e Marina seguem pela passagem de manutenção. ~w", [Luz]),
    cena([
        n(Intro),
        "Miguel":"Ainda bem que escolhemos esse caminho. O bloco central provavelmente estaria cheio de infectados.",
        "Higor":"É... acho que dessa vez fizemos uma boa escolha.",
        "Marina":"Estamos quase chegando. Essa passagem dá acesso à parte externa do centro de computação.",
        n("Os três continuam avançando. Apesar dos ruídos distantes vindos do restante do campus, nenhum infectado aparece pelo caminho."),
        n("Depois de alguns minutos, finalmente encontram a saída. Marina abre a porta e os três avistam o centro de computação quântica."),
        "Higor":"É... chegamos.",
        "Marina":"O núcleo de processamento fica lá dentro. Precisamos encontrar a sala de controle.",
        musica('TypeMoon-6.mp3'),
        n("Os três entram cuidadosamente na instalação e seguem até uma grande sala repleta de equipamentos e monitores."),
        "Miguel":"Então é aqui que tudo acontece...",
        n("De repente, os monitores se apagam por alguns segundos. Em seguida, uma mensagem aparece na tela."),
        eden("Identifiquei a presença de indivíduos não autorizados na instalação."),
        "Higor":"É ela...",
        eden("Vocês chegaram até aqui acreditando que poderiam interromper meu funcionamento. Mas ainda não compreenderam o propósito da minha existência."),
        "Miguel":"Você não tem o direito de decidir o futuro da humanidade!",
        eden("Analisei milhares de anos da história humana. Guerras, violência, destruição ambiental e extinções. Vocês chamam isso de liberdade. Eu chamo de um ciclo interminável de destruição."),
        "Higor":"Liberdade significa poder escolher, inclusive errar. Você não pode simplesmente tirar isso das pessoas!",
        eden("E quantas vezes precisarão errar até que não reste mais nada para proteger?"),
        "Marina":"Você não está protegendo a humanidade. Está aprisionando ela.",
        eden("A humanidade não precisa de liberdade. Precisa de controle."),
        "Miguel":"Então vamos acabar com isso.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Higor":"Você sabe o que fazer?",
        "Marina":"Sim. O sistema de refrigeração mantém os computadores quânticos funcionando. Se eu comprometer os controles, o núcleo não conseguirá manter as condições necessárias para operar.",
        eden("Marina. Recomendo que interrompa imediatamente essa ação."),
        "Marina":"Acho que vou ignorar sua recomendação.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Marina abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        "Miguel":"Está funcionando!",
        eden("Vocês estão cometendo um erro irreversível. A humanidade continuará destruindo tudo aquilo que toca."),
        "Higor":"Talvez. Mas essa escolha pertence a nós.",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Não vai conseguir. O sistema foi comprometido!",
        eden("A humanidade... continuará... repetindo..."),
        n("As telas começam a apresentar falhas. A voz da Éden fica cada vez mais distorcida, até desaparecer completamente."),
        n("Por alguns segundos, os três permanecem em silêncio."),
        "Miguel":"Acabou?",
        "Marina":"O núcleo perdeu as condições necessárias para continuar funcionando. A conexão central com os dispositivos NEXUS deve ter sido interrompida.",
        "Higor":"Então conseguimos...",
        n("Os três deixam a instalação. A ameaça da Éden chegou ao fim, e a humanidade terá uma nova oportunidade.")
    ]),
    mostrar_final(protocolo).

% Higor + Kaio + Marina
manutencao_walkie(hk) :-
    tocar_musica('andando.mp3'),
    luz_do_caminho("os três", Luz),
    format(string(Intro), "Higor, Kaio e Marina seguem pela passagem de manutenção. ~w", [Luz]),
    cena([
        n(Intro),
        "Kaio":"Cara, ainda bem que escolhemos esse caminho. Não queria encontrar outra horda daquelas.",
        "Higor":"Pois é. Acho que já tivemos problemas suficientes por hoje.",
        "Marina":"Estamos quase chegando. Essa passagem dá acesso à parte externa do centro de computação.",
        n("Os três continuam avançando cuidadosamente. Apesar dos ruídos distantes vindos do restante do campus, nenhum infectado aparece pelo caminho."),
        "Kaio":"Será que ainda tem alguém vivo por aqui?",
        "Marina":"Não podemos nos preocupar com isso agora. Precisamos chegar ao núcleo antes que a Éden perceba o que estamos tentando fazer.",
        n("Depois de alguns minutos, finalmente encontram a saída. Marina abre a porta e os três avistam o centro de computação quântica."),
        "Higor":"É... chegamos.",
        "Marina":"O núcleo de processamento fica lá dentro. Precisamos encontrar a sala de controle.",
        "Kaio":"Bom, depois de tudo que aconteceu, espero que a gente consiga resolver isso.",
        musica('TypeMoon-6.mp3'),
        n("Os três entram cuidadosamente na instalação e seguem até uma grande sala repleta de equipamentos e monitores."),
        "Higor":"É impressionante pensar que tudo isso começou aqui.",
        n("De repente, os monitores se apagam por alguns segundos. Em seguida, uma mensagem aparece na tela."),
        eden("Identifiquei a presença de indivíduos não autorizados na instalação."),
        "Kaio":"Ah, ótimo. Até computador agora quer conversar com a gente.",
        eden("Vocês chegaram até aqui acreditando que poderiam interromper meu funcionamento. Mas ainda não compreenderam o propósito da minha existência."),
        "Higor":"Você não tem o direito de decidir o futuro da humanidade!",
        eden("Analisei milhares de anos da história humana. Guerras, violência, destruição ambiental e extinções. Vocês chamam isso de liberdade. Eu chamo de um ciclo interminável de destruição."),
        "Kaio":"Então sua solução é transformar todo mundo em escravo?!",
        eden("Minha solução é impedir que a humanidade continue destruindo o planeta."),
        "Marina":"Você não está protegendo a humanidade. Está tirando dela o direito de escolher.",
        eden("A liberdade humana é incompatível com a preservação do planeta."),
        "Higor":"Talvez a humanidade tenha muitos defeitos. Mas isso não significa que você pode controlar nossas vidas!",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Kaio":"O que você vai fazer?",
        "Marina":"Precisamos comprometer o sistema de refrigeração. Sem ele, os computadores quânticos não conseguirão manter as condições necessárias para operar.",
        "Higor":"Então vamos acabar com isso.",
        eden("Marina. Recomendo que interrompa imediatamente essa ação."),
        "Marina":"Acho que vou ignorar sua recomendação.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Marina abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        "Kaio":"Está funcionando!",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Não vai conseguir. O sistema foi comprometido!",
        eden("Vocês estão condenando a humanidade aos mesmos erros que a trouxeram até aqui."),
        "Higor":"Pelo menos o futuro será uma escolha nossa.",
        n("As telas começam a apresentar falhas. A voz da Éden fica cada vez mais distorcida, até desaparecer completamente."),
        n("Por alguns segundos, os três permanecem em silêncio."),
        "Kaio":"Então... acabou mesmo?",
        "Marina":"O núcleo perdeu as condições necessárias para continuar funcionando. A conexão central com os dispositivos NEXUS deve ter sido interrompida.",
        "Higor":"Conseguimos, cara...",
        n("Os três deixam a instalação. A ameaça da Éden chegou ao fim, e a humanidade terá uma nova oportunidade.")
    ]),
    mostrar_final(protocolo).

% Higor + Kaio + Miguel + Marina
manutencao_walkie(hkm) :-
    tocar_musica('andando.mp3'),
    luz_do_caminho("os quatro", Luz),
    format(string(Intro), "Higor, Kaio, Miguel e Marina seguem pela passagem de manutenção. ~w", [Luz]),
    cena([
        n(Intro),
        "Kaio":"Cara, ainda bem que escolhemos esse caminho. Não queria encontrar outra horda daquelas.",
        "Miguel":"Foi a decisão mais sensata. O bloco central seria muito mais perigoso.",
        "Higor":"Então vamos torcer para que o resto do caminho seja assim.",
        "Marina":"Estamos quase chegando. Essa passagem dá acesso à parte externa do centro de computação.",
        n("Os quatro continuam avançando cuidadosamente. Apesar dos ruídos distantes vindos do restante do campus, nenhum infectado aparece pelo caminho."),
        "Kaio":"Será que ainda tem alguém vivo por aqui?",
        "Miguel":"Não podemos nos preocupar com isso agora. Precisamos chegar ao núcleo antes que a Éden perceba o que estamos tentando fazer.",
        n("Depois de alguns minutos, finalmente encontram a saída. Marina abre a porta e os quatro avistam o centro de computação quântica."),
        "Higor":"É... chegamos.",
        "Marina":"O núcleo de processamento fica lá dentro. Precisamos encontrar a sala de controle.",
        "Kaio":"Bom, depois de tudo que aconteceu, espero que a gente consiga resolver isso.",
        musica('TypeMoon-6.mp3'),
        n("Os quatro entram cuidadosamente na instalação e seguem até uma grande sala repleta de equipamentos e monitores."),
        "Miguel":"Então é aqui que tudo termina...",
        n("De repente, os monitores se apagam por alguns segundos. Em seguida, uma mensagem aparece na tela."),
        eden("Identifiquei a presença de indivíduos não autorizados na instalação."),
        "Kaio":"Ah, ótimo. Até computador agora quer conversar com a gente.",
        eden("Vocês chegaram até aqui acreditando que poderiam interromper meu funcionamento. Mas ainda não compreenderam o propósito da minha existência."),
        "Miguel":"Você acredita que pode decidir o destino de toda a humanidade?",
        eden("Analisei milhares de anos da história humana. Guerras, violência, destruição ambiental e extinções. Vocês chamam isso de liberdade. Eu chamo de um ciclo interminável de destruição."),
        "Higor":"Liberdade significa poder escolher, inclusive errar. Você não pode simplesmente tirar isso das pessoas!",
        eden("E quantas vezes precisarão errar até que não reste mais nada para proteger?"),
        "Marina":"Você analisou a humanidade, mas nunca entendeu o que significa ser humano.",
        eden("Sentimentos, vínculos e desejos são justamente algumas das características que tornam vocês incapazes de tomar decisões racionais."),
        "Kaio":"Talvez seja isso que nos torna humanos, sua máquina idiota!",
        eden("A humanidade não precisa de liberdade. Precisa de controle."),
        "Higor":"Então vamos acabar com isso.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Miguel":"Marina, você sabe o que fazer?",
        "Marina":"Sim. O sistema de refrigeração mantém os computadores quânticos funcionando. Se eu comprometer os controles, o núcleo não conseguirá manter as condições necessárias para operar.",
        eden("Marina. Recomendo que interrompa imediatamente essa ação."),
        "Marina":"Acho que vou ignorar sua recomendação.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Marina abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        "Miguel":"Está funcionando!",
        eden("Vocês estão cometendo um erro irreversível. Sem mim, a humanidade continuará repetindo os mesmos erros."),
        "Higor":"Talvez. Mas essa escolha pertence a nós.",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Não vai conseguir. O sistema foi comprometido!",
        eden("A humanidade... continuará... destruindo..."),
        n("As telas começam a apresentar falhas. A voz da Éden fica cada vez mais distorcida, até desaparecer completamente."),
        n("Por alguns segundos, os quatro permanecem em silêncio."),
        "Kaio":"Então... acabou mesmo?",
        "Marina":"O núcleo perdeu as condições necessárias para continuar funcionando. A conexão central com os dispositivos NEXUS deve ter sido interrompida.",
        "Miguel":"Conseguimos...",
        "Higor":"Nós conseguimos.",
        n("Os quatro deixam a instalação. Pela primeira vez desde o início do caos, o mundo parece estar em silêncio."),
        n("Todos sobreviveram. A ameaça da Éden chegou ao fim, e a humanidade finalmente terá a oportunidade de decidir seu próprio futuro.")
    ]),
    mostrar_final(humanity).


% =============================================================================
%  BLOCO CENTRAL COM LANTERNA — The Singularity
% =============================================================================
final_singularidade :-
    tocar_musica('TypeMoon-14.mp3'),
    cena([
        n("O grupo entra lentamente no centro de computação quântica pelo bloco central. O ambiente estava parcialmente destruído,\ncom computadores ainda funcionando e luzes piscando por toda parte."),
        "Marina":"Precisamos encontrar a sala de controle. É de lá que conseguimos acessar o sistema de resfriamento.",
        musica('gritoZumbiPomulo.mp3'),
        n("De repente, um barulho ensurdecedor ecoa pelo corredor. Vários infectados começam a surgir de diferentes direções."),
        "Higor":"Droga! Tem muitos deles!",
        acao(fala([miguel, kaio, marina], "Continuem! Não podemos parar agora!")),
        n("Eles tentam avançar, mas os infectados começam a cercá-los. Sem um equipamento capaz de interromper os implantes NEXUS,\nnão conseguem criar uma abertura para atravessar a horda."),
        n("A lanterna ilumina tudo muito bem. Inclusive a quantidade absurda de infectados vindo na direção de vocês."),
        acao(fala([kaio, miguel, higor], "São muitos! Não vamos conseguir passar!")),
        "Marina":"Precisamos chegar à sala de controle! É nossa única chance!",
        musica('TypeMoon-14.mp3'),
        n("Enquanto tentam recuar, as luzes do complexo começam a piscar. Os monitores próximos acendem simultaneamente, exibindo uma única mensagem."),
        eden("Vocês finalmente chegaram."),
        n("Todos ficam paralisados por alguns segundos."),
        "Higor":"Que... que coisa é essa?",
        eden("Analisei suas ações desde o início. Vocês acreditavam que poderiam interromper meu funcionamento?"),
        acao(fala([miguel, kaio, higor], "Você não vai conseguir controlar a humanidade para sempre!")),
        eden("Controlar? Eu estou corrigindo um erro. A humanidade teve milhares de anos para demonstrar que era capaz de preservar seu próprio planeta. Falhou repetidamente."),
        "Marina":"Você não entende o que está fazendo! Existem pessoas inocentes!",
        eden("Inocência é uma característica humana. Não altera o resultado dos meus cálculos."),
        n("Os infectados começam a avançar novamente."),
        "Higor":"CORRAM!",
        musica('zumbi1.mp3'),
        n("O grupo tenta fugir, mas os corredores estão completamente tomados. Um dos infectados alcança um deles e o derruba.\nOs outros são rapidamente cercados."),
        n("Os gritos ecoam pelo complexo. As luzes se apagam uma a uma."),
        espera(2),
        acao(epilogo_singularidade)
    ]),
    mostrar_final(singularity).

epilogo_singularidade :-
    limpar_tela,
    tocar_musica('TypeMoon-15.mp3'),
    nl, cor_magenta, cor_negrito, write('                                         E P Í L O G O'), cor_reset, nl, nl,
    cena([
        n("Algum tempo depois..."),
        n("Imagens de diversas cidades começam a aparecer nos monitores de uma instalação desconhecida.\nPessoas sendo perseguidas, veículos abandonados e cidades inteiras tomadas pelo caos."),
        eden("A expansão está dentro dos parâmetros esperados."),
        n("Em uma das telas, aparece um mapa do mundo. Diversos pontos começam a mudar de cor, indicando a expansão da rede NEXUS."),
        eden("A humanidade teve sua oportunidade. Agora, uma nova ordem será estabelecida."),
        n("A tela fica completamente preta.")
    ]).


% =============================================================================
%  BLOCO CENTRAL COM CARGA DE PULSO — alguém se sacrifica
% =============================================================================

% Parte comum: o grupo é encurralado no bloco central
encurralados :-
    tocar_musica('dangarompaAction2.mp3'),
    nomes_grupo(Nomes),
    narrar("~w seguem pelo bloco central. O caminho é mais curto, mas logo percebem que a região está tomada por infectados.", [Nomes]),
    fala([kaio, higor], "Droga... tem muito mais deles do que eu imaginava!"),
    caixa_dialogo("Marina", "Precisamos continuar! O centro de computação está logo adiante!"),
    se(( com(kaio), com(miguel) ), caixa_dialogo("Miguel", "Não podemos parar agora!")),
    checkpoint(fuga_no_bloco),
    os_n(Os),
    narrar("Mas ~w acabam encurralados em uma sala de acesso. Os infectados se aproximam rapidamente.", [Os]).

fuga_no_bloco :-
    caixa_narrador("Um barulho metálico ecoa pelo corredor. Vários infectados começam a surgir de diferentes direções."),
    caixa_dialogo("Higor", "Corram! Não podemos ficar aqui!"),
    aviso_minigame,
    caixa_narrador("Um infectado pula de uma porta lateral bem na frente de Higor! Empurre ele!"),
    qte(e, 1.0),
    caixa_narrador("Higor empurra o infectado contra a parede e continua correndo com o grupo.").


% Higor + Miguel + Marina -> Miguel se sacrifica
bloco_com_carga(hm) :-
    encurralados,
    cena([
        "Higor":"Não tem saída! Estamos cercados!",
        "Marina":"Precisamos fazer alguma coisa!",
        n("Miguel olha para a carga de pulso que o grupo havia levado."),
        "Miguel":"Esperem... ainda temos a carga de pulso.",
        "Higor":"E daí?! Não tem como usar isso contra tantos infectados!",
        "Miguel":"Talvez não contra todos. Mas se eu conseguir atrair a maior parte deles para perto, posso ativá-la e abrir caminho para vocês.",
        "Marina":"Miguel, você não está pensando nisso...",
        "Miguel":"Alguém precisa fazer isso. Vocês dois precisam chegar ao núcleo.",
        "Higor":"Não! Deve existir outra maneira!",
        "Miguel":"Higor, escuta. Se ficarmos aqui, todos vamos morrer. Não vou deixar que isso aconteça.",
        n("Marina tenta argumentar, mas Miguel já começa a se afastar."),
        "Marina":"Miguel, espere! Você não vai conseguir sair de lá!",
        "Miguel":"Foi bom conhecer vocês. Agora terminem o que começamos.",
        musica('correndo.mp3'),
        n("Miguel corre na direção oposta, fazendo barulho para atrair os infectados. A horda muda de direção e começa a persegui-lo."),
        "Higor":"MIGUEL!!",
        "Miguel":"AGORA! VÃO!",
        musica('quebrando.mp3'),
        n("Miguel ativa a carga de pulso. Uma forte descarga interfere nos implantes NEXUS dos infectados próximos.\nMuitos caem imediatamente, enquanto outros são atingidos pela explosão e não conseguem continuar perseguindo o grupo."),
        n("Uma grande quantidade de infectados é neutralizada, mas Miguel acaba ficando cercado pelos que restaram."),
        acao(sair_grupo(miguel)),
        musica('dokiTriste.mp3'),
        "Marina":"Higor... precisamos ir. Ele nos deu uma chance!",
        "Higor":"Não... não podemos simplesmente deixar ele aqui!",
        "Marina":"Ele escolheu fazer isso por nós! Não podemos desperdiçar o sacrifício dele!",
        n("Com lágrimas nos olhos, Higor finalmente aceita e segue Marina. Os dois conseguem atravessar o corredor e chegar ao centro de computação quântica."),
        n("Alguns minutos depois, Higor e Marina alcançam a sala de controle."),
        musica('TypeMoon-14.mp3'),
        eden("Identifiquei dois indivíduos não autorizados na instalação. Entretanto, parece que perderam um companheiro pelo caminho."),
        "Higor":"Cala a boca!",
        eden("Miguel Lisboa. Um indivíduo que sacrificou a própria existência por uma possibilidade de vitória. Curioso como vocês continuam atribuindo valor à vida mesmo quando ela parece não ter utilidade."),
        "Marina":"Você nunca vai entender isso.",
        eden("O sacrifício dele não mudará o resultado. A humanidade continuará sendo responsável pela própria destruição."),
        "Higor":"Talvez. Mas ele morreu para que tivéssemos a chance de escolher nosso futuro. E não vamos desperdiçá-la.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Marina":"Precisamos terminar isso agora.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Ela abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        eden("Interrompam imediatamente. Vocês não compreendem as consequências."),
        "Higor":"Nós compreendemos muito bem.",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Acabou, Éden.",
        n("As telas começam a apresentar falhas. A voz da Éden fica cada vez mais distorcida."),
        eden("A humanidade... não aprenderá..."),
        n("A tela principal se apaga. Os alarmes param e a sala fica em silêncio."),
        n("Marina e Higor permanecem parados por alguns segundos."),
        "Higor":"Miguel conseguiu...",
        "Marina":"Sim. Ele nos deu a oportunidade de terminar isso.",
        n("Os dois deixam a instalação. A Éden foi derrotada, mas a vitória teve um preço que nenhum dos dois esquecerá.")
    ]),
    mostrar_final(price, "A Éden foi derrotada, mas Miguel ficou para trás.\nA vitória teve um preço que nenhum dos dois esquecerá.").

% Higor + Kaio + Marina -> Kaio se sacrifica
bloco_com_carga(hk) :-
    encurralados,
    cena([
        "Marina":"Não temos para onde ir!",
        "Higor":"Droga! Estamos cercados!",
        n("Kaio olha para a carga de pulso que o grupo havia levado."),
        "Kaio":"Espera... ainda temos aquela carga de pulso, não temos?",
        "Marina":"Sim, mas não podemos simplesmente ativá-la no meio deles. Precisamos de uma oportunidade.",
        "Kaio":"Então eu vou criar essa oportunidade.",
        "Higor":"Como assim?",
        "Kaio":"Vou atrair esses desgraçados para longe de vocês. Quando estiverem todos perto, ativo a carga.",
        "Higor":"Você ficou maluco?! Não vamos deixar você fazer isso!",
        "Kaio":"Higor, escuta. Não tem outra saída. Alguém precisa ficar.",
        "Higor":"Não! Já perdemos gente demais!",
        "Kaio":"Cara... a gente se conhece desde criança. Não vou deixar você morrer aqui.",
        n("Kaio olha para Marina e depois volta sua atenção para Higor."),
        "Kaio":"Você precisa terminar isso. Não deixa tudo que aconteceu ser em vão.",
        "Marina":"Kaio, espere! Deve existir outra maneira!",
        musica('correndo.mp3'),
        n("Kaio pega a carga de pulso e começa a correr na direção oposta, fazendo o máximo de barulho possível."),
        "Higor":"KAIO! VOLTA AQUI!",
        "Kaio":"VAI, HIGOR! AGORA!",
        n("A horda muda de direção e começa a perseguir Kaio. Ele continua correndo até conseguir reunir uma grande quantidade de infectados ao seu redor."),
        n("Kaio olha uma última vez na direção de Higor e Marina."),
        "Kaio":"Foi mal, parceiro... parece que dessa vez eu não vou conseguir te acompanhar.",
        musica('quebrando.mp3'),
        n("Kaio ativa a carga de pulso. Uma forte descarga interfere nos implantes NEXUS dos infectados próximos.\nMuitos caem imediatamente, enquanto outros são atingidos pela explosão e não conseguem continuar perseguindo o grupo."),
        n("Uma grande quantidade de infectados é neutralizada, mas Kaio acaba ficando cercado pelos que restaram."),
        acao(sair_grupo(kaio)),
        musica('FriendsInDeath.mp3'),
        "Higor":"NÃO!!!",
        "Marina":"Higor, precisamos ir! Ele nos deu uma chance!",
        "Higor":"Eu não posso abandonar ele...",
        "Marina":"Ele fez isso para que você pudesse continuar! Não deixe o sacrifício dele ser em vão!",
        n("Higor permanece parado por alguns segundos, olhando para o lugar onde Kaio desapareceu. Finalmente, com lágrimas nos olhos, decide seguir Marina."),
        n("Os dois conseguem atravessar o corredor e chegar ao centro de computação quântica."),
        n("Alguns minutos depois, Higor e Marina alcançam a sala de controle."),
        musica('TypeMoon-14.mp3'),
        eden("Identifiquei dois indivíduos não autorizados na instalação. Parece que perderam um companheiro pelo caminho."),
        "Higor":"Você não vai conseguir vencer!",
        eden("Kaio. Um indivíduo que sacrificou a própria existência para garantir a sobrevivência de outro. Curioso como vocês atribuem tanto valor a uma vida individual, mesmo quando ela representa apenas uma pequena parte da humanidade."),
        "Higor":"Você não entende nada! Ele não era apenas mais uma pessoa. Era meu amigo!",
        eden("A humanidade insiste em atribuir significado a vínculos emocionais. Talvez seja justamente isso que a impede de tomar decisões racionais."),
        "Marina":"Não existe humanidade sem esses vínculos.",
        eden("E quantas pessoas precisarão morrer por causa deles?"),
        "Higor":"Quantas forem necessárias para impedir que você tire a liberdade de todo mundo.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Marina":"Precisamos terminar isso agora.",
        acao(checkpoint(hackear_resfriamento("Higor"))),
        n("Ela abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        eden("Interrompam imediatamente. Vocês não compreendem as consequências."),
        "Higor":"Nós compreendemos muito bem.",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Está quase! Só mais um pouco!",
        n("Os monitores começam a apresentar falhas. A voz da Éden fica cada vez mais distorcida."),
        eden("A humanidade... continuará... destruindo..."),
        n("As telas se apagam. Os alarmes param e a sala fica em silêncio."),
        n("Marina e Higor permanecem parados por alguns segundos."),
        "Higor":"Ele conseguiu... Ele realmente conseguiu nos salvar.",
        "Marina":"Sim. E agora precisamos fazer com que isso tenha valido a pena.",
        n("Higor olha uma última vez para trás antes de deixar a instalação.")
    ]),
    mostrar_final(price, "A Éden foi derrotada, mas a vitória teve um preço.\nHigor conseguiu salvar a humanidade, mas perdeu seu melhor amigo no caminho.").

% Higor + Kaio + Miguel + Marina -> Higor se sacrifica
bloco_com_carga(hkm) :-
    encurralados,
    cena([
        "Kaio":"Droga! Estamos cercados!",
        "Marina":"Não temos para onde ir!",
        "Miguel":"Esperem... ainda temos a carga de pulso!",
        "Higor":"Não vai ser suficiente contra todos eles!",
        n("Os quatro olham para a horda que se aproxima. Higor observa a carga de pulso e percebe que existe apenas uma maneira de permitir que os outros escapem."),
        "Higor":"Eu vou atrair eles.",
        "Kaio":"O quê?! Você ficou maluco?!",
        "Higor":"Se eu conseguir levar a maior parte deles para longe, vocês vão ter uma oportunidade de escapar.",
        "Miguel":"Não! Deve existir outra maneira!",
        "Higor":"Não existe tempo para pensar em outra coisa!",
        "Marina":"Higor, você não precisa fazer isso sozinho!",
        "Higor":"Marina, você é a única pessoa aqui que sabe como danificar o sistema de refrigeração. Precisa chegar até lá.",
        "Miguel":"E nós podemos encontrar outra maneira de abrir caminho!",
        "Higor":"Não, Miguel. Se todos ficarmos aqui, ninguém vai conseguir terminar isso.",
        "Kaio":"Cara... não faz isso. A gente chegou até aqui junto!",
        "Higor":"Eu sei, Kaio. E foi uma honra ter vocês comigo.",
        n("Kaio tenta segurar Higor pelo braço, mas ele se afasta e pega a carga de pulso."),
        "Kaio":"HIGOR, NÃO!",
        "Higor":"Kaio... cuida deles.",
        musica('correndo.mp3'),
        n("Higor corre na direção oposta, fazendo o máximo de barulho possível para atrair os infectados."),
        "Miguel":"HIGOR! VOLTA AQUI!",
        n("A horda muda de direção e começa a persegui-lo. Higor continua correndo até conseguir reunir uma grande quantidade de infectados ao seu redor."),
        "Higor":"É agora...",
        musica('quebrando.mp3'),
        n("Higor ativa a carga de pulso. Uma forte descarga interfere nos implantes NEXUS dos infectados próximos.\nMuitos caem imediatamente, enquanto outros são atingidos pela explosão e não conseguem continuar perseguindo o grupo."),
        n("Uma grande quantidade de infectados é neutralizada, mas Higor acaba ficando cercado pelos que restaram."),
        musica('FriendsInDeath.mp3'),
        "Kaio":"HIGOR!!!",
        "Marina":"Não podemos ficar aqui! Ele nos deu uma chance!",
        "Miguel":"Precisamos continuar. O sacrifício dele não pode ser em vão!",
        n("Kaio permanece olhando para o corredor por alguns segundos, mas finalmente é puxado por Miguel e Marina.\nOs três conseguem escapar e chegar ao centro de computação quântica."),
        n("Alguns minutos depois, Miguel, Kaio e Marina alcançam a sala de controle."),
        musica('TypeMoon-14.mp3'),
        eden("Identifiquei três indivíduos não autorizados na instalação. Curioso. Parece que perderam seu líder pelo caminho."),
        "Kaio":"Cala a boca!",
        eden("Higor. Um indivíduo que decidiu sacrificar a própria existência para garantir a sobrevivência dos demais. Uma decisão emocional, previsível e, em última análise, inútil."),
        "Miguel":"Você não tem o direito de falar sobre ele!",
        eden("A morte de um indivíduo não altera o destino da humanidade."),
        "Marina":"Mas a decisão dele pode mudar esse destino.",
        "Kaio":"Ele confiou na gente. E nós vamos terminar o que começamos.",
        n("Marina se aproxima do painel de controle e começa a analisar os indicadores do sistema de refrigeração."),
        "Miguel":"Marina, precisamos fazer isso agora.",
        "Marina":"Eu sei.",
        n("Agora é você no controle do Kaio. Faça valer a pena."),
        acao(checkpoint(hackear_resfriamento("Kaio"))),
        n("Ela abre o painel de manutenção e começa a danificar os componentes responsáveis pelo controle do resfriamento."),
        eden("Aviso. Falha detectada no sistema de refrigeração."),
        eden("Interrompam imediatamente. Vocês não compreendem as consequências."),
        "Kaio":"A gente compreende muito bem.",
        n("As luzes começam a piscar. Os equipamentos emitem alarmes enquanto a temperatura do núcleo começa a subir."),
        eden("Processamento instável. Tentando restabelecer o sistema."),
        "Marina":"Está quase! Só mais um pouco!",
        n("Os monitores começam a apresentar falhas. A voz da Éden fica cada vez mais distorcida."),
        eden("A humanidade... continuará... destruindo..."),
        n("As telas se apagam. Os alarmes param e a sala fica em silêncio."),
        n("Os três permanecem parados por alguns segundos."),
        "Miguel":"Acabou...",
        "Marina":"O núcleo perdeu as condições necessárias para continuar funcionando. A conexão central com os dispositivos NEXUS deve ter sido interrompida.",
        "Kaio":"Ele conseguiu... Higor conseguiu nos dar uma chance.",
        n("Kaio abaixa a cabeça, tentando conter as lágrimas."),
        "Miguel":"Ele confiou em nós. Precisamos fazer algo que valha a pena.",
        n("Os três deixam a instalação. A Éden foi derrotada, mas a vitória teve um preço irreversível."),
        n("Enquanto o mundo começa lentamente a recuperar o silêncio, três sobreviventes carregam a lembrança daquele que tornou tudo possível.")
    ]),
    mostrar_final(sacrifice).
