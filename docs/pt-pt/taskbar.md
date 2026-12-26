---
title: Barra de tarefas
description: Use a taskbar Quickshell do ARGVUS.
---

Passe o ponteiro sobre os elementos da barra para ver os detalhes numa bolha que se expande. Os espaços de trabalho e projetos mostram nomes e janelas. O leitor ativo mostra os dados da faixa. A data mostra os eventos de hoje quando existirem e a hora mostra os próximos alarmes e o temporizador do ARGVUS Clock. Os cliques mantêm as ações originais.

A barra de tarefas e o widget de telemetria são superfícies independentes no processo Quickshell gerido por `argvus-shell.service`. Use `argvus-taskbar.service` e `argvus-widget-telemetry.service` para controlar cada superfície.

Ela comunica workspaces, janela em foco, acesso ao relógio e calendário, rede, Bluetooth, áudio/mídia, notificações, armazenamento, gravação, manter acordado e ações de energia/sessão. Os módulos exatos podem depender dos providers instalados e do hardware.

O ícone mais à esquerda abre o `argvus launcher`. Ele vem desativado por padrão. Quando ativado, acompanha o tema ativo: o build do tema o renderiza na cor de destaque do tema (`taskbar/menu.svg`, a partir do template `taskbar-menu` deste pacote), enquanto os temas embutidos ARGVUS Dark/ARGVUS Light usam `menu-default-dark.svg`/`menu-default-light.svg` (ambos fornecidos pelo `argvus-branding`). Use **Control Center → Aparência → Taskbar → Ícones → Launcher** para ativar/desativar ou escolher um ícone customizado, que tem prioridade sobre o ícone do tema.

A taskbar não é o Control Panel. A barra comunica o estado persistente do desktop e status; o Control Panel é uma superfície expansível de ações rápidas. Popups de calendário e dispositivos removíveis são superfícies complementares, não taskbars separadas.

Clicar em **Memória** ou **CPU** abre o `btop` dentro do painel temático ARGVUS, com cabeçalho `ARGVUS` e rodapé `Esc Fechar`. A aba inferior do Kitty mostra a dica localizada `Pressione q para fechar`. Prima `q` ou `Esc` para fechar. O módulo de temperatura da CPU abre o painel ao vivo `argvus sensors`, agrupado por chip. O módulo de temperatura da GPU aparece quando há uma GPU suportada e `btop`; mostra a maior temperatura atribuível a uma GPU ou `Indisponível`, e o clique abre os painéis GPU-only do btop na mesma moldura temática. O btop suporta até seis caixas de GPU. Métricas NVIDIA exigem suporte a GPU e NVML; AMD exige ROCm SMI; Intel exige interfaces sysfs legíveis. A temperatura da GPU só aparece quando o sistema fornece uma leitura vinculada ao dispositivo; o btop 1.4.7 não fornece temperatura Intel. Quando o btop não consegue renderizar uma caixa de GPU por falta de suporte ou provider, o painel ARGVUS informa que as métricas estão indisponíveis. O ARGVUS não altera permissões do sistema.

**Títulos das janelas dos monitores**

- `ARGVUS Memory Monitor`
- `ARGVUS Processor Monitor`
- `ARGVUS GPU Monitor`
- `ARGVUS Temperature Monitor`

## Transparência e blur

Use **Control Center → Aparência → Taskbar** para configurar Ícones de utilidade, Transparência e Blur. Transparência e Blur têm um controle de ativação e um valor de `0–100%`. Altere os valores com `+` e `-` em passos de 5%; as mudanças ficam em rascunho até selecionar **\[ Aplicar ]**. Temas novos começam com os dois efeitos ativados em `50%`.
Use `↑/↓` para mover entre as linhas de ativação e valor. Prima `Tab` para **Ações** e ative **\[ Aplicar ]**.

## Posição e espaçamento

A posição padrão é a borda superior em modo dock. O Control Center expõe posição da taskbar e margens da taskbar/shell em **Aparência → Barra de tarefas → Posição** e **Espaçamentos**, e o grupo de utilitários em **Aparência → Barra de tarefas → Ícones**. O estado de layout salva margens independentes no topo, esquerda, direita e embaixo. Sticky usa margem inferior padrão `2` e mantém a barra próxima à borda; Spaced usa margem padrão de shell `18`.

