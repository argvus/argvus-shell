---
title: Widgets
description: Configure widgets opcionais de telemetria.
---

`argvus widget-telemetry` fornece uma superfície Quickshell auxiliar opcional para informações do sistema. Seus blocos atuais são **Sistema**, **CPU/GPU**, **Memória**, **Armazenamento**, **Processos**, **Rede** e **Atalhos**. O bloco de atalhos usa a chave `keys` no ficheiro de estado.

Use **Control Center → Aparência → Widgets de telemetria** para ativar a superfície e ligar ou desligar blocos individuais. Desativar um bloco oculta esse módulo do perfil Quickshell; não desinstala pacotes nem interrompe o restante da sessão. O switch principal controla toda a superfície de telemetria.

A barra de tarefas e o widget de telemetria são superfícies independentes no processo Quickshell gerido por `argvus-shell.service`. Use `argvus-taskbar.service` e `argvus-widget-telemetry.service` para controlar cada superfície.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

## Transparência e blur

Use **Control Center → Aparência → Widget Telemetry** para configurar o controle geral, as sessões de telemetria, Transparência e Blur. Os dois efeitos têm controles de ativação independentes e valores de `0–100%`. Use `+` e `-` em passos de 5% e selecione **\[ Aplicar ]**; os valores só são aplicados após a confirmação e ficam salvos para o tema ativo.
Use `↑/↓` para mover entre as linhas de ativação e valor. Prima `Tab` para **Ações** e ative **\[ Aplicar ]**.

O módulo de temperatura da GPU aparece quando DRM/sysfs expõe uma GPU NVIDIA, AMD ou Intel suportada e o `btop` está instalado. O valor é a maior temperatura válida atribuível a uma das GPUs detectadas; sem sensor exposto, aparece `Indisponível`. Clicar abre os painéis GPU-only do btop no Kitty por `argvus tui-terminal`, usando o perfil `taskbar-monitor`. Prima `q` ou `Esc` para fechar; a aba inferior localizada mostra `Pressione q para fechar`. O btop 1.4.7 suporta até seis caixas de GPU. Métricas NVIDIA exigem suporte a GPU no btop e NVML; AMD exige suporte a GPU e ROCm SMI; Intel exige interfaces sysfs legíveis. Temperaturas de NVIDIA nouveau, AMD e Intel aparecem somente quando há sensor hwmon vinculado ao dispositivo. O ARGVUS não altera permissões nem adiciona helpers privilegiados. O pacote taskbar depende do btop; providers de fabricante continuam opcionais.

```sh
argvus widget-telemetry-toggle status
argvus widget-telemetry-toggle on
argvus widget-telemetry-toggle off
argvus widget-telemetry-toggle blocks status
argvus widget-telemetry-toggle blocks set memory disabled
argvus widget-telemetry-toggle blocks apply
```

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

O serviço é `argvus-widget-telemetry.service` e é gerenciado pelo `argvus-session`. A página atual não possui um botão separado de restauração por bloco: habilite o bloco novamente ou use o gerenciamento de estado suportado pelo provider, em vez de editar a saída Quickshell gerada.


O ícone opcional de agentes de IA em group/right-2 abre argvus-ai menu. A presença do helper é verificada a cada cinco segundos; sem ele ou sem agentes disponíveis, o ícone é ocultado. O Claude é oferecido para instalação quando o mise está presente. Selecioná-lo abre o terminal ARGVUS, instala-o no perfil do utilizador atual se necessário e o inicia com o diretório do binário no PATH do processo. Não há hook de instalação do pacote. Recarregue a barra para carregar a configuração atualizada; cópias do utilizador não são sobrescritas.


O lançador de IA usa nf-md-robot (U+F06A9) com Symbols Nerd Font Mono. O projetor de aparência o preserva em group/right-2, junto dos controles de microfone e áudio.

## Seletor de modo de janelas

O ícone de janelas em `group/right-2`, após o expansor de utilitários, abre um popup GTK com **Janelas em mosaico (padrão)** e **Janelas flutuantes**. A preferência atual aparece marcada. A seleção é aplicada imediatamente; Escape ou clique externo fecha o popup. O ícone reflete o modo efetivo, com estilo de pendência/erro quando a aplicação ainda não terminou. O popup acompanha a posição da barra e o tema atual.

