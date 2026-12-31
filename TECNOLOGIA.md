# TuxGrid: tecnologia

[In English](TECHNOLOGY.md) · [README](README.pt-BR.md)

O TuxGrid traz divisões de tela ao KDE Plasma 6 no Wayland: arraste uma janela ao topo, escolha o lugar e solte. A parte difícil é que ele roda inteiro dentro do KWin, o gerenciador de janelas, como um script. Precisa acompanhar o arrasto, desenhar sobre a tela, manter várias janelas unidas pelas bordas e funcionar com o dedo, usando só o que o KWin informa a um script, e isso deixa de fora parte do que ele precisa.

## Stack

| Camada | Tecnologia | Por quê |
|---|---|---|
| Encaixe, painel e bordas | QML e JavaScript, como script do KWin | O gerenciador de janelas já conhece todas as janelas e monitores. Nenhum outro programa fica rodando. |
| Desenho sobre a tela | Qt Quick, `WindowThumbnail`, `MultiEffect` | Miniaturas vivas e desfoque, sem efeito compilado. |
| Divisões e aparência padrão | JSON, em `nucleo/` | Uma só fonte para o script, o programa de ajustes e os próximos ambientes. |
| Programa de ajustes | Python, GTK 3 e WebKitGTK | Abre só quando é chamado, com prévia do painel ao vivo. |
| Ajustes | `kwinrc`, o arquivo de configuração do KWin | O KWin avisa o script quando eles mudam. |
| Instalação e atualização | Shell, Python (biblioteca padrão) e timer de usuário do systemd | Tudo fica na pasta pessoal, sem root. |
| Testes de entrada | C, com o protocolo `fake-input` do KWin | Mouse e dedo simulados, para uma sessão de teste. |

## Arquitetura

```mermaid
flowchart TD
  core["nucleo: divisões e aparência"] --> gen["gerar.sh"]
  gen --> script["tuxgrid.qml: o script do KWin"]
  gen --> prog["Programa de ajustes"]
  main["main.qml: entrada"] --> script
  kwin["KWin: janelas, monitores, ponteiro"] <--> script
  script --> panel["Painel, destino e miniaturas"]
  script --> borders["Bordas juntas e ações"]
  prog --> conf["kwinrc"]
  conf --> script
  look["Modo do TuxStyle, se em uso"] --> script
  timer["Timer de hora em hora"] --> upd["atualizar.py"]
  upd --> script
```

Cada divisão é uma lista de células em frações da área útil da tela. O [gerar.sh](gerar.sh) copia a lista e a aparência padrão para o script e para o programa de ajustes, e assim os dois nunca divergem. O [tuxgrid.qml](kwin/contents/ui/tuxgrid.qml) escuta o começo, os passos e o fim de cada movimento ou redimensionamento informado pelo KWin, e calcula a partir daí a célula acesa, o destino e as vizinhas que devem acompanhar.

O programa de ajustes é separado. Ele grava só o que difere do padrão e pede ao KWin que releia a configuração.

## Decisões de engenharia

