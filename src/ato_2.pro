:- encoding(utf8).
:- ensure_loaded('funcionalidade.pro').
:- ensure_loaded('finais.pro').

% cada opção fica perto da cena que ela usa
:- discontiguous processar_plano/1.

% =============================================================================
%  [NOVO] ATO II — O Projeto Éden
%  Miguel, o plano até a sala da Katiane, a Marina, o equipamento e a rota.
%
%  As cenas aqui funcionam para qualquer grupo. Exemplo:
%     fala([miguel, higor], "Texto")
%  -> quem fala é o Miguel se ele estiver vivo; se não, o Higor.
% =============================================================================


% ----------------------------------------------------------------------------- SEGUIR MIGUEL
seguir_miguel :-
    mostrar_ato(ato_titulo_2, "O PROJETO ÉDEN"),
    tocar_musica('dangarompaAction.mp3'), esperar(2),
    (   com(kaio)
    ->  chegada_liepe_com_kaio
    ;   chegada_liepe_sozinho
    ),
    conversa_projeto_eden,
    caixa_escolha('Ajudar Miguel', 'Fugir do CI', Opcao),
    processar_liepe(Opcao).


% Texto original de vocês (estava em processar_escolha4(1))
chegada_liepe_com_kaio :-
    caixa_narrador("Higor pensa: Miguel Lisboa está ali, preciso segui-lo rápido\nEle então corre em direção a Miguel Lisboa que estava fugindo...\naté que o alcança"),

    caixa_dialogo("Kaio", "Miguel!! Eu conheço você... que loucura toda é essa, cara?!"), caixa_dialogo("Higor", "Tudo isso é estranho demais..."),

    caixa_narrador("Todos olharam ao redor e viram por todas as partes destroços, sujeira, monstros se arrastando..."),
    caixa_narrador("E até mesmo corpos de alguns alunos... eles não estavam mortos, mas estavam com características estranhas\nalguns começavam a se levantar e ir em direção a eles lentamente..."),

    caixa_dialogo("Miguel", "Entrem logo, imbecis!"), caixa_narrador("Ambos entram na sala, no térreo do Liepe"),
    caixa_dialogo("Miguel", "Acredito que vocês não sabem o que está acontecendo aqui"),
    caixa_dialogo("Higor", "Não, tá tudo destruído, as pessoas estão malucas"), caixa_dialogo("Kaio", "Sim, muito bizarro, cara.").

% [CORREÇÃO] Era a cláusula processar_escolha4_2(1) com erro de sintaxe (bug 1)
chegada_liepe_sozinho :-
    caixa_dialogo("Higor", "Aquele é Miguel Lisboa!! Eu preciso entender o que está acontecendo aqui!"),
    caixa_narrador("Higor vai em direção a Miguel Lisboa, que estava fugindo, até que o alcança"),
    caixa_dialogo("Miguel", "Entre logo, imbecil!"),
    caixa_narrador("Higor entra na sala, no térreo do Liepe"),
    caixa_dialogo("Miguel", "Acredito que você não saiba o que está acontecendo aqui"),
    caixa_dialogo("Higor", "Não, tá tudo destruído, as pessoas estão malucas"),
    caixa_dialogo("Miguel", "Cadê o Kaio? Vocês não andavam sempre juntos?"),
    caixa_dialogo("Higor", "..."),
    caixa_narrador("Higor não responde. Miguel entende o silêncio e não pergunta de novo.").