A opção é compartilhada com **Control Center → Desktop e entrada → Hyprland → Janelas → Modo**. O modo flutuante afeta todas as janelas de aplicações, em todos os monitores e workspaces. Voltar ao mosaico preserva as janelas que já eram flutuantes. A seleção persiste entre logins.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Botões de janela e barra de aplicações

O modo flutuante adiciona uma barra de título ARGVUS com **Minimizar**, **Maximizar / Restaurar** e **Fechar** às janelas normais de aplicações. O clique duplo na barra alterna a maximização. A decoração adicional fica oculta em mosaico e ecrã cheia. Aplicações que desenham seus próprios controles podem exibir as duas barras; os controles ARGVUS uniformes são intencionais.

A ARGVUS Dock agrupa aplicações e apresenta os itens afixados no Shell partilhado. Em Floating Windows é sempre apresentada; em Tile Windows só é apresentada quando **Mostrar no Tile Windows** está ativo. Ajuste a posição, a visibilidade e esta opção no Centro de Controlo → Estilo do ambiente de trabalho → Dock. Arraste um ícone para o reordenar: os restantes ícones abrem espaço enquanto arrasta. A ordem dos itens afixados é guardada. As aplicações abertas que não estão afixadas também podem ser reordenadas entre si, mas essa ordem dura apenas a sessão. **Bloquear** no menu da Dock impede a reordenação.

O ícone do modo de janela está oculto por predefinição. Ative-o em Control Center → Appearance → Taskbar → Icons → Optional modules.

A minimização usa o workspace reservado `special:argvus-minimized`. Não use esse workspace manualmente. O processo `argvus windows service` registra identidade, workspace/monitor de origem, geometria, ecrã cheia/maximização e fixação em um registro de runtime separado por instância do compositor, em `$XDG_RUNTIME_DIR/argvus`. Os registros sobrevivem ao reinício do serviço ou reload da configuração, mas não atravessam sessões do compositor. Fechar uma janela remove seu registro. Se um monitor desaparecer, a restauração usa uma saída disponível. Uma barra de recuperação ausente ou com falha impede novas minimizações; falhas de restauração preservam o registro e a barra de recuperação.

A sessão gerencia `argvus-windows.service` e `argvus-window-bar.service`. O segundo aloja o Dock, que em mosaico só é apresentado quando **Mostrar no Tile Windows** está ativo. O plugin hyprbars é distribuído por `argvus-hyprland`, compilado para a ABI do Hyprland 0.57.0 em x86_64; não é compilado no diretório pessoal do utilizador. Recompile o plugin ao atualizar a ABI do compositor.

Comandos: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all` e `minimize|restore|activate|maximize|close ADDRESS`. Os endereços das janelas vêm da listagem. `position top --persist` salva/projeta a preferência sem reiniciar a barra principal. Detalhes de erros vão para o journal; falhas de ações visíveis também exibem uma notificação traduzida.

No modo **Spaced + Floating**, as janelas respeitam os espaços externos e as áreas reservadas pelas duas barras. O cálculo inclui a borda e o título, que fica dentro da mesma borda da janela. Maximizar pelos controles ARGVUS ocupa essa área com margens; restaurar recupera a geometria anterior, inclusive após reiniciar o serviço. Ecrã cheia continua usando o monitor inteiro. Janelas flutuantes podem se sobrepor; os espaços internos do mosaico não separam essas janelas.

A secção de processos é atualizada a cada segundo e apresenta os cinco processos com a maior soma das percentagens de CPU recente e memória residente.

`Super + Backspace` oculta e mostra a barra de tarefas com um fade e, quando a ARGVUS Dock está disponível no modo atual, a Dock. A Dock está sempre disponível em Floating Windows; em Tile Windows só fica disponível quando **Mostrar no Tile Windows** está ativo.

**ARGVUS Dock** · **Super+Alt+D** · Mostrar e focar a Dock

Quando a ARGVUS Dock está disponível, **Super+Alt+D** mostra-a e transfere o foco do teclado. Entrar em Floating Windows volta a mostrar uma Dock que foi ocultada com **Super+Backspace** em Tile. As políticas de visibilidade aplicam-se nos dois modos; Sempre visível reserva espaço nos dois modos. Minimizar e restaurar continuam a ser funcionalidades de Floating Windows.

Passe o cursor sobre um ícone de aplicação para ver o nome. Ao clicar para abrir ou mostrar a aplicação, o ícone salta.

### ARGVUS Dock Settings

Clique com o botão direito no fundo da Dock para abrir as definições. Escolha a extremidade, o alinhamento e o tema. Sempre visível reserva a dimensão normal dos ícones, o espaço interior e a margem exterior. A ampliação utiliza uma área adicional da superfície. A ocultação automática e as políticas de sobreposição reservam zero. Repor as preferências mantém as aplicações afixadas e a sua ordem.

No separador de comportamento, o primeiro item do grupo de visibilidade é **Mostrar no Tile Windows** (`/dock/tile_mode`, desativado por predefinição). A mesma preferência define-se com `argvus config set /dock/tile_mode true`, é aplicada em tempo de execução e é desativada por Repor predefinições e por `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

