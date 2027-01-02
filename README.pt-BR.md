<!-- README.md in Português: change both together. Wording follows the app's pt-BR catalog
     (App/Resources/Localizable.xcstrings); the website has no Portuguese pages, so its links point to the English site.
     The Supporter list between the markers is written by scripts/update_sponsors.py, as in README.md. -->
<p align="center"><sub><a href="README.md">English</a>&ensp;·&ensp;<a href="README.zh-CN.md">简体中文</a>&ensp;·&ensp;<a href="README.ko.md">한국어</a>&ensp;·&ensp;<b>Português</b></sub></p>

<a href="https://www.wallpapermachine.app">
  <img src="https://github.com/user-attachments/assets/df92d34d-b718-4d58-b8e9-b002c4915516" width="100%" alt="A mesa de um Mac alternando entre seis papéis de parede animados reproduzidos pelo WallpaperMachine: Chisaki sobre a água ondulante, Lucy na Lua, um carro de F1 da Red Bull na neve, Firefly ao entardecer, Ellen num ponto de ônibus na chuva e Into The Abyss, sob a barra de menus e o Dock do macOS.">
</a>

<h3 align="center">Papéis de parede do Wallpaper Engine, agora no macOS.</h3>

<p align="center">
  Um app gratuito e de código aberto para Mac que reproduz papéis de parede de cena, de vídeo e web do Wallpaper Engine<br>
  do Workshop da Steam na sua mesa.
</p>

<p align="center">
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/releases/latest"><img src="https://img.shields.io/github/v/release/WallpaperMachine/WallpaperMachine?label=version&color=0a84ff" alt="Versão mais recente"></a>
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/actions/workflows/version.yml"><img src="https://img.shields.io/github/actions/workflow/status/WallpaperMachine/WallpaperMachine/version.yml?branch=main&label=build" alt="Status da compilação e do lançamento"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/WallpaperMachine/WallpaperMachine?color=blue" alt="Licença: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/macOS_15%2B-Apple_silicon-111111?logo=apple&logoColor=white" alt="macOS 15 ou posterior em Apple silicon">
  <a href="https://github.com/WallpaperMachine/WallpaperMachine/stargazers"><img src="https://img.shields.io/github/stars/WallpaperMachine/WallpaperMachine" alt="Estrelas no GitHub"></a>
</p>

<p align="center">
  <a href="https://www.wallpapermachine.app/download"><img src="https://img.shields.io/badge/Download_for_Mac-free-0a84ff?style=for-the-badge&logo=apple&logoColor=white" height="36" alt="Baixar para Mac, grátis"></a>
  &ensp;
  <a href="https://www.wallpapermachine.app/#app"><img src="https://img.shields.io/badge/Try_it_in_your_browser-live_demo-34c759?style=for-the-badge&logo=safari&logoColor=white" height="36" alt="Experimente a demonstração ao vivo no seu navegador"></a>
</p>

<p align="center">
  <sub>macOS 15 Sequoia ou posterior&ensp;·&ensp;Apple silicon (M1 ou posterior)&ensp;·&ensp;<a href="https://github.com/WallpaperMachine/WallpaperMachine/releases/latest">Notas da versão e checksums</a></sub>
</p>

<p align="center">
  <a href="#início-rápido">Início rápido</a>&ensp;·&ensp;
  <a href="#o-app">O app</a>&ensp;·&ensp;
  <a href="#privacidade-e-segurança">Privacidade</a>&ensp;·&ensp;
  <a href="#perguntas-frequentes">Perguntas frequentes</a>&ensp;·&ensp;
  <a href="#compilar-a-partir-do-código-fonte">Compile você mesmo</a>&ensp;·&ensp;
  <a href="https://www.wallpapermachine.app/guides/">Guias (em inglês)</a>&ensp;·&ensp;
  <a href="docs/README.md">Documentação (em inglês)</a>&ensp;·&ensp;
  <a href="SPONSORS.md">Patrocine</a>
</p>