1. **Acompanhar um dedo que o KWin não informa.** Na tela de toque a posição do ponteiro fica parada, e o script não recebe onde o dedo está. O script percebe que a janela anda e o ponteiro não, e descobre o dedo por um efeito colateral: o KWin mantém a janela em "dedo menos uma fração fixa do tamanho dela". Quando o painel abre, o script reduz a janela à metade, já escondida atrás da miniatura, e o salto revela a fração; dali em diante ele sabe o ponto exato. Pequenos tremores são ignorados. Tudo isso está em `segue()`, no [tuxgrid.qml](kwin/contents/ui/tuxgrid.qml).
2. **Bordas que andam juntas, sem árvore de divisões.** Gerenciadores em mosaico mantêm uma estrutura fixa, e aqui a pessoa pode misturar divisões e mover janelas livremente. Quando uma borda é puxada, o `agarra()` procura as janelas que encostam naquela linha naquele momento, uma levando à outra, e calcula até onde cada uma pode encolher. Qualquer arranjo de janelas funciona, e a linha para no menor tamanho de uma janela.
3. **Cliques na borda, que o KWin não avisa.** Para mostrar um pegador e receber o clique, o script coloca uma faixa transparente e estreita sobre a linha, só enquanto o ponteiro está nela. O dedo não passa por cima antes de tocar, então para ele as faixas ficam prontas. No cruzamento de quatro janelas a área que recebe cliques tem forma de cruz, para não cobrir os botões das janelas nos cantos.
4. **Vidro sem efeito compilado.** Um efeito do KWin em C++ precisaria ser compilado para cada versão do KWin. O componente `Vidro` desenha miniaturas vivas das janelas de trás, desfoca e recorta nos cantos redondos. Ele usa só peças que o KWin e o Qt Quick já oferecem aos scripts.
5. **Uma atualização que vale na hora.** O KWin guarda na memória os arquivos QML que já leu, até o fim da sessão. O arquivo de entrada, [main.qml](kwin/contents/ui/main.qml), nunca muda, e carrega o programa de verdade por um endereço novo a cada vez. Não é preciso sair da sessão.
6. **Um pacote com o mesmo hash em qualquer máquina.** O [empacotar.py](empacotar.py) grava os arquivos em ordem, com data fixa e sem compressão. A publicação gera o pacote de novo e para se o resultado diferir do hash que está no repositório, que é o conferido pelas cópias instaladas.
7. **Combinar com as janelas sem depender de outro programa.** Quando o [TuxStyle](https://github.com/ramosbiro/tuxstyle) está em uso, os painéis das bordas seguem as cores, a opacidade e os cantos dele. A função que traduz o modo é um arquivo só, [segue.js](nucleo/segue.js), usado pelo script e pela prévia. Sem o TuxStyle, ou com Qt anterior ao 6.7, vale a aparência escolhida no TuxGrid.

## Números

Contados neste repositório, versão 0.5.2.

| O quê | Quantidade |
|---|---|
| QML do script | 1.096 linhas em 3 arquivos |
| Python instalado (programa de ajustes e atualizador) | 272 linhas em 2 arquivos |
| JavaScript da página de ajustes (`app.js`) | 133 linhas |
| Divisões / lugares nelas | 14 / 42 |
| Idiomas | 18 |
| Roteiros de entrada, em `testes/casos` | 9 scripts |

## Qualidade e publicação

- O [confere.py](testes/confere.py) verifica o que os ajustes aceitam, se o script só usa ajustes que existem e se os 18 idiomas estão completos.
- O [mouse.c](testes/mouse.c) simula mouse e toque em uma sessão de teste do KWin, e os roteiros em [testes/casos](testes/casos) passam por trocar, dividir, girar, arrastar e tocar.
- Segundo o [roteiro](docs/ROTEIRO.md), os 42 lugares foram testados em tela virtual na versão 0.3.0.
- [O workflow do GitHub](.github/workflows/lancar.yml) publica uma release quando a `main` recebe um número de versão novo, com o pacote `.kwinscript` e as notas do changelog.
- De hora em hora, o [atualizar.py](kwin/contents/atualizar.py) lê qual é a versão atual. Se houver uma mais nova, confere o SHA-256 e a versão dentro do pacote, e só então troca a pasta. Se algo não confere, nada muda.

## Privacidade e segurança

- Não há conta, telemetria nem dados de uso no código.
- **O que sai para a rede:** a leitura, de hora em hora, de um pequeno arquivo no GitHub Pages, e o download do pacote no GitHub quando há versão nova. O `./instalar.sh desligar` desliga o script e o timer.
- **Onde grava:** na pasta pessoal (`~/.local/share`, `~/.config`). Nunca pede root.
- As miniaturas são desenhadas pelo KWin na tela. O script não as grava nem envia.
- A página do programa de ajustes é servida só dentro da janela dele, com política de conteúdo, e não abre outros endereços. Os valores gravados são conferidos um a um.

## Limites conhecidos

- Funciona só no KDE Plasma 6 com Wayland. GNOME, X11, Hyprland e Sway estão no roteiro.
- Ainda não há pacotes rpm, deb ou Arch. A instalação é por `git clone`.
- O programa de ajustes precisa do GTK 3 e do WebKitGTK. Sem eles, mostra um aviso, e o encaixe continua funcionando.
- O teclado não é usado: o KWin não o entrega às janelas de um script, e por isso a grade de miniaturas fecha pelo X ou com um clique fora.
- Os roteiros de entrada são executados à mão, e parte dos arquivos de apoio que eles usam não está no repositório. O workflow de publicação não executa testes.
- O roteiro ainda lista o toque em uma tela de verdade como algo a testar.

## Licença e créditos

- TuxGrid: [GPL-3.0-or-later](LICENSE), © Leandro Ramos.
- Usados do sistema, não distribuídos aqui: KWin, Qt, Kirigami, Python, PyGObject, GTK e WebKitGTK.
- Fonte do site: Overpass, [SIL Open Font License 1.1](docs/fontes).
