/*
 * Protocolo Éden - lançador para Windows
 * log.studios
 *
 * O que este programa faz:
 *   1. Descobre a pasta onde ele está (a pasta do jogo, com src/main.pro).
 *   2. Procura o SWI-Prolog instalado (PATH, registro do Windows ou pasta padrão).
 *   3. Abre o jogo numa janela própria, maximizada, com o título "Protocolo Éden":
 *      - de preferência no Windows Terminal (cores e caracteres melhores);
 *      - se não tiver, numa janela de console comum.
 *
 * Compilar (no Linux, com mingw):   ver build.sh
 */
#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif
#include <windows.h>
#include <shellapi.h>
#include <wchar.h>

#define TITULO L"Protocolo Éden"

static int existe(const wchar_t *caminho) {
    DWORD a = GetFileAttributesW(caminho);
    return a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY);
}

/* Procura o swipl.exe. Retorna 1 se achou. */
static int achar_swipl(wchar_t *saida, DWORD tam) {
    wchar_t buf[MAX_PATH];

    /* 1) No PATH */
    if (SearchPathW(NULL, L"swipl.exe", NULL, tam, saida, NULL) > 0) return 1;

    /* 2) No registro (o instalador do SWI-Prolog grava a pasta em "home") */
    const wchar_t *chaves[] = { L"SOFTWARE\\SWI\\Prolog", L"SOFTWARE\\WOW6432Node\\SWI\\Prolog" };
    HKEY raizes[] = { HKEY_LOCAL_MACHINE, HKEY_CURRENT_USER };
    for (int r = 0; r < 2; r++) {
        for (int k = 0; k < 2; k++) {
            DWORD n = sizeof(buf);
            if (RegGetValueW(raizes[r], chaves[k], L"home", RRF_RT_REG_SZ, NULL, buf, &n) == ERROR_SUCCESS) {
                swprintf(saida, tam, L"%ls\\bin\\swipl.exe", buf);
                if (existe(saida)) return 1;
            }
        }
    }

    /* 3) Pastas padrão */
    const wchar_t *padroes[] = {
        L"%ProgramFiles%\\swipl\\bin\\swipl.exe",
        L"%ProgramFiles(x86)%\\swipl\\bin\\swipl.exe",
        L"%LOCALAPPDATA%\\Programs\\swipl\\bin\\swipl.exe",
    };
    for (int i = 0; i < 3; i++) {
        if (ExpandEnvironmentStringsW(padroes[i], saida, tam) && existe(saida)) return 1;
    }
    return 0;
}

static int abrir(wchar_t *linha_de_comando, const wchar_t *pasta, int console_novo) {
    STARTUPINFOW si;
    PROCESS_INFORMATION pi;
    ZeroMemory(&si, sizeof(si));
    si.cb = sizeof(si);
    si.dwFlags = STARTF_USESHOWWINDOW;
    si.wShowWindow = SW_SHOWMAXIMIZED;
    si.lpTitle = (LPWSTR)TITULO;
    ZeroMemory(&pi, sizeof(pi));
    if (!CreateProcessW(NULL, linha_de_comando, NULL, NULL, FALSE,
                        console_novo ? CREATE_NEW_CONSOLE : 0,
                        NULL, pasta, &si, &pi))
        return 0;
    CloseHandle(pi.hThread);
    CloseHandle(pi.hProcess);
    return 1;
}

/* Uma pasta é a do jogo se tiver src\main.pro dentro */
static int pasta_do_jogo(const wchar_t *pasta) {
    wchar_t teste[MAX_PATH];
    swprintf(teste, MAX_PATH, L"%ls\\src\\main.pro", pasta);
    return existe(teste);
}

#define CHAVE_REG L"Software\\log.studios\\Protocolo Eden"

/* Lembra onde o jogo está, para o .exe funcionar mesmo copiado para outro lugar */
static void lembrar_pasta(const wchar_t *pasta) {
    HKEY k;
    if (RegCreateKeyExW(HKEY_CURRENT_USER, CHAVE_REG, 0, NULL, 0, KEY_SET_VALUE, NULL, &k, NULL) == ERROR_SUCCESS) {
        RegSetValueExW(k, L"pasta", 0, REG_SZ, (const BYTE *)pasta, (DWORD)((wcslen(pasta) + 1) * sizeof(wchar_t)));
        RegCloseKey(k);
    }
}

/*
 * Procura a pasta do jogo:
 *   1. a pasta do próprio .exe
 *   2. uma subpasta PROTOCOLO-ZERO-main ao lado do .exe
 *   3. a pasta guardada no registro (da última vez que o jogo abriu)
 *   4. lugares comuns: Downloads, Documentos e Área de Trabalho
 */