**Altura** define a altura da barra em 24 (padrão), 28, 32 ou 36 pixels. **Borda** liga ou desliga a borda da taskbar e define a espessura em 1, 2 ou 3 pixels. A espessura vale para a janela da taskbar, os grupos `right-0`, `right-1`, `focus` e `right-2` e a borda do player MPRIS. O espaço de trabalho ativo aparece com as cores invertidas num fundo retangular. As sugestões usam as cores e o tipo de letra do tema ativo. Com a borda desligada, essas bordas são gravadas como `0px`. Ambas são rascunhos em **Control Center → Aparência → Barra de tarefas** até selecionar **[ Aplicar ]**.

**Control Center → Aparência → Barra de tarefas → Ícones → Módulos opcionais** controla a visibilidade dos módulos opcionais de status e ações. Workspaces, título da janela em foco e ações Definições e Energia permanecem disponíveis. **Apresentação dos workspaces** seleciona nomes (padrão) ou ícones das aplicações. Os players MPRIS mostram detalhes da faixa nas dicas; o player não usa mais uma pulsação contínua de cor.

Margem da taskbar, gap externo das janelas e geometria dos painéis são relacionados, mas distintos. Alterar um não reescreve todos os outros valores. Se a barra parecer visualmente afastada das janelas, revise modo, margens da taskbar e espaçamento das janelas juntos; veja [Janelas e layout](/pt/docs/argvus-hyprland/windows-and-layout/).

O controle de posição seleciona **Top** ou **Bottom**. As quatro margens independentes controlam a distância da barra de cada borda do ecrã. O grupo utilitário pode usar o comportamento **Auto** ou **Always expanded**. A disponibilidade de módulos ainda depende dos providers e do hardware instalados; mudar o espaçamento não cria um indicador de Bluetooth, brilho ou armazenamento ausente.

## Configuração e overrides

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

## Janelas e painéis

A taskbar é uma superfície do shell junto ao Control Panel e ao widget opcional de telemetria. O Hyprland organiza janelas conforme o estado de layout ativo, enquanto essas superfícies possuem âncoras e margens próprias. `SUPER + SHIFT + Space` alterna a janela em foco entre layouts tileado e flutuante.

## Relógio e Focus

O módulo de hora (`clock#time`) abre ou oculta o popup do ARGVUS Clock e passa as coordenadas raiz do clique para que ele se alinhe à taskbar e ao monitor clicados. O indicador do Focus tem seu próprio grupo `focus`, entre o grupo de rede/desempenho (`right-1`) e data/hora (`right-0`). Ele executa `argvus focus status --taskbar --follow` sem carregar GTK: quando ocioso, mostra o ícone de timer; durante uma fase de foco ou pausa, também mostra o tempo restante `MM:SS`. A cor identifica a fase e o estado pausado. Passar o ponteiro sobre o indicador abre o painel Focus Morphing integrado. Fecha cinco segundos depois de o ponteiro sair do indicador e do painel; clicar no indicador também continua a alternar o painel. Ambos os popups também fecham com **Esc** ou clique fora.

## Recarga

O serviço principal é `argvus-taskbar.service`. Quando uma alteração documentada exigir recarga manual, use o controlador de sessão:

```sh
argvus sessionctl restart taskbar
```

Popups de calendário e armazenamento removível usam o contrato de coordenadas raiz imutáveis fornecido pela compilação Quickshell do ARGVUS para identificar o monitor. O calendário acompanha a superfície horizontal real da taskbar: abre 4 pixels abaixo de uma barra no topo ou 4 pixels acima de uma barra embaixo, independentemente do ponto clicado dentro do módulo de data; o módulo de data abre o calendário. Não edite a configuração de runtime gerada para fazer alterações persistentes; use o Control Center ou o caminho documentado de.

No modo hover, Utilities fica recolhido no expansor e revela os controles ativados ao passar o rato. A bandeja controla os ícones de aplicações em segundo plano; quando vazia, não há ícones visíveis. A apresentação por ícones mostra as aplicações com janelas abertas junto aos rótulos dos workspaces.