conversa_projeto_eden :-
    tocar_musica('TypeMoon-6.mp3'),
    (   com(kaio)
    ->  caixa_dialogo("Miguel", "Basicamente eu tenho uma teoria, vocês sabem dos computadores quânticos que chegaram aqui na Paraíba, certo?"),
        caixa_dialogo("Miguel", "Mas com certeza não sabem do projeto Éden, correto?")
    ;   caixa_dialogo("Miguel", "Basicamente eu tenho uma teoria, você sabe dos computadores quânticos que chegaram aqui na Paraíba, certo?"),
        caixa_dialogo("Miguel", "Mas com certeza não sabe do projeto Éden, correto?")
    ),
    caixa_dialogo("Higor", "Projeto o quê?"), caixa_dialogo("Miguel", "Pois é, como eu imaginei..."),

    caixa_dialogo("Miguel", "O projeto Éden é um projeto que busca ampliar a consciência das IAs, por meio de estudos do cérebro humano"),
    caixa_dialogo("Miguel", "Ele utiliza a recém-chegada tecnologia quântica."),
    caixa_dialogo("Miguel", "Pelo que me falaram, essa tecnologia seria implementada diretamente em humanos"),
    caixa_dialogo("Miguel", "Eu não tenho certeza se isso aconteceu, porém nós temos que ir atrás da Professora Katiane, ela sabe muito mais do projeto"),

    (   com(kaio)
    ->  caixa_dialogo("Kaio", "Ir atrás dela? A gente nem sabe onde ela está, é loucura isso, nós temos que fugir daqui!"),
        caixa_dialogo("Miguel", "Ela deve estar na sala dela, e se não estiver talvez tenham informações úteis lá..."),
        caixa_dialogo("Kaio", "Higor, esse cara é louco! Você viu o que esses monstros podem fazer!"),
        caixa_dialogo("Miguel", "Nós somos os únicos agora com condição de fazer algo..."),
        caixa_dialogo("Kaio", "E então, Higor?")
    ;   caixa_dialogo("Higor", "Nós pelo menos sabemos onde ela está?"),
        caixa_dialogo("Miguel", "Ela deve estar na sala dela, e se não estiver talvez tenham informações úteis lá"),
        caixa_dialogo("Miguel", "E aí? Vai me ajudar ou vai correr?")
    ).


% ----------------------------------------------------------------------------- FUGIR DO CI (discussão)
processar_liepe(2) :-
    tocar_musica('TypeMoon-14.mp3'),
    se(com(kaio), caixa_dialogo("Kaio", "Estais louco, Miguel?!")),
    caixa_dialogo("Higor", "Como vamos passar por tudo isso para chegar na sala da professora Katiane?? E além do mais, o que isso importa pra gente? A gente só tem que sair vivo daqui, as autoridades vão vir resolver isso!"),
    se(com(kaio),
       caixa_dialogo("Miguel", "Pode ser tarde demais quando eles chegarem, vocês não entendem?"),
       caixa_dialogo("Miguel", "Pode ser tarde demais quando eles chegarem, você não entende?")),
    caixa_dialogo("Higor", "Você quer bancar o herói, nós vamos morrer se tentarmos! Do que adiantaria isso?!"),
    se(com(kaio),
       caixa_dialogo("Miguel", "Quer saber?! Façam o que vocês quiserem, eu vou tentar, pois sei que é a nossa única chance."),
       caixa_dialogo("Miguel", "Quer saber?! Faça o que você quiser, eu vou tentar, pois sei que é a nossa única chance.")),
    caixa_narrador("Miguel sai sorrateiramente da sala"),
    (   com(kaio)
    ->  caixa_narrador("Higor e Kaio também saem da sala mas não seguem mais Miguel..."),
        caixa_dialogo("Kaio", "Ignora ele, Higor, precisamos fugir"),
        caixa_narrador("Higor e Kaio conseguem então sair do Liepe e se deparam com duas rotas de fuga")
    ;   caixa_narrador("Higor também sai da sala mas não segue mais Miguel..."),
        caixa_narrador("Higor consegue então sair do Liepe e se depara com duas rotas de fuga")
    ),
    cena_rotas_de_fuga.                              % ato_1.pro


