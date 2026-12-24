# TidyMeter Mac Cleaner

[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Português**

[Baixar a versão estável mais recente (ZIP)](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip) · [Notas da versão](https://github.com/yernsun/mac-cleaner/releases/latest) · [Linha de comando](#linha-de-comando-e-json) · [Perguntas frequentes](#perguntas-frequentes)

**O TidyMeter é um app gratuito e de código aberto para analisar o espaço em disco e planejar a limpeza do Mac.** Ele organiza pastas e arquivos grandes por espaço ocupado, verifica caches de navegadores e ferramentas de desenvolvimento e identifica downloads duplicados. Clique na lupa ao lado de um resultado para conferir o item no Finder.

**Código aberto · Sem anúncios · Sem telemetria · Sem serviços em segundo plano**

O TidyMeter funciona em modo somente leitura. Não move nem apaga arquivos, não esvazia o Lixo e não envia os resultados. A análise é feita no Mac, sem cadastro. Você pode [examinar o código-fonte](Sources), [conferir como o app é compilado](.github/workflows/build.yml) ou compilá-lo no seu Mac.

![TidyMeter Mac Cleaner em português com os caches do Chrome, npm, VS Code, Homebrew e pip ordenados por espaço ocupado no macOS](docs/images/tidymeter-mac-cleaner-pt.png)

*As imagens usam dados fictícios. Os tamanhos são exemplos e não indicam quanto espaço você vai liberar.*

## O que é executado no Mac?

| Recurso | O que você pode verificar |
| --- | --- |
| Código aberto | O [script de compilação](build.sh) compila os arquivos Swift de [Sources](Sources) com o SDK do macOS. Não instala pacotes de terceiros nem SDKs de publicidade. |
| Análise local | A [análise de pastas](Sources/TreeWalk.swift) lê metadados do sistema de arquivos. A [verificação de Downloads](Sources/Downloads.swift) lê arquivos de mesmo tamanho para comparar seus hashes e usa `/usr/bin/hdiutil info -plist` para identificar imagens montadas. |
| Sem rastreamento | O app não inclui ferramentas de análise de uso, anúncios, contas, serviços que aceitem comandos remotos ou atualizações automáticas. Consulte o [ponto de entrada](Sources/main.swift) e as [ações do Finder](Sources/App.swift). |
| Sem histórico de análises | Os resultados e o idioma escolhido na barra de ferramentas ficam na memória durante a sessão. A [interface de linha de comando](Sources/CLI.swift) usa a saída padrão. Salvar um relatório é opcional. |
| Sem processos residentes | O app não instala itens de início de sessão, auxiliares privilegiados, agentes ou serviços em segundo plano. Use ⌘Q para encerrar a sessão. |

## Como instalar o TidyMeter

| Requisito | Detalhes |
| --- | --- |
| macOS | 13 Ventura ou posterior |
| Hardware | Macs com chip da Apple ou processador Intel no mesmo app Universal 2 |
| Idiomas | Português, alemão, chinês simplificado, chinês tradicional, espanhol, francês, inglês e japonês |
| Licença | [Apache 2.0](LICENSE) |

### Baixar o app para Mac

1. [Baixe a versão estável mais recente do TidyMeter (ZIP)](https://github.com/yernsun/mac-cleaner/releases/latest/download/TidyMeter-Mac-Cleaner-universal.zip). Não é preciso entrar no GitHub.
2. Para verificar o arquivo, baixe [SHA256SUMS](https://github.com/yernsun/mac-cleaner/releases/latest/download/SHA256SUMS) na [página da mesma versão](https://github.com/yernsun/mac-cleaner/releases/latest). Na pasta que contém os dois arquivos, execute `shasum -a 256 -c SHA256SUMS`.
3. Descompacte o arquivo e mova `TidyMeter Mac Cleaner.app` para a pasta Aplicativos.

A versão `v1.2.0` e as compilações locais com as configurações padrão usam assinatura ad hoc e não passaram pela notarização da Apple. O macOS pode bloquear a cópia baixada. Depois que os responsáveis pelo projeto configurarem as credenciais da Apple, as próximas versões serão assinadas com um certificado Developer ID e enviadas à Apple para notarização. Consulte as [notas da versão](https://github.com/yernsun/mac-cleaner/releases) para confirmar se a versão que você vai baixar foi notarizada. Você também pode compilar o app a partir do código-fonte.

### Compilar a partir do código-fonte

Em um Mac com Xcode e o compilador Swift instalados, execute os comandos a seguir.

```bash
git clone https://github.com/yernsun/mac-cleaner.git
cd mac-cleaner
./build.sh
./test.sh "dist/TidyMeter Mac Cleaner.app"
open "dist/TidyMeter Mac Cleaner.app"
```

O [fluxo do GitHub Actions](.github/workflows/build.yml) compila o app para as duas arquiteturas a cada push, em pull requests para `main` ou quando acionado manualmente. O fluxo extrai o app do ZIP, verifica a assinatura e executa os testes. O envio de uma tag `vX.Y.Z` que corresponda à versão em `Resources/Info.plist` aciona automaticamente a compilação, os testes e a publicação no GitHub Releases. Os mantenedores precisam [configurar as credenciais da Apple](docs/NOTARIZATION.md) antes de enviar a tag. Se a assinatura ou a notarização falhar, o fluxo interrompe a publicação da versão correspondente.

## Como liberar espaço no Mac

Comece com a **Análise rápida** (⌘R). Ela verifica locais conhecidos de caches e dados de apps, além dos arquivos na raiz da pasta Downloads. Para uma visão mais ampla, clique em **Analisar pasta pessoal**. Para investigar um projeto, use **Escolher pasta** (⌘O).

| O que procurar | Onde encontrar | O que verificar |
| --- | --- | --- |
| Caches do navegador e de ferramentas de desenvolvimento | **Caches** | Confira Chrome, npm, pip, uv, Homebrew e Xcode. Prefira os recursos de limpeza do próprio app e guarde os pacotes necessários para uso offline. |
| Instaladores antigos | **DMGs não montados** | Confirme que a instalação terminou e que a imagem de disco não contém arquivos sem outra cópia. |
| Downloads duplicados | **Duplicados** | Abra o original sugerido antes de selecionar as cópias extras no Finder. |
| Pastas e arquivos grandes | **Pastas** e **Arquivos grandes** | Explore uma pasta ou veja os arquivos que ocupam pelo menos 100 MB em toda a árvore analisada. |
| Discos do Docker, modelos de IA locais e backups | **Revisar com cuidado** | Confira as dependências e as opções de restauração. Esses itens ficam fora do total da revisão prioritária. |

Se um projeto cresceu após uma compilação, escolha a pasta do projeto, abra a maior subpasta e clique na lupa para localizar um item no Finder. Depois de arquivar ou remover os arquivos por conta própria, clique em **Analisar novamente** para medir a diferença.

## Como funciona a busca de arquivos duplicados?

A análise rápida agrupa os arquivos locais de mesmo tamanho com pelo menos 1 MB na raiz da pasta Downloads. Em seguida, compara os hashes SHA-256. O TidyMeter sugere uma cópia para manter e lista as demais. **Selecionar no Finder** seleciona apenas as cópias extras exibidas. Verifique os nomes e a finalidade de cada arquivo antes de decidir o que remover.

![Busca de duplicados no modo escuro do TidyMeter com exemplos de downloads repetidos, originais sugeridos e tamanhos dos arquivos](docs/images/tidymeter-duplicate-finder-pt.png)

A busca ignora imagens de disco com a extensão `.dmg`, arquivos com links físicos e arquivos disponíveis apenas na nuvem. A análise de pastas mede tamanhos e não busca duplicados no disco inteiro.

## Linha de comando e JSON

A interface de linha de comando faz parte do app. Os exemplos a seguir usam uma compilação local a partir da raiz do repositório.

```bash
tidymeter="./dist/TidyMeter Mac Cleaner.app/Contents/MacOS/TidyMeter"

# Verificar caches, imagens de disco não montadas e downloads duplicados.
"$tidymeter" --quick --lang pt

# Listar as maiores pastas e os maiores arquivos em Documentos.
"$tidymeter" --scan "$HOME/Documents"

# Salvar um relatório em JSON.
"$tidymeter" --scan "$HOME/Downloads" --json > downloads.json
```

Os dois comandos aceitam `--json` e `--lang system|en|zh-Hans|zh-Hant|ja|de|fr|es|pt`. Por padrão, o app segue o idioma do sistema. No menu do globo, você pode mudar o idioma da sessão sem repetir a análise. A linha de comando usa o idioma do sistema, a menos que você passe `--lang`. As opções `pt-BR` e `pt-PT` usam a mesma tradução, com vocabulário do português do Brasil.

- A saída em texto da análise de pastas lista até 25 pastas e 25 arquivos. O JSON inclui todos os itens que atingem o limite de exibição de 100 MB, com tamanhos em bytes.
- Na análise rápida, as chaves de `items` são `cache`, `image`, `duplicate` e `review` em todos os idiomas.
- Os relatórios JSON podem conter nomes de arquivos e caminhos completos. Revise-os antes de compartilhar.

## Perguntas frequentes

### O TidyMeter é gratuito?

Sim. O TidyMeter é uma ferramenta gratuita para analisar o uso do disco e planejar a limpeza manual do Mac. O código é distribuído sob a licença Apache 2.0. Não há plano pago nem compras dentro do app.

### Como verificar se há uma porta dos fundos ou atividade de rede oculta?

Examine o [código do app](Sources) e o [fluxo de compilação](.github/workflows/build.yml) no commit que pretende usar. O app não inclui um cliente de rede nem um mecanismo para baixar código remoto. Para conferir a integridade do ZIP, use o arquivo `SHA256SUMS` da mesma versão no [GitHub Releases](https://github.com/yernsun/mac-cleaner/releases/latest). O comando `shasum -a 256 -c SHA256SUMS` verifica apenas esse ZIP. Outra opção é compilar diretamente o código que você examinou.

### Como desinstalar o TidyMeter?

Encerre o app e mova `TidyMeter Mac Cleaner.app` para o Lixo. Não há serviços auxiliares nem bancos de dados de análises para remover. Apague separadamente o ZIP e os relatórios que salvou, se não precisar mais deles. O macOS pode manter registros de janelas, permissões e diagnósticos.

### O TidyMeter apaga arquivos desnecessários automaticamente?

Não. Ele mostra o que ocupa espaço e localiza os itens no Finder. Você decide quando limpar o cache de um navegador, remover um instalador ou esvaziar o Lixo.

### Por que o total de uma pasta é maior que a soma dos arquivos visíveis?

O total inclui itens menores que 100 MB. Cada pasta já inclui suas subpastas, portanto somar níveis diferentes conta o mesmo espaço mais de uma vez. A análise mede blocos alocados no disco, permanece no mesmo volume, ignora os destinos de links simbólicos e conta cada arquivo com links físicos uma única vez por análise.

### Por que o espaço livre aumentou menos que o tamanho dos arquivos removidos?

Arquivos no Lixo, blocos compartilhados do APFS e instantâneos locais ainda podem ocupar espaço. A estimativa de espaço disponível do macOS já inclui o espaço livre. Consulte os guias da Apple sobre [capacidade do disco](https://support.apple.com/guide/disk-utility/dskutl1005/mac) e [instantâneos locais do Time Machine](https://support.apple.com/en-us/102154).

### Por que algumas pastas só permitem leitura parcial?

As permissões do macOS, as pastas offline e os arquivos que mudam durante a análise podem limitar os resultados. Abra **Detalhes da análise** para ver os caminhos ignorados. O Terminal e a interface gráfica podem ter permissões diferentes. **Verificar Lixo** considera apenas o Lixo da pasta pessoal do usuário atual.

## Desenvolvimento

O TidyMeter usa Swift e SwiftUI. As traduções e os pedidos de permissão ficam em [Resources](Resources). Os testes verificam as chaves de tradução, os marcadores de formato, a saída da linha de comando e o cálculo do espaço em disco. Para gerar as imagens no macOS, execute `./Tools/screenshots.sh`. O gerador usa [dados fictícios](Tools/Preview.swift) e as próprias telas SwiftUI do app.