Numa instalação nova, estas aplicações vêm fixadas na Dock por predefinição:

- ARGVUS Launcher
- ARGVUS Files
- Kitty
- Firefox
- ARGVUS Calculator
- ARGVUS Wallpapers
- ARGVUS Focus
- ARGVUS Weather
- ARGVUS Theme Selector
- ARGVUS Layout Mode
- ARGVUS Disk Usage Analyzer
- ARGVUS System Monitor
- ARGVUS Control Center
- ARGVUS Backup

Uma aplicação fixada que não esteja instalada permanece oculta, mantém o seu lugar e aparece quando for instalada. Estas predefinições aplicam-se a novas instalações e a novos perfis; uma configuração existente da Dock não é alterada.

Os docklets Devices, Clipboard e Lixo ficam ativados por predefinição, por esta ordem, depois das aplicações. O tema predefinido da Dock é o **ARGVUS Dark**, com ampliação e animação de arranque ativadas.

`harbor.json`

```json
{
  "version": 1,
  "id": "user-harbor",
  "name": "Harbor",
  "top": "#486579",
  "bottom": "#172933",
  "border": "#829ca8",
  "indicator": "#e3d094",
  "opacity": 0.92,
  "borderWidth": 1
}
```

#### Animação de abertura

- Animação de salto · `true`
- Altura do salto · `12` px (4–32)
- Duração do salto · `450` ms (150–800)

O raio da ampliação é medido em passos entre centros de ícones vizinhos. O salto aponta para o interior do ecrã e preserva a reserva de espaço.

Escolha **ARGVUS Dark** ou **ARGVUS Light** em Definições da Dock → Aparência. A base contínua fica atrás dos ícones e acompanha a largura da fila durante a ampliação, mantendo os ícones laterais sobre ela. Os ícones permanecem totalmente visíveis em primeiro plano. Os indicadores ficam sobre a base. Sticky usa cantos retos e Spaced usa cantos arredondados.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Um docklet e a janela que abre partilham um único ícone. Quando **Clipboard**, **Devices** ou Projects está ativado como docklet, a janela não acrescenta um segundo ícone ao Dock: o docklet mostra o indicador de janela aberta, e clicar nele ativa a janela ou minimiza-a, se já for a janela em foco. Se a janela não estiver aberta, clicar no docklet abre-a.

O docklet **Lixo** está ativado por predefinição; pode desativá-lo em Definições da Dock → Acessórios da Dock. O ícone indica se o lixo está vazio ou cheio, contando também o lixo de outros discos. É sempre o último item da Dock, à direita ou na parte inferior de uma Dock vertical, independentemente da posição ou da ordem dos docklets, pelo que não tem botão para subir. Um clique abre o lixo no ARGVUS Files ou no gestor de ficheiros predefinido, quando `argvus-files` não está instalado. O clique com o botão direito oferece **Abrir**, **Esvaziar o lixo** (desativado quando está vazio) e **Definições da Dock**. Esvaziar pede sempre confirmação, com **Cancelar** em foco, e elimina os itens permanentemente. Pacotes opcionais: `gvfs` (estado do lixo) e `argvus-files` (abrir o lixo).

No Control Panel, clique com o botão direito no resumo da notificação para copiar o resumo e o corpo para a área de transferência, em linhas separadas. Se não houver corpo, apenas o resumo será copiado. O clique esquerdo continua a expandir ou recolher a notificação.