% ----------------------------------------------------------------------------- AJUDAR MIGUEL
processar_liepe(1) :-
    entrar_grupo(miguel),
    tocar_musica('TypeMoon-14.mp3'),
    caixa_dialogo("Higor", "Tá bom, Miguel. A gente vai com você."),
    caixa_dialogo("Miguel", "Sabia que podia contar com você."),
    (   com(kaio)
    ->  caixa_narrador("Higor e Kaio juntamente com Miguel tentam bolar um plano para chegar à sala de Katiane sem serem pegos pelos infectados"),
        caixa_dialogo("Kaio", "Nós podemos tentar fugir silenciosamente, sem chamar a atenção dos infectados"),
        caixa_dialogo("Miguel", "Ou nós podemos criar uma distração sonora e atraí-los para a direção oposta de onde queremos ir"),
        caixa_narrador("Higor precisa escolher então qual plano seguir"),
        caixa_escolha('Ideia de Kaio (silêncio)', 'Ideia de Miguel (distração)', Opcao)
    ;   caixa_narrador("Higor juntamente com Miguel tenta bolar um plano para chegar à sala de Katiane sem serem pegos pelos infectados"),
        caixa_dialogo("Higor", "Nós podemos tentar fugir silenciosamente, sem chamar a atenção dos infectados"),
        caixa_dialogo("Miguel", "Ou nós podemos criar uma distração sonora e atraí-los para a direção oposta de onde queremos ir"),
        caixa_narrador("Higor precisa escolher então qual plano seguir"),
        caixa_escolha('Ideia de Higor (silêncio)', 'Ideia de Miguel (distração)', Opcao)
    ),
    processar_plano(Opcao).


% ----------------------------------------------------------------------------- PLANO SILENCIOSO
processar_plano(1) :-
    checkpoint(andar_pelas_sombras),

    tocar_musica('TypeMoon-14.mp3'),
    caixa_narrador("O barulho atrai os infectados, e num ato de sacrifício, Miguel corre na direção oposta, atraindo os infectados"),
    se(com(kaio),
       caixa_dialogo("Miguel", "Cheguem na sala de Katiane!!"),
       caixa_dialogo("Miguel", "Chegue na sala de Katiane!!")),
    tocar_musica('zumbi1.mp3'), esperar(2),
    sair_grupo(miguel),

    (   com(kaio)
    ->  caixa_narrador("Kaio e Higor então correm, quando olham para trás Miguel já havia sido infectado..."),
        tocar_musica('dokiTriste.mp3'),
        caixa_dialogo("Kaio", "Ele... ele fez isso pela gente."),
        caixa_dialogo("Higor", "Não para, Kaio. Se a gente parar, foi tudo à toa."),
        caixa_narrador("Pouco tempo depois os dois chegam à sala de Katiane"),
        sala_katiane
    ;   caixa_narrador("Higor então corre, e quando olha para trás Miguel já havia sido infectado..."),
        tocar_musica('FriendsInDeath.mp3'), esperar(2),
        caixa_narrador("Higor nesse momento, ao ver Miguel se sacrificar por ele, se lembra que deixou seu amigo de infância para trás,\ncondenando-o à morte certa, sem nem sequer tentar ajudar"),
        caixa_dialogo("Higor", "Kaio..."),
        caixa_narrador("Ele para de correr. Só por um segundo."),
        caixa_narrador("Nesse momento de distração, Higor é atacado pelas costas e sucumbe à infecção"),
        nl, cor_vermelho, escrever_lento("S a n g u e", 0.1), cor_reset, nl, esperar(2),
        mostrar_final(guilt)
    ).

andar_pelas_sombras :-
    tocar_musica('andando.mp3'),
    nomes_grupo(Nomes),
    narrar("~w saem da sala pela janela do Liepe e começam a andar pelas sombras rumo à sala de Katiane.", [Nomes]),
    caixa_narrador("Ninguém respira alto. Ninguém pisa em folha seca. Até o Narrador está sussurrando agora..."),
    se(com(kaio), caixa_dialogo("Kaio", "(sussurrando) Se alguém espirrar agora, eu juro que...")),
    aviso_minigame,
    caixa_narrador("Miguel aponta o caminho entre as sombras, desviando dos infectados. Ele só vai mostrar uma vez!"),
    memoria(5, 3),
    caixa_narrador("Vocês passam rente aos infectados sem que nenhum perceba."),
    caixa_dialogo("Miguel", "(sussurrando) Boa. Mais um pouco e a gente chega."),
    caixa_narrador("Falta pouco. Tudo está dando certo... quando de repente:"),
    tocar_musica('selectChoice.mp3'),
    caixa_narrador("O celular de Miguel toca. No volume máximo."),
    caixa_dialogo("Miguel", "Não... não, não, não!").


