:- encoding(utf8).

% Código feito por IA simplesmente para tocar a música em segundo plano. Estudamos um pouco do código mas achamos um pouco complexo
% Vamos estudar esse predicado depois
:- dynamic musica_atual_pid/1.

% [CORREÇÃO] tocar_musica/1 agora NUNCA falha.
% Antes, se o arquivo não existisse ou o PC não fosse Windows, a música falhava
% e levava a cena inteira junto (o jogo voltava pro menu do nada).
% Agora: tenta tocar; se der qualquer erro, o jogo segue em silêncio.
tocar_musica(NomeArquivo) :-
    catch(tocar_musica_windows(NomeArquivo), _, true), !.
tocar_musica(_).

tocar_musica_windows(NomeArquivo) :-
    parar_musica,
    source_file(iniciar, ArquivoMain),
    file_directory_name(ArquivoMain, PastaSrc),
    atomic_list_concat([PastaSrc, '/audio/', NomeArquivo], CaminhoBruto),
    absolute_file_name(CaminhoBruto, CaminhoAbsoluto),
    exists_file(CaminhoAbsoluto),
    prolog_to_os_filename(CaminhoAbsoluto, CaminhoWindows),

    % Adicionado WindowsBase e Dispatcher::Run() para processar o evento MediaEnded
    format(atom(ComandoPS),
        'Add-Type -AssemblyName PresentationCore, WindowsBase; $p = New-Object System.Windows.Media.MediaPlayer; $p.Open([uri]~c~w~c); $p.add_MediaEnded({ $p.Position = [TimeSpan]::Zero; $p.Play() }); $p.Play(); [System.Windows.Threading.Dispatcher]::Run()',
        [34, CaminhoWindows, 34]),

    % [CORREÇÃO] window(false) faz o PowerShell rodar sem janela nenhuma.
    % Antes ele usava '-WindowStyle Hidden' e compartilhava a janela do jogo:
    % ao se esconder, minimizava o jogo junto a cada som tocado.
    process_create(
        path(powershell),
        ['-NoProfile', '-NonInteractive', '-Command', ComandoPS],
        [stdin(null), stdout(null), stderr(null), process(PID), window(false)]
    ),
    assertz(musica_atual_pid(PID)), !.

parar_musica :-
    (   retract(musica_atual_pid(PID))
    ->  catch(process_kill(PID), _, true)
    ;   true
    ).