static int achar_jogo(const wchar_t *pasta_exe, wchar_t *saida) {
    wchar_t buf[MAX_PATH];

    wcscpy(saida, pasta_exe);
    if (pasta_do_jogo(saida)) return 1;

    swprintf(saida, MAX_PATH, L"%ls\\PROTOCOLO-ZERO-main", pasta_exe);
    if (pasta_do_jogo(saida)) return 1;

    DWORD n = sizeof(buf);
    if (RegGetValueW(HKEY_CURRENT_USER, CHAVE_REG, L"pasta", RRF_RT_REG_SZ, NULL, buf, &n) == ERROR_SUCCESS) {
        wcscpy(saida, buf);
        if (pasta_do_jogo(saida)) return 1;
    }

    const wchar_t *comuns[] = {
        L"%USERPROFILE%\\Downloads\\PROTOCOLO-EDEN-jogo\\PROTOCOLO-ZERO-main",
        L"%USERPROFILE%\\Downloads\\PROTOCOLO-ZERO-main",
        L"%USERPROFILE%\\Documents\\PROTOCOLO-EDEN-jogo\\PROTOCOLO-ZERO-main",
        L"%USERPROFILE%\\Documents\\PROTOCOLO-ZERO-main",
        L"%USERPROFILE%\\Desktop\\PROTOCOLO-EDEN-jogo\\PROTOCOLO-ZERO-main",
        L"%USERPROFILE%\\Desktop\\PROTOCOLO-ZERO-main",
        L"%USERPROFILE%\\OneDrive\\Desktop\\PROTOCOLO-ZERO-main",
        L"%USERPROFILE%\\OneDrive\\Documentos\\PROTOCOLO-ZERO-main",
    };
    for (int i = 0; i < (int)(sizeof(comuns) / sizeof(comuns[0])); i++) {
        if (ExpandEnvironmentStringsW(comuns[i], saida, MAX_PATH) && pasta_do_jogo(saida)) return 1;
    }
    return 0;
}

int WINAPI wWinMain(HINSTANCE inst, HINSTANCE prev, PWSTR args, int show) {
    (void)inst; (void)prev; (void)args; (void)show;
    wchar_t pasta[MAX_PATH], main_pro[MAX_PATH], swipl[MAX_PATH], wt[MAX_PATH];
    wchar_t cmd[4 * MAX_PATH];

    /* Pasta onde este .exe está */
    wchar_t pasta_exe[MAX_PATH];
    GetModuleFileNameW(NULL, pasta_exe, MAX_PATH);
    wchar_t *barra = wcsrchr(pasta_exe, L'\\');
    if (barra) *barra = L'\0';

    /* Pasta do jogo (pode ser outra, se o .exe foi copiado para a Área de Trabalho) */
    (void)main_pro;
    if (!achar_jogo(pasta_exe, pasta)) {
        MessageBoxW(NULL,
            L"Não encontrei a pasta do jogo (com src\\main.pro).\n\n"
            L"Abra uma vez o Protocolo Eden.exe que está dentro da pasta do jogo.\n"
            L"Depois disso, uma cópia dele em qualquer lugar (como a Área de Trabalho) também funciona.",
            TITULO, MB_ICONERROR);
        return 1;
    }
    lembrar_pasta(pasta);

    if (!achar_swipl(swipl, MAX_PATH)) {
        int r = MessageBoxW(NULL,
            L"Para jogar o Protocolo Éden é preciso ter o SWI-Prolog instalado.\n\n"
            L"Quer abrir a página de download agora?\n"
            L"(Na instalação, marque \"Add swipl to the system PATH\".)",
            TITULO, MB_ICONINFORMATION | MB_YESNO);
        if (r == IDYES)
            ShellExecuteW(NULL, L"open", L"https://www.swi-prolog.org/download/stable", NULL, NULL, SW_SHOWNORMAL);
        return 1;
    }

    /* 1ª opção: Windows Terminal, maximizado, com título fixo */
    if (SearchPathW(NULL, L"wt.exe", NULL, MAX_PATH, wt, NULL) > 0) {
        swprintf(cmd, 4 * MAX_PATH,
            L"\"%ls\" -M new-tab --title \"%ls\" --suppressApplicationTitle -d \"%ls\" \"%ls\" -g iniciar src/main.pro",
            wt, TITULO, pasta, swipl);
        if (abrir(cmd, pasta, 0)) return 0;
    }

    /* 2ª opção: console comum do Windows */
    swprintf(cmd, 4 * MAX_PATH, L"\"%ls\" -g iniciar src/main.pro", swipl);
    if (abrir(cmd, pasta, 1)) return 0;

    MessageBoxW(NULL, L"Não consegui abrir o jogo.", TITULO, MB_ICONERROR);
    return 1;
}