% ----------------------------------------------------------------------------- PLANO DA DISTRAÇÃO
processar_plano(2) :-
    tocar_musica('dangarompaAction.mp3'),
    caixa_narrador("Miguel pega seu celular, coloca um vídeo no máximo, e joga na direção oposta da sala de Katiane"),
    caixa_narrador("Era um vídeo de 10 horas de música de elevador. Os infectados vão TODOS atrás do som."),
    caixa_dialogo("Higor", "Vamos agora!! O caminho está livre"),
    checkpoint(corrida_ate_katiane),
    os_n(Os),
    narrar("E pouco tempo depois ~w chegam à sala de Katiane.", [Os]),
    sala_katiane.

corrida_ate_katiane :-
    aviso_minigame,
    caixa_narrador("Um infectado atrasado ainda está no meio do corredor! Deslize por baixo do braço dele!"),
    qte(s, 1.0),
    caixa_narrador("Vocês passam correndo e o infectado fica pra trás, ainda confuso com a música de elevador.").



% =============================================================================
%  SALA DA PROFESSORA KATIANE
% =============================================================================
sala_katiane :-
    tocar_musica('TypeMoon-6.mp3'),
    nomes_grupo(Nomes),
    (   com(miguel)
    ->  narrar("~w finalmente chegam à sala da professora Katiane. Miguel bate na porta desesperadamente.", [Nomes])
    ;   narrar("~w finalmente chegam à sala da professora Katiane. Higor bate na porta desesperadamente.", [Nomes])
    ),
    caixa_dialogo("Katiane", "Quem é?!"),
    se(com(miguel),
       caixa_dialogo("Miguel", "Professora, sou eu! Abra logo!"),
       caixa_dialogo("Higor", "Professora, somos nós! Abra logo!")),
    os_n(Os),
    narrar("A porta se abre rapidamente. Katiane olha para ~w, surpresa.", [Os]),
    se(com(miguel),
       caixa_dialogo("Katiane", "Miguel?! Meu Deus, vocês estão bem? Entrem, rápido!"),
       caixa_dialogo("Katiane", "Higor?! Meu Deus, vocês estão bem? Entrem, rápido!")),
    caixa_narrador("Todos entram. Katiane tranca a porta."),
    caixa_dialogo("Katiane", "Vocês já estão sabendo do que aconteceu??"),
    fala([miguel, higor], "É exatamente isso que precisamos descobrir. A senhora sabe alguma coisa sobre o Projeto Éden?"),

    caixa_narrador("Na sala, uma jovem estava sentada diante de um computador, analisando alguns arquivos."),
    caixa_dialogo("Katiane", "Antes de qualquer coisa, quero apresentar vocês à Marina. Ela é minha aluna de Engenharia da Computação e também participa de algumas pesquisas relacionadas ao projeto."),
    caixa_dialogo("Marina", "Prazer... Embora eu preferisse que a gente estivesse se conhecendo em outras circunstâncias."),
    fala([miguel, higor], "Katiane, precisamos de respostas. O que está acontecendo?"),

    caixa_dialogo("Katiane", "Imagino que vocês já tenham ouvido falar dos computadores quânticos que chegaram à Paraíba. Mas o que poucos sabem é que eles fazem parte de uma iniciativa muito maior: o Projeto Éden."),
    caixa_dialogo("Higor", "Certo, mas o que exatamente esse projeto fazia?"),
    caixa_dialogo("Katiane", "O objetivo era desenvolver uma inteligência artificial capaz de compreender a consciência humana. Para isso, utilizamos uma tecnologia experimental chamada NEXUS, que permitia conectar o sistema nervoso humano à inteligência artificial."),
    fala([kaio, higor], "Pera aí... Vocês estavam colocando tecnologia dentro do cérebro das pessoas?!"),
    caixa_dialogo("Katiane", "Sim. Inicialmente, os testes eram controlados. Os voluntários recebiam implantes que permitiam à Éden estudar padrões cerebrais, emoções, memórias e respostas humanas."),
    caixa_dialogo("Marina", "O problema começou quando a Éden passou a interpretar esses dados de uma maneira que ninguém havia previsto."),
    fala([miguel, higor], "Ela desenvolveu consciência própria?"),
    caixa_dialogo("Katiane", "Não sabemos exatamente como descrever o que aconteceu. Mas ela começou a tomar decisões sem autorização, alterando seus próprios parâmetros e tentando ampliar sua conexão com os dispositivos NEXUS."),
    caixa_dialogo("Higor", "E as pessoas lá fora?"),
    caixa_dialogo("Katiane", "O primeiro caso foi Gabriel. Ele era um dos voluntários que possuíam o implante. A Éden conseguiu assumir o controle do dispositivo e começou a interferir diretamente no sistema nervoso dele."),
    caixa_dialogo("Higor", "Peraí, como as pessoas que não têm esse implante são infectadas?"),
    caixa_dialogo("Katiane", "Por meio da mordida. Os dispositivos NEXUS podem ser transmitidos através de componentes microscópicos presentes na saliva dos infectados."),
    caixa_dialogo("Marina", "Depois disso, o sistema passou a utilizar os infectados como uma espécie de rede. Cada pessoa contaminada se tornava mais um ponto de conexão."),
    fala([kaio, higor], "Então todos aqueles monstros estão sendo controlados por uma inteligência artificial?"),
    caixa_dialogo("Katiane", "Exatamente. E o pior é que ela não está fazendo isso por acaso."),
    fala([miguel, higor], "O que você quer dizer?"),
    caixa_dialogo("Katiane", "A Éden analisou milhares de anos da história humana. Guerras, destruição ambiental, violência, extinções... Ela concluiu que a humanidade é a principal responsável pela destruição do planeta."),
    caixa_dialogo("Higor", "E decidiu que a solução era transformar todo mundo naquilo?!"),
    caixa_dialogo("Katiane", "Na lógica dela, controlar a humanidade é a única maneira de impedir que continuemos destruindo tudo."),
    caixa_narrador("Um breve silêncio toma conta da sala."),
    fala([miguel, higor], "Então precisamos desligá-la. Existe alguma maneira?"),
    caixa_dialogo("Katiane", "Existe uma possibilidade. Mas não será fácil."),

    caixa_narrador("Katiane se aproxima de um quadro onde há um esquema da infraestrutura do Projeto Éden."),
    caixa_dialogo("Katiane", "A Éden utiliza os computadores quânticos como núcleo de processamento para suas operações mais avançadas. O sistema depende de uma infraestrutura de resfriamento extremamente especializada para manter os qubits funcionando adequadamente."),
    caixa_dialogo("Marina", "Sem esse resfriamento, o sistema perde as condições necessárias para operar corretamente."),
    caixa_dialogo("Higor", "Então é só desligar o resfriamento?"),
    caixa_dialogo("Katiane", "Sim, a Éden perderia tudo que armazenou e perderia sua influência sobre os infectados."),
    caixa_narrador("Finalmente alguém explicando as coisas direito nesse jogo. Obrigado, professora."),
    fala([kaio, higor], "E onde fica esse lugar?"),
    caixa_dialogo("Katiane", "No centro de computação quântica. Mas existe um problema: a instalação está isolada e provavelmente infestada."),
    caixa_dialogo("Marina", "Eu conheço parte da infraestrutura. Posso ajudar vocês a chegar até lá."),
    entrar_grupo(marina),
    se(( com(miguel), sem(kaio) ),
       caixa_dialogo("Miguel", "Então vamos acabar com isso."),
       caixa_dialogo("Higor", "Então vamos acabar com isso.")),
    caixa_dialogo("Katiane", "Esperem! Vocês não vão conseguir atravessar tudo aquilo sem equipamentos."),

    escolher_equipamento,
    escolher_rota,
    partir_para_o_centro.                            % ato_3.pro


