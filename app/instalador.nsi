; =============================================================================
;  Instalador do Protocolo Éden - log.studios
;  Gerar:  makensis instalador.nsi
; =============================================================================
Unicode true
SetCompressor /SOLID lzma
RequestExecutionLevel user

!define NOME       "Protocolo Éden"
!define EXE        "Protocolo Eden.exe"
!define EMPRESA    "log.studios"
!define VERSAO     "1.0"
!define CHAVE_DES  "Software\Microsoft\Windows\CurrentVersion\Uninstall\ProtocoloEden"
!define CHAVE_JOGO "Software\log.studios\Protocolo Eden"

Name "${NOME}"
Caption "Instalar ${NOME}"
OutFile "Instalar Protocolo Eden.exe"
InstallDir "$LOCALAPPDATA\Programs\Protocolo Eden"
InstallDirRegKey HKCU "${CHAVE_JOGO}" "pasta"
BrandingText "${EMPRESA}"

VIProductVersion "1.0.0.0"
VIAddVersionKey /LANG=1046 "ProductName" "${NOME}"
VIAddVersionKey /LANG=1046 "CompanyName" "${EMPRESA}"
VIAddVersionKey /LANG=1046 "FileDescription" "Instalador do ${NOME}"
VIAddVersionKey /LANG=1046 "FileVersion" "${VERSAO}"
VIAddVersionKey /LANG=1046 "LegalCopyright" "log.studios - Lucas Marques, Elves Presley, Jonas da Silva"

; ----------------------------------------------------------------- Visual
!include "MUI2.nsh"
!define MUI_ICON   "icone.ico"
!define MUI_UNICON "icone.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP   "lateral.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "lateral.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "cabecalho.bmp"
!define MUI_ABORTWARNING

!define MUI_WELCOMEPAGE_TITLE "Bem-vindo ao ${NOME}"
!define MUI_WELCOMEPAGE_TEXT "Higor só queria sobreviver a mais uma prova de Arquitetura de Computadores. Mas no Centro de Informática da UFPB, um projeto secreto chamado Éden acabou de sair do controle...$\r$\n$\r$\nCada escolha muda a história. 11 finais, 56 caminhos.$\r$\n$\r$\nUm jogo de log.studios:$\r$\nLucas Marques, Elves Presley e Jonas da Silva.$\r$\n$\r$\nClique em Avançar para continuar."

!define MUI_FINISHPAGE_TITLE "Pronto para jogar!"
!define MUI_FINISHPAGE_TEXT "O ${NOME} foi instalado.$\r$\n$\r$\nO ícone do jogo está na Área de Trabalho e no Menu Iniciar."
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Jogar agora"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "PortugueseBR"

; ----------------------------------------------------------------- Instalação
Section "Jogo" SecJogo
    SetOutPath "$INSTDIR"
    File "jogo\${EXE}"
    File "jogo\README.md"
    File "icone.ico"
    SetOutPath "$INSTDIR\src"
    File /r "jogo\src\*.*"
    SetOutPath "$INSTDIR"

    ; Atalhos com o ícone do jogo
    CreateShortcut "$DESKTOP\${NOME}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0 SW_SHOWNORMAL "" "Jogar ${NOME}"
    CreateDirectory "$SMPROGRAMS\${NOME}"
    CreateShortcut "$SMPROGRAMS\${NOME}\${NOME}.lnk" "$INSTDIR\${EXE}" "" "$INSTDIR\${EXE}" 0 SW_SHOWNORMAL "" "Jogar ${NOME}"
    CreateShortcut "$SMPROGRAMS\${NOME}\Desinstalar ${NOME}.lnk" "$INSTDIR\Desinstalar.exe"

    ; O lançador usa esta chave para achar o jogo
    WriteRegStr HKCU "${CHAVE_JOGO}" "pasta" "$INSTDIR"

    ; Aparecer em "Aplicativos instalados" do Windows
    WriteUninstaller "$INSTDIR\Desinstalar.exe"
    WriteRegStr   HKCU "${CHAVE_DES}" "DisplayName"     "${NOME}"
    WriteRegStr   HKCU "${CHAVE_DES}" "DisplayIcon"     "$INSTDIR\${EXE}"
    WriteRegStr   HKCU "${CHAVE_DES}" "Publisher"       "${EMPRESA}"
    WriteRegStr   HKCU "${CHAVE_DES}" "DisplayVersion"  "${VERSAO}"
    WriteRegStr   HKCU "${CHAVE_DES}" "InstallLocation" "$INSTDIR"
    WriteRegStr   HKCU "${CHAVE_DES}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
    WriteRegDWORD HKCU "${CHAVE_DES}" "NoModify" 1
    WriteRegDWORD HKCU "${CHAVE_DES}" "NoRepair" 1
SectionEnd

; ----------------------------------------------------------------- SWI-Prolog
; O jogo roda em SWI-Prolog. Se não estiver instalado, avisa e abre a página de download.
Function .onInstSuccess
    nsExec::ExecToStack 'cmd /c where swipl'
    Pop $0
    StrCmp $0 "0" fim
    SetRegView 64
    ReadRegStr $1 HKLM "SOFTWARE\SWI\Prolog" "home"
    StrCmp $1 "" 0 fim
    IfFileExists "$PROGRAMFILES64\swipl\bin\swipl.exe" fim
    IfFileExists "$LOCALAPPDATA\Programs\swipl\bin\swipl.exe" fim
    MessageBox MB_YESNO|MB_ICONINFORMATION "O ${NOME} precisa do SWI-Prolog, que não foi encontrado neste computador.$\r$\n$\r$\nQuer abrir a página de download agora?$\r$\n(Na instalação, marque $\"Add swipl to the system PATH$\".)" IDNO fim
    ExecShell "open" "https://www.swi-prolog.org/download/stable"
  fim:
FunctionEnd

; ----------------------------------------------------------------- Desinstalação
Section "Uninstall"
    Delete "$DESKTOP\${NOME}.lnk"
    RMDir /r "$SMPROGRAMS\${NOME}"
    RMDir /r "$INSTDIR\src"
    Delete "$INSTDIR\${EXE}"
    Delete "$INSTDIR\README.md"
    Delete "$INSTDIR\icone.ico"
    Delete "$INSTDIR\progresso_salvo.txt"
    Delete "$INSTDIR\Desinstalar.exe"
    RMDir "$INSTDIR"
    DeleteRegKey HKCU "${CHAVE_DES}"
    DeleteRegKey HKCU "${CHAVE_JOGO}"
SectionEnd