## Workspaces de projetos

Os workspaces de projetos abertos aparecem na fila de workspaces. O projeto ativo mostra o nome, caminho e atalho na dica. Os workspaces dos projetos inativos ficam ocultos; o ícone de mala continua a listar os projetos abertos em todos os monitores.

`$XDG_RUNTIME_DIR/argvus/project-workspaces.json` · `argvus projects`

O módulo **Estado das atualizações** tem um grupo próprio entre Utilities e rede/desempenho e mostra a quantidade de pacotes com atualização disponível. Consulta os repositórios oficiais ao iniciar e a cada hora com `checkupdates` (do pacote `pacman-contrib`), sem atualizar pacotes. **Verificar AUR** vem desativado; quando ligado, consulta com `paru` ou `yay`. Ao iniciar, o módulo mostra o último resultado conhecido, guardado em `$XDG_CACHE_HOME/argvus/taskbar/update-status/` (normalmente `~/.cache/argvus/taskbar/update-status/`), em vez de um `0?` vermelho enquanto a rede não está pronta; pacotes atualizados ou removidos desde então não são contados. Cada verificação bem-sucedida atualiza o resultado guardado. Quando uma verificação falha e existe um resultado guardado, a contagem mantém a cor normal, a dica mostra a falha ao lado dessa origem e uma nova verificação é feita após 30 segundos. A dica separa as origens e informa falhas. Um `?` vermelho indica contagem incompleta e aparece apenas quando uma origem falhou sem resultado guardado, ou quando **Verificar AUR** está ativado e nem `paru` nem `yay` estão instalados. Clique no módulo para abrir atualizações oficiais em Pacotes. Configure as opções em **Ícones → Módulos opcionais** e aplique o rascunho da taskbar. O módulo vem ativado.

O indicador de rede da taskbar acompanha os eventos do NetworkManager com `argvus networkctl taskbar --follow`, com leitura inicial e reconexão automática do monitor. Ele não espera mais o intervalo de consulta de 10 segundos. Conectado, acesso limitado à internet e desconectado continuam sendo estados distintos. A consulta Wi-Fi usa os pontos de acesso em cache sem solicitar varredura. `argvus networkctl taskbar` emite um único status JSON para Taskbar.

O indicador de notificações acompanha o modo Não incomodar do Dunst com `argvus notifications taskbar --follow`. Quando a monitorização por eventos está indisponível, a barra de tarefas usa o comando de estado existente de dois em dois segundos.

O indicador de gravação recebe o estado de `argvus capture video status --taskbar --follow`, uma linha JSON por cada alteração. Quando a monitorização por eventos está indisponível, a barra de tarefas executa `argvus capture video status` a cada segundo. A sugestão do indicador também indica quando o microfone está a ser gravado. Veja [ARGVUS Capture](/pt/docs/components/argvus-capture/).

Ao terminar uma operação de pacotes no Control Center (incluindo atualizações oficiais e AUR), a taskbar consulta automaticamente as atualizações restantes, sem reiniciar. A consulta também ocorre após falhas, pois alguns pacotes podem já ter sido alterados. A verificação a cada hora continua ativa; operações fora do Control Center são detetadas por essa verificação periódica.

### Navegação de workspaces por monitor

Seguinte/anterior percorre os workspaces existentes apenas no monitor em foco: primeiro os numéricos, depois os nomeados e projetos por nome nativo, regressando ao início no final. A deslocação na barra usa o monitor sob o ponteiro. Workspaces especiais são excluídos e suspendem o ciclo enquanto abertos. Atalhos numéricos mantêm IDs globais. As associações permanecem em `/displays/workspaces`.

`argvus config workspace-cycle next|previous [--monitor focused|cursor]`

**Power → ARGVUS Lifecycle** (`argvus-lifecycle`)

A Área de transferência está ativa por predefinição e abre a partir do grupo de utilitários da barra de tarefas. Para parar a recolha de texto e imagens, desmarque a opção em Control Center → Appearance → Taskbar → Icons → Optional modules e selecione Apply. O ícone desaparece e o histórico fica inacessível até reativar a opção. Os registos guardados são preservados.