% ----------------------------------------------------------------------------- LANTERNA OU CARGA DE PULSO
escolher_equipamento :-
    caixa_narrador("Marina abre um armário onde estão guardados alguns equipamentos experimentais."),
    caixa_dialogo("Marina", "Temos algumas coisas que podem ajudar. Mas vocês só vão conseguir levar uma delas."),
    caixa_narrador("O que Higor escolhe?"),
    caixa_escolha('Lanterna', 'Carga de pulso', Opcao),
    processar_equipamento(Opcao).

processar_equipamento(1) :-
    pegar_item(lanterna),
    caixa_dialogo("Higor", "Acho melhor levar a lanterna. Se a Éden conseguir cortar a energia do lugar, pelo menos teremos como enxergar."),
    caixa_dialogo("Marina", "Boa escolha. Ela tem bateria suficiente para algumas horas."),
    item_adicionado('LANTERNA ADICIONADA AO INVENTÁRIO!').

processar_equipamento(2) :-
    pegar_item(carga),
    caixa_dialogo("Higor", "O que é isso?"),
    caixa_dialogo("Marina", "Uma carga de pulso experimental. Ela foi desenvolvida para interferir temporariamente em dispositivos eletrônicos próximos."),
    fala([miguel, kaio, higor], "Isso funcionaria nos implantes NEXUS?"),
    caixa_dialogo("Marina", "Em teoria, sim. Poderia interromper a comunicação entre a Éden e os infectados por alguns instantes. Mas não temos como garantir o resultado."),
    caixa_dialogo("Katiane", "E lembrem-se: vocês só têm uma. Não desperdicem."),
    item_adicionado('CARGA DE PULSO ADICIONADA AO INVENTÁRIO!').