<p align="center">
  <img src="https://github.com/user-attachments/assets/9526d41a-4764-4df9-a678-22d75982a7fd" width="100%" alt="A janela do WallpaperMachine na aparência escura: as abas Biblioteca, Workshop da Steam, pixiv e Ajustes no topo, uma grade de papéis de parede instalados com o ativo marcado, a pré-visualização, a verificação de compatibilidade e as opções do papel de parede ativo no inspetor à direita, e o que está tocando na parte de baixo.">
</p>

<p align="center">
  <sub>Sua biblioteca no meio, as opções do papel de parede selecionado à direita, o que está tocando embaixo. Clique em Aplicar papel de parede para colocá-lo na sua mesa.</sub>
</p>

<p align="center">
  Se você gosta do WallpaperMachine, uma ⭐ ajuda outros usuários de Mac a encontrá-lo.
</p>

## Início rápido

1. **Baixe** a [imagem de disco gratuita](https://www.wallpapermachine.app/download) da versão mais recente.
2. **Instale**: abra-a e arraste o WallpaperMachine para Aplicativos.
3. **Abra** o app. As versões posteriores à 1.8.2 são notarizadas pela Apple e abrem direto.
   A 1.8.2 e as anteriores não são, então o macOS bloqueia a primeira abertura: clique em
   **Abrir Mesmo Assim** em Ajustes do Sistema → Privacidade e Segurança, uma única vez.

Com o [Homebrew](https://brew.sh), um só comando faz os dois primeiros passos:

```bash
brew install --cask wallpapermachine
```

Para o Nix, o [guia do Nix](docs/nix.md) explica o pacote flake e a configuração
declarativa com Home Manager ou nix-darwin.

Na primeira abertura, um guia de boas-vindas ajuda você a configurar o app. O app procura atualizações e pede confirmação antes de baixar.
O [guia de instalação](https://www.wallpapermachine.app/guides/install/) (em inglês) mostra
cada passo com imagens.

- **Sem uma conta Steam:** o papel de parede de vídeo incluído, Aurora Drift, ilustrações do pixiv,
  seus próprios vídeos e imagens, e navegar por todo o Workshop.
- **Com uma conta Steam que tenha o Wallpaper Engine:** downloads do Workshop e papéis de parede
  de cena, que usam recursos compartilhados do Wallpaper Engine que você comprou.

Alguns papéis de parede podem ter uma aparência diferente da que têm no Wallpaper Engine, e papéis de
parede do tipo Aplicativo não rodam.

Para compilar você mesmo, veja [Compilar a partir do código-fonte](#compilar-a-partir-do-código-fonte).

## O app

Uma janela com abas no topo: sua biblioteca (todos os papéis de parede, favoritos e suas
coleções), o Workshop da Steam e o pixiv para navegar, e os Ajustes, com o que está tocando numa barra
na parte de baixo. Você pode [experimentar no navegador uma demonstração com uma biblioteca de exemplo](https://www.wallpapermachine.app/#app).

Quando você fecha a janela, o app continua rodando na barra de menus. Ali você pode pausar, retomar, silenciar
ou ir para o papel de parede anterior, o próximo ou um aleatório, em cada monitor separadamente quando tiver mais de um. Quando ele abre ao iniciar sessão, começa na barra de menus,
sem abrir a janela.

| Recurso | O que faz |
| --- | --- |
| [**Workshop**](docs/features/workshop-downloads.md) | Navegue sem iniciar sessão, baixe vários papéis de parede ao mesmo tempo e atualize-os com um clique. |
| [**Opções do papel de parede**](docs/features/wallpaper-properties.md) | Altere as opções que o artista criou, veja o resultado ao vivo e salve-as como predefinições. |
| [**Playlists**](docs/features/playlists.md) | Alterne papéis de parede por tempo ou a cada desbloqueio, ou entre o dia e a noite. |
| [**Monitores**](docs/features/display-layouts.md) | Use um papel de parede em cada monitor, espelhe outro monitor ou salve os papéis de parede de vários monitores como um conjunto. |
| [**Bateria e pausa**](docs/features/performance.md#playback) | Monitores cobertos pausam sozinhos. Na bateria, você pode reduzir a qualidade ou pausar. |
| [**Widgets da mesa**](docs/features/desktop-widgets.md) | Coloque relógios, datas, notas, contagens regressivas e mais sobre qualquer papel de parede. |
| [**Automação**](docs/features/automation.md) | Troque de papel de parede por horário, nascer e pôr do sol, aparência ou Foco, ou controle-os pelos Atalhos e pela Siri. |
| [**Seus arquivos**](docs/features/control-panel.md#downloads-and-import) | Importe vídeos, imagens e pastas do Wallpaper Engine, ou [vincule uma pasta](docs/features/linked-folders.md) para que os novos arquivos dela apareçam na biblioteca. |

O app também pode salvar ilustrações do [pixiv](docs/features/pixiv.md) como papéis de parede, fazer papéis de parede [reagirem à música](docs/features/audio-response.md)
e [fazer backup da sua configuração](docs/features/backup-restore.md). A [tela bloqueada animada e o protetor de tela](docs/features/lock-screen.md) são experimentais.
O app está disponível em English, [简体中文, 繁體中文, 日本語, 한국어 e Português](docs/features/control-panel.md#language).
A [documentação](docs/README.md) (em inglês) descreve todos os recursos.

## Privacidade e segurança

- **Privacidade.** O app se conecta à Steam para o Workshop, ao pixiv quando você o abre e
  ao nosso site (ou ao GitHub) para verificar atualizações. Ele também envia uma
  [contagem diária](docs/features/telemetry.md#daily-active-count) de que foi usado naquele dia, com a
  versão e sem ID de instalação, para sabermos quantos Macs o usam. Se você ativar
  [Enviar dados de desempenho](docs/features/telemetry.md), ele envia um pequeno relatório por dia
  com tempos de carregamento, taxas de quadros, uso de memória e energia e se o app travou. O relatório
  também inclui os IDs do Workshop dos papéis de parede que você usou, o modelo, o hardware e a versão do
  macOS do seu Mac e um ID de instalação aleatório. Ele não tem nomes,
  arquivos nem dados de conta, e desativá-lo apaga o que já foi enviado. Suas sessões e senhas ficam no seu Mac.
- **Atualizações assinadas.** O Sparkle verifica a assinatura da lista de atualizações do
  WallpaperMachine e do arquivo antes de extraí-lo. O download vem do nosso site, com o GitHub como
  alternativa; [você escolhe quando baixar e reiniciar](docs/features/updates.md).
- **Compilações verificáveis.** O [GitHub Actions](docs/release.md#build-buildyml) compila e
  testa cada versão a partir de um commit com tag e a publica com um checksum SHA-256 e um atestado de procedência da compilação (build provenance
  attestation). Para conferir se um download veio do workflow deste repositório:
  ```sh
  gh attestation verify WallpaperMachine-*-arm64.dmg --repo WallpaperMachine/WallpaperMachine
  ```

## Arquitetura

| Camada | O que faz |
| --- | --- |
| **Shell em Swift** | O app AppKit. O painel de controle é SwiftUI nativo ([`App/Views/ControlPanel`](App/Views/ControlPanel)), e os [papéis de parede web](docs/features/web-wallpapers.md) rodam em web views próprias. |
| **Núcleo em Rust** | O renderizador ([`Renderer/`](Renderer)): monitores, janelas de papel de parede, decodificação de vídeo e captura de áudio, ligado ao Swift com uniffi. |
| **Motor de cenas em C++** | O motor de cenas do projeto ([`Renderer/Engine`](Renderer/Engine)), vinculado estaticamente ao núcleo em Rust, desenha os papéis de parede de cena. |
| **Metal** | As cenas são renderizadas nativamente em Metal. Se o renderizador nativo não conseguir desenhar uma cena, ela mantém a última imagem e o app explica o motivo em [Ajustes → Desempenho](docs/features/performance.md). Os papéis de parede de vídeo tocam com os players do próprio app (AVFoundation e um player de WebM para arquivos WebM e Matroska). |
| **Tela Bloqueada** | Uma extensão ExtensionKit em sandbox ([`Extension/`](Extension)). |

Como as partes conversam entre si: [docs/architecture.md](docs/architecture.md).
Onde fica cada arquivo: [docs/repository-layout.md](docs/repository-layout.md).

## Perguntas frequentes

<details>
<summary><b>Preciso ter o Wallpaper Engine?</b></summary>

Você pode navegar pelo Workshop sem iniciar sessão. Os downloads do Workshop exigem uma
conta Steam que tenha o Wallpaper Engine, e os papéis de parede de cena precisam de recursos
compartilhados de uma instalação comprada do Wallpaper Engine. O papel de parede de vídeo
incluído, Aurora Drift, funciona sem nenhum dos dois. Saiba mais em
[Workshop browsing and downloads](docs/features/workshop-downloads.md) (em inglês).

</details>

<details>
<summary><b>Para quais Macs ele foi feito?</b></summary>

Macs com Apple silicon (M1 ou posterior) com macOS 15 Sequoia ou posterior. A
tela bloqueada animada precisa do macOS 26 Tahoe ou posterior. Macs com Intel não são compatíveis.

</details>

<details>
<summary><b>Todo papel de parede vai funcionar?</b></summary>

Não. O WallpaperMachine reproduz papéis de parede de cena, de vídeo e web, mas alguns itens do
Workshop podem ter uma aparência diferente da que têm no Wallpaper Engine, e papéis de parede do tipo
Aplicativo não rodam. Se algum parecer errado,
**Não funciona? Relatar no GitHub**, nos detalhes dele, abre uma nova
[issue no GitHub](https://github.com/WallpaperMachine/WallpaperMachine/issues) com
as informações daquele papel de parede preenchidas, para você conferir e enviar. Para anexar
registros, exporte um [relatório de diagnóstico](docs/features/diagnostics.md) em
Ajustes → Armazenamento → Solução de problemas. Os caminhos da pasta pessoal, seu nome de usuário do Mac e
os nomes das contas Steam são substituídos antes.

</details>

<details>
<summary><b>Ele usa o meu proxy?</b></summary>

Sim, o proxy do sistema macOS: a navegação, as pré-visualizações e os downloads do SteamCMD seguem
Ajustes do Sistema → Rede → Detalhes → Proxies, então não há um ajuste separado.
Um app de proxy em modo de regras ainda decide pelo nome do host; então, se os downloads da Steam falharem
fora do modo global, encaminhe `steamserver.net`, `steamcontent.com`,
`steamcommunity.com` e `steampowered.com` pelo proxy
([detalhes](docs/features/workshop-downloads.md#proxies)).

</details>

## Compilar a partir do código-fonte

O WallpaperMachine compila num Mac com Apple silicon, Xcode 26 (macOS 15.6 ou posterior), um
Xcode completo selecionado com `xcode-select` e os pacotes do Homebrew listados em
[Prerequisites](docs/build.md#prerequisites). O renderizador e o motor de cenas ficam em
[`Renderer/`](Renderer). O código de terceiros fica incluído em
[`ThirdParty/`](ThirdParty), então não há submódulos para baixar.

```sh
python3 scripts/build.py --configuration Release   # renderer, bindings, Xcode project, app
```

O app fica em `build/Build/Products/Release/WallpaperMachine.app`.
`python3 scripts/test.py` roda os testes, e
`python3 scripts/package.py --configuration Release --install` torna o pacote
autossuficiente, coloca-o numa imagem de disco e o copia para `~/Applications`.
Os papéis de parede de cena também precisam de recursos compartilhados de um Wallpaper Engine que você tenha.

Ferramentas, empacotamento e solução de problemas: [docs/build.md](docs/build.md).
Para trabalhar no código: [CONTRIBUTING.md](CONTRIBUTING.md).
Para traduzir o app ou pedir outro idioma: [Crowdin](https://translate.wallpapermachine.app/project/wallpaper-machine),
sem precisar de código ([como a tradução chega ao app](docs/localization.md#contributing-translations)).

## Documentação

[docs/README.md](docs/README.md) (em inglês) lista todos os documentos, e o [changelog](CHANGELOG.md) descreve cada versão.

Faça perguntas nas [Discussions](https://github.com/WallpaperMachine/WallpaperMachine/discussions/categories/q-a)
ou no [Discord](https://mmfoundation.dev/discord) da MMFoundation, e sugira ideias com um [pedido de recurso](https://github.com/WallpaperMachine/WallpaperMachine/issues/new?template=feature_request.yml).
Relate problemas de segurança em particular, como explica o [SECURITY.md](SECURITY.md) (em inglês).

## Também da MMFoundation

<!-- MMFoundation's other Mac app. The icon is the one on MMFoundation's GitHub profile
     (MMFoundation/.github, profile/assets) and the sentence follows OhMyShot's README and
     repository description: change them together. README.md, README.zh-CN.md, README.ko.md and
     README.pt-BR.md carry the same block; the website link goes to its Chinese pages from Chinese. -->
<p align="center">
  <a href="https://www.ohmyshot.org">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/MMFoundation/.github/main/profile/assets/ohmyshot-dark.png">
      <img src="https://raw.githubusercontent.com/MMFoundation/.github/main/profile/assets/ohmyshot-light.png" width="72" height="72" alt="Ícone do app OhMyShot">
    </picture>
  </a>
</p>

<h3 align="center"><a href="https://www.ohmyshot.org">OhMyShot</a></h3>

<p align="center">
  Uma ferramenta de captura nativa para macOS, de quem faz o WallpaperMachine: capturas de tela, gravações,
  anotações, imagens fixadas na tela e OCR no próprio dispositivo, feita para não gastar nada enquanto espera
  na barra de menus. Gratuita e de código aberto, como o WallpaperMachine.
</p>

<p align="center">
  <a href="https://github.com/MMFoundation/OhMyShot/releases/latest"><img src="https://img.shields.io/badge/Download_OhMyShot-free-3D7FEA?style=for-the-badge&logo=apple&logoColor=white" height="28" alt="Baixar o OhMyShot, grátis"></a>
</p>

<p align="center">
  <sub>macOS 26 Tahoe ou posterior&ensp;·&ensp;Apple silicon&ensp;·&ensp;<a href="https://www.ohmyshot.org">Site</a>&ensp;·&ensp;<a href="https://github.com/MMFoundation/OhMyShot">Código-fonte no GitHub</a></sub>
</p>

## Patrocinadores

O WallpaperMachine é um projeto da [MMFoundation](https://mmfoundation.dev/), que recebe
patrocínios no [Open Collective](https://opencollective.com/mmfoundation), onde cada
contribuição e cada despesa são públicas. Os patrocinadores aparecem aqui: uma empresa com
seu logotipo e um link, uma pessoa com seu avatar. Patrocinar não desbloqueia nenhum recurso. O [SPONSORS.md](SPONSORS.md) (em inglês) explica como contribuir.

<!-- MMFoundation's sponsors, drawn by Open Collective and kept current there (its images are
     cached for up to a day): each company's logo links to its website, and people's avatars to the
     Collective. While no company sponsors, the first logo slot is Open Collective's Contribute button.
     The slots run from the middle out (8 6 4 2 0 1 3 5 7 9), so the first sponsor stands in the
     middle and the row stays centred while slots are empty.
     The same block is in OhMyShot's README. -->
<p align="center">
  <a href="https://opencollective.com/mmfoundation/organization/8/website"><img src="https://opencollective.com/mmfoundation/organization/8/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/6/website"><img src="https://opencollective.com/mmfoundation/organization/6/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/4/website"><img src="https://opencollective.com/mmfoundation/organization/4/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/2/website"><img src="https://opencollective.com/mmfoundation/organization/2/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/0/website"><img src="https://opencollective.com/mmfoundation/organization/0/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/1/website"><img src="https://opencollective.com/mmfoundation/organization/1/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/3/website"><img src="https://opencollective.com/mmfoundation/organization/3/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/5/website"><img src="https://opencollective.com/mmfoundation/organization/5/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/7/website"><img src="https://opencollective.com/mmfoundation/organization/7/avatar.svg" alt="Patrocinador"></a>
  <a href="https://opencollective.com/mmfoundation/organization/9/website"><img src="https://opencollective.com/mmfoundation/organization/9/avatar.svg" alt="Patrocinador"></a>
</p>
<p align="center">
  <a href="https://opencollective.com/mmfoundation"><img src="https://opencollective.com/mmfoundation/individuals.svg?width=890&avatarHeight=48&button=false" alt="Pessoas que patrocinam a MMFoundation no Open Collective"></a>
</p>

## Membros do Suporte Prioritário

Obrigado a cada membro do Suporte Prioritário. Os que escolhem aparecer estão listados aqui e no
[mural de agradecimentos](https://www.wallpapermachine.app/#sponsors). Quem comprou como
Apoiador mantém o lugar que lhe foi prometido. Novos compradores podem escolher aparecer no
mural de agradecimentos; isso vem desativado por padrão e não faz parte do que compram. O
[Suporte Prioritário](https://www.wallpapermachine.app/pricing/) é um serviço pago que
responde às suas perguntas primeiro; o app e o seu código-fonte continuam gratuitos para
todo mundo. Para patrocinar o projeto, veja [SPONSORS.md](SPONSORS.md) (em inglês).

<!-- supporters:start: written by scripts/update_sponsors.py from the website's thank-you wall; edits here are overwritten -->
<p align="center">
  <a href="https://www.wallpapermachine.app/#sponsors"><img src="https://www.wallpapermachine.app/sponsors/wall?v=436940e943a0" width="100%" alt="WallpaperMachine Priority Support members: xwei12, umitsurumi, ReinforceZwei, hahagei2580, 你识认我, Yanami, LettuceWeng, Slikk878, 我懶得想, ZhuLegend, Muchacho Lindo, pardo, backtosq1, 牛牛. 14 Priority Support members on the wall. 9 more stay private."></a>
</p>
<!-- supporters:end -->

## Licença

Esta seção é uma tradução; em caso de divergência, prevalecem o [README](README.md#license) em inglês e a [LICENSE](LICENSE).

O código-fonte é oferecido sob a GNU General Public License, somente a versão 3
([LICENSE](LICENSE)). O código de terceiros incluído mantém seus próprios avisos de direitos autorais e de licença,
registrados em [ThirdParty/provenance.json](ThirdParty/provenance.json). Todo destinatário
mantém todos os direitos que a GPL concede, tendo ou não comprado o Suporte Prioritário.

O [LICENSING.md](LICENSING.md) descreve de onde vem o código, a licença de
cada componente de terceiros, o Suporte Prioritário e onde está o código-fonte de cada download. Os
componentes Apache-2.0 e GPL-3.0 aos quais a compilação era vinculada (MoltenVK, o Vulkan loader,
SPIRV-Tools, glslang, o spirv_reflect incluído e o crate Rust spirv) foram removidos
em 2026-10-17 sob a política anterior GPL-2.0-only e são compatíveis com a GPLv3. Os papéis de parede
do Workshop pertencem aos seus criadores, e os recursos de cena vêm de um Wallpaper
Engine que você tenha; o app não inclui nenhum dos dois.

## Link amigo

- [linux.do](https://linux.do): Onde o possível começa

## Histórico de estrelas

<a href="https://www.star-history.com/?repos=wallpapermachine%2Fwallpapermachine&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&legend=top-left" />
   <img alt="Gráfico do histórico de estrelas" src="https://api.star-history.com/chart?repos=wallpapermachine/wallpapermachine&type=date&legend=top-left" />
 </picture>
</a>

<br>

<p align="center">
  <img src="App/Resources/Assets.xcassets/AppIconDay.imageset/day.png" width="72" alt="Ícone do app WallpaperMachine">
</p>

<p align="center">
  <sub>
    Um projeto da <a href="https://mmfoundation.dev/">MMFoundation</a>. Sem vínculo com o Wallpaper Engine nem com a Valve.<br>
    Papéis de parede exibidos: <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3632513108">千咲 · 不散的春之花</a> e <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3276911872">流萤 · 仲夏萤火之约</a>, de 夜莺Night, <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3521337568">Cyberpunk: Edgerunner-Lucy</a>, de 凉粥, <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3648679058">RedBull F1 2026</a>, de a bad driver, <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3288938880">绝区零 · 艾莲乔</a>, de BIGDEECK, e <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3626305963">Into The Abyss</a>, de Blloopy. Todos os direitos das obras pertencem aos seus donos.
  </sub>
</p>