A reprodução no navegador aparece apenas quando o leitor identifica o Spotify como origem. As sugestões ao passar o cursor têm um fundo sem contorno. Clique com o botão direito no leitor para ativar a sua janela, incluindo noutro espaço de trabalho; quando nenhuma janela corresponde ao leitor, executa-se a ação anterior.

Se a consulta falhar, a barra tenta novamente após 30 segundos.

Clique no ícone da Área de Transferência ou dos Agentes de IA para abrir o painel. Clique novamente no mesmo ícone para o fechar.

Quando a janela em foco pertence a um leitor apresentado na barra, o título é ocultado para evitar duplicação. No navegador, o título só é ocultado quando identifica a faixa atual.

Clique com o botão esquerdo num ícone da bandeja para ativar a aplicação e focar a janela correspondente, mesmo noutro espaço de trabalho. O botão direito abre o menu da aplicação quando disponível; o botão do meio e a roda mantêm as ações da aplicação.

O botão Control Panel da barra, o atalho e o comando IPC abrem o painel Morphing interativo no processo da barra; Esc ou clicar fora fecha o painel.

## Pré-visualização na barra de tarefas

Focus e Clock estão integrados na Taskbar por predefinição. Passe o ponteiro sobre a hora para abrir o Clock. Os painéis seguem o tema da barra e as preferências da aplicação. Os comandos sem coordenadas usam o monitor ativo. Se a ligação falhar, é utilizada a janela GTK. Passar o ponteiro sobre a data abre o calendário integrado; clicar na data alterna a sua apresentação. O painel fecha cinco segundos depois de o ponteiro sair do botão e do painel. Os três painéis partilham os mesmos botões, cartões e campos, e todos os botões têm uma moldura. As cores e os cantos seguem o tema ativo: cantos retos no modo Sticky, exceto se a definição global de arredondamento do Control Center ativar cantos arredondados, e cantos arredondados no modo Spaced. No Relógio, a janela GTK alternativa só abre após um clique ou um comando de abertura.

O calendário integrado tem uma grelha mensal compacta, agenda lateral em ecrãs mais largos e ícones de atalho para as ações do calendário. As definições ficam abertas por três segundos durante a transição e enquanto a lista de idiomas estiver aberta.

Ao minimizar uma janela no modo Floating Windows, o workspace de origem continua disponível como botão na taskbar do monitor onde a janela estava.

## Gerador de Palavras-passe

Utilitários · Agentes AI · `argvus password-generator` · `Super + Shift + P`

Control Center → Aparência → Barra de tarefas → Ícones → Módulos opcionais → Gerador de Palavras-passe · `/taskbar/icons/password_generator_enabled` = `true`

Os ícones das aplicações no espaço de trabalho usam o ícone registado quando a janela corresponde à entrada de ambiente de trabalho.

### Ferramentas de acessibilidade

`argvus-assistive-tools` · Leitor de ecrã (Orca) · Reconhecimento de fala (Whisper)

Use `Tab` e `Shift+Tab` para navegar entre os controlos e `Esc` para fechar o painel.

## ARGVUS Wellness

Utilitários · `argvus wellness` · Clique com o botão direito: `argvus wellness pause --toggle`

Control Center → Aparência → Barra de tarefas → Ícones → Módulos opcionais → ARGVUS Wellness · `/taskbar/icons/wellness_enabled` = `false`

O ícone está desativado por predefinição e só aparece quando o pacote opcional `argvus-wellness` está instalado. A sua cor segue os lembretes: a cor normal enquanto estão a decorrer, a cor de destaque enquanto um lembrete está no ecrã, a cor de pausa enquanto estão em pausa e uma cor discreta quando o serviço está parado. A sugestão mostra o próximo lembrete e a hora, o lembrete no ecrã (ou o estado de pausa ou paragem) e a água de hoje. O clique com o botão esquerdo abre o ARGVUS Wellness. O clique com o botão direito pausa ou retoma os lembretes e inicia o serviço quando está parado. A barra de tarefas lê o estado com `argvus wellness status --taskbar --follow`; ler o estado nunca inicia o serviço.