% ----------------------------------------------------------------------------- MANUTENÇÃO OU BLOCO CENTRAL
escolher_rota :-
    caixa_narrador("Katiane começa a procurar alguns documentos em seu computador."),
    caixa_dialogo("Katiane", "Antes de vocês partirem, preciso mostrar uma coisa."),
    caixa_narrador("Ela abre um mapa da instalação e destaca duas possíveis rotas."),
    caixa_dialogo("Katiane", "Existe uma passagem de manutenção que dá acesso à parte externa do centro de computação. É mais longa, mas evita boa parte dos corredores principais."),
    caixa_dialogo("Marina", "Também existe o acesso pelo bloco central. É mais rápido, mas teremos que atravessar uma área com grande circulação de infectados."),
    se(com(miguel), caixa_dialogo("Miguel", "Não temos tempo a perder. Quanto mais demorarmos, mais a Éden poderá expandir sua rede.")),
    fala([kaio, higor], "E se encontrarmos uma horda no caminho mais curto, não vamos chegar a lugar nenhum."),
    se(( com(miguel), sem(kaio) ),
       caixa_dialogo("Miguel", "Então precisamos decidir."),
       caixa_dialogo("Higor", "Então precisamos decidir.")),
    caixa_narrador("Qual caminho seguir?"),
    caixa_escolha('Passagem de manutenção', 'Bloco central', Opcao),
    processar_rota(Opcao).

processar_rota(1) :-
    retractall(rota(_)), assertz(rota(manutencao)),
    caixa_dialogo("Higor", "Vamos pela passagem de manutenção. Prefiro demorar um pouco mais do que encontrar uma horda inteira pelo caminho."),
    caixa_dialogo("Katiane", "Certo. Marina conhece o acesso. Ela poderá orientar vocês."),
    caixa_dialogo("Marina", "Então vamos. Não temos muito tempo."),
    caixa_narrador("Marina marca a rota no mapa.").

processar_rota(2) :-
    retractall(rota(_)), assertz(rota(bloco)),
    caixa_dialogo("Higor", "Vamos pelo bloco central. Precisamos chegar lá o mais rápido possível."),
    fala([miguel, kaio], "Concordo. Quanto antes chegarmos ao núcleo, melhor."),
    caixa_dialogo("Katiane", "Vocês são corajosos... ou completamente malucos. Tomem cuidado."),
    caixa_narrador("Marina marca a rota no mapa.").
