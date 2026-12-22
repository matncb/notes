# Plano de trabalho

Este arquivo é a fonte única do plano de evolução do **Notes** (https://github.com/matncb/notes) e do seu andamento. Ele é escrito para a IA que executa o trabalho e fica em português por ser também o meio de acompanhamento do dono do projeto.

**Como executar:** leia o arquivo inteiro, encontre em "Andamento" a primeira fase `Em andamento` ou `Não iniciada` e execute-a até o fim. Execute só as fases que o dono pediu; se ele não disser quantas, faça uma e pare.

**Como retomar após uma interrupção:** confira "Progresso da fase atual", `git status` e os últimos commits. Continue do primeiro item não concluído, sem refazer o que já está pronto. Mudanças sem commit são de um passo interrompido: revise-as e conclua ou descarte.

## Andamento

| Fase | Situação | Observações |
|---|---|---|
| 0. APK Android de base compilando | Concluída | Compila com `make apk`; o dono testou e funciona normalmente |
| 1. Padrões e ferramentas de qualidade | Não iniciada | |
| 2. Validação dos padrões | Não iniciada | |
| 3. Auditoria do código atual | Não iniciada | |
| 4. Windows e Linux | Não iniciada | |
| 5. Samsung Notes | Não iniciada | |
| 6. Aba de tutoriais | Não iniciada | |
| 7. Sincronização com a nuvem | Não iniciada | |
| 8. Verificação final e entrega | Não iniciada | |

Situações possíveis: `Não iniciada`, `Em andamento`, `Concluída`, `Concluída com pendências` (descreva-as em "Pendências do dono").

### Progresso da fase atual

Ao iniciar uma fase, copie os passos dela para cá como lista de tarefas (`- [ ]`). Marque cada um no mesmo commit em que ele for concluído. Limpe a lista ao encerrar a fase. Nenhuma fase em andamento.

### Decisões tomadas

| Data | Decisão | Motivo |
|---|---|---|
| 2026-12-22 | O executor escolhe a solução de nuvem, que deve ser gratuita | Pedido do dono |
| 2026-12-22 | A documentação é atualizada em cada fase, não só no final | Evita que ela fique desatualizada e que o trabalho se acumule |
| 2026-12-22 | A nuvem é a última funcionalidade, antes apenas da verificação final | Pedido do dono |
| 2026-12-22 | O padrão de código é o que a maioria do código já segue; só se altera o que destoa | Pedido do dono; evita reescrever 158 mil linhas |
| 2026-12-22 | O app pode ser desinstalado e reinstalado; não é preciso migrar dados do dono | Ele ainda não tem notas reais no app |
| 2026-12-22 | O README é escrito para quem usa terminal mas não conhece Android, Flutter nem o projeto, e existe em inglês e português | Pedido do dono |

### Pendências do dono

Ações que só o dono pode fazer, com o passo a passo de cada uma. Nenhuma até agora.

## Contexto

Aplicativo de notas manuscritas em Flutter/Dart, hoje apenas para Android. É um fork de `ResendeGHF/notes`, que deriva do Saber (`saber-notes/saber`), e segue um caminho independente. O build roda em Docker (`make help`). Comece por `docs/ARQUITETURA.md` e `docs/COMPILACAO.md`.

### Estado inicial medido em 2026-12-22

Use estes números como ponto de partida e atualize-os ao fim de cada fase. Não podem aumentar: erros e avisos da análise estática, testes que falham, `catch` vazios e textos fixos. Não podem diminuir: testes que passam.

| Medida | Valor | O que significa |
|---|---|---|
| Teste do dono em aparelho | App funciona normalmente | É o comportamento a preservar |
| Análise estática | 0 erros em `lib/` e `test/`; no repositório todo, 28 erros, 128 avisos e 3413 informações | Os erros estão em pacotes embutidos que o app não usa |
| Testes | 93 arquivos, cerca de 640 casos | Só cerca de 45 são de widget; nenhum é visual ou de ponta a ponta |
| Testes que já falham | 33 (628 passam), em 15 arquivos; 29 em `test/components/canvas/` | Falham sem nenhuma mudança no código do app. Causa não investigada: pode ser teste desatualizado ou bug no desenho |
| Ações na interface (`onPressed`, `onTap` etc.) | Cerca de 690 | Quase nenhuma tem teste: é a maior lacuna |
| `catch` vazio em `lib/` | 194 | Falhas silenciosas; 35 em `file_manager.dart` e 23 em `vault_adapter.dart`, que gravam as notas |
| Textos fixos na interface | Cerca de 160 | Não passam pelo sistema de tradução |
| CI | Não existe | |

### Ambiente de execução

- Máquina com 12 núcleos e 16 GB de RAM, dos quais o WSL 2 enxerga só uma parte (8 GB por padrão). Veja quanto há com `free -g` antes de começar. Nunca rode duas compilações ao mesmo tempo. Com menos de 11 GB no total, também não rode o emulador junto com uma compilação.
- O emulador pode usar aceleração dentro do Docker. Já testado com `--device /dev/kvm --group-add $(stat -c %g /dev/kvm)`. Em máquinas sem `/dev/kvm`, os demais comandos devem continuar funcionando.
- Uma compilação leva cerca de 5 minutos e os testes, 2. Rode tarefas longas em segundo plano, com limite de tempo e saída em arquivo.
- Cada `make apk` cria um arquivo de 200 MB em `dist/`. Mantenha só `notes-release.apk` e o APK da última fase concluída.
- O `user.email` do git pode estar com um valor de exemplo. Se estiver, use em cada commit o mesmo e-mail dos últimos commits da `main`, com `git -c user.email=...`, sem alterar a configuração.

## Regras gerais

Valem para todas as fases.

### Autonomia

- Execute cada fase do início ao fim sem pedir intervenção. Tome as decisões técnicas e registre as importantes em "Decisões tomadas".
- Se algo depender do dono (criar conta, fornecer credencial, testar em aparelho físico), **não pare**: faça todo o resto, deixe a parte dependente pronta para ser ativada, simule o serviço externo nos testes e registre a ação em "Pendências do dono".
- Agrupe as pendências e apresente-as uma única vez, no fim da fase.
- Não contrate serviços pagos, não remova funcionalidades e não exponha dados do dono. Escolha sempre um caminho que evite isso.
- Automatize toda tarefa repetitiva: ela deve rodar com um só comando ou sozinha.

### Git

- Trabalhe na branch `feature/quality-platforms-sync`, criada a partir da `main`. Faça commits locais pequenos e descritivos.
- **O push é manual e feito pelo dono**, porque a chave SSH dele tem senha. Não tente fazer push durante a fase. No fim dela, entregue um único bloco de comandos pronto para copiar.
- Nunca faça commit ou merge na `main` sem aprovação explícita do dono. Essa é a única aprovação obrigatória do plano.
- O que depender de CI só roda depois do push. Valide localmente tudo o que for possível e registre o restante como "aguardando CI". No início da fase seguinte, confira os resultados e corrija as falhas antes de prosseguir.

### Idioma

- Em inglês, seguindo convenções internacionais: código, nomes, comentários, commits, skills, padrões, README e documentação. As exceções são este plano e o `README.pt-BR.md`.
- A interface, incluindo os tutoriais, deve existir em inglês e em português do Brasil, pelo sistema de tradução de `lib/i18n/`.
- Fale com o dono em português, em linguagem simples.

### Documentação

- Atualize a documentação **na mesma fase e, de preferência, no mesmo commit** da mudança que a afeta.
- O README é para quem está à vontade com computador e terminal, mas não conhece Android, Flutter nem este projeto, como um desenvolvedor de outra área ou um estudante. Seja claro e conciso; detalhes ficam em `docs/`.
- Mantenha o README em inglês (`README.md`) e em português (`README.pt-BR.md`), com o mesmo conteúdo e um link entre eles.
- Todo comando ou recurso novo deve ser explicado nos dois.
- Nenhuma fase termina com README, documentação, instruções para IA ou este plano desatualizados.

### Segurança dos dados

- O dono ainda não tem notas reais no app, então por enquanto ele pode ser reinstalado. Quando ele avisar que começou a usá-lo de verdade, registre a data em "Decisões tomadas"; a partir daí, nenhuma mudança pode tornar notas antigas ilegíveis.
- Nunca coloque chaves, senhas ou tokens no repositório.
- Mudança no formato das notas só com necessidade real. Um teste automático cria, salva e reabre notas com todos os tipos de conteúdo e confirma que nada se perdeu.
- A gravação de uma nota deve resistir a fechamento forçado, falta de bateria e disco cheio: ou fica a versão nova completa, ou a anterior intacta.

### Honestidade

- Só afirme que algo funciona depois de testar. Informe o que foi testado, como e com qual resultado.
- Se algo não puder ser testado no ambiente, diga isso e escreva um roteiro de teste manual.
- Não desative, remova ou enfraqueça testes e regras para fazê-los passar. Há duas exceções, sempre registradas: regra de estilo que contraria a maioria do código e teste comprovadamente desatualizado, que deve ser corrigido, não apagado.

### Prevenção de bugs

- **Mudanças pequenas:** um assunto por commit. Todo commit de código passa nas verificações rápidas (análise estática e testes relacionados). As completas (todos os testes, compilação e uso automático do app) rodam ao fim de cada passo da fase. Se algo quebrar, corrija ou reverta antes de continuar; nunca empilhe mudanças sobre uma base quebrada.
- **Teste antes de mexer:** se a parte a alterar não tem teste, primeiro registre o comportamento atual em um teste e só depois altere.
- **Bug primeiro vira teste:** escreva um teste que falha por causa do bug, corrija e confirme que ele passa.
- **Sem reescritas:** não reescreva módulos que funcionam. Divida arquivos grandes, como `editor.dart`, só quando for necessário para uma correção ou funcionalidade, e aos poucos.
- **Dependências:** não atualize pacotes, Flutter ou ferramentas em massa. Atualize um por vez, com motivo registrado e todos os testes passando.
- **Falhas visíveis:** é proibido criar `catch` vazio. Todo erro é tratado, registrado no log ou mostrado ao usuário. Falha ao salvar uma nota sempre avisa o usuário.
- **Revisão independente:** antes de encerrar uma fase, um agente sem o contexto da implementação revisa todas as mudanças dela, procurando bugs, regressões e perda de dados. Corrija o que ele confirmar.
- **Só o necessário:** antes de criar arquivo, ferramenta, regra ou abstração, confirme que ela evita um problema real deste projeto. Prefira usar o que já existe.
- **Limite de tentativas:** após três tentativas fracassadas de resolver o mesmo problema, reverta para o último estado bom, registre o que foi tentado e siga com o que não depende dele.
- **Pontos de retorno:** ao fim de cada fase, crie a tag local `phase-N-done`.
- **Celular e tablet reais:** o que só um aparelho físico mostra (sensação e atraso da caneta, rejeição da palma, desempenho) vira um roteiro de teste de até 10 minutos para o dono em cada fase. Não bloqueie o trabalho por ele, mas corrija os problemas relatados antes de iniciar outra fase.

### Encerramento de cada fase

Uma fase só termina quando todos os itens forem cumpridos:

1. Os critérios de "Pronto quando" da fase foram atendidos.
2. As verificações, os testes e a compilação das plataformas já suportadas passam, e nenhuma medida do estado inicial piorou.
3. A revisão independente foi feita, e os problemas confirmados foram corrigidos.
4. A documentação foi atualizada.
5. "Andamento", "Decisões tomadas" e "Pendências do dono" foram atualizados neste arquivo.
6. Tudo está em commits locais, com a tag da fase.
7. O dono recebeu um resumo curto, o roteiro de teste em aparelho, as pendências dele e o comando de push.

## Fase 1: Padrões e ferramentas de qualidade

**Objetivo:** permitir que qualquer IA trabalhe neste projeto produzindo código e documentação consistentes e com o mínimo de erros.

1. Leia o projeto e entenda sua arquitetura.
2. Liste tudo o que um projeto bem estruturado para desenvolvimento com IA deve ter. Compare com o que existe e implemente o que falta.
3. Inclua, no mínimo:
   - **Instruções para IA:** arquivo principal (como `CLAUDE.md`) com arquitetura, comandos, regras e restrições.
   - **Skills:** poucas e curtas, só para tarefas recorrentes que tenham passos próprios deste projeto, como corrigir bug, testar interface, documentar e gerar versão. Não crie uma skill que apenas repita o `CLAUDE.md` ou algo que a IA já faz bem.
   - **Integrações MCP:** avalie ferramentas úteis e gratuitas, incluindo o SonarQube. Confirme se cada uma suporta Dart/Flutter, configure só as que fizerem algo que a análise estática e os testes não fazem, de preferência em Docker. Justifique cada descarte em uma linha.
   - **Padrões de código:** descreva o que já existe, seguindo "Como definir o padrão de código", abaixo. Não invente um padrão novo.
   - **Padrões de documentação:** estrutura, formato, conteúdo obrigatório e quando atualizar.
   - **Protocolo de testes:** unitários, de widget, de integração, de regressão visual e de desempenho, com o que cada mudança precisa testar.
   - **Verificações automáticas:** formatação, análise estática, testes e compilação, com um só comando local e também em CI. Crie duas versões: rápida e completa. As falhas de teste já conhecidas ficam em uma lista pelo nome; qualquer falha nova reprova. A CI usa o plano gratuito do GitHub Actions e não recebe a chave de assinatura: o APK gerado lá serve só para conferência, não para uso.
4. Crie um protocolo específico para **erros de interface**, que detecte:
   - botões que não respondem ou executam a ação errada;
   - elementos fora do lugar, cortados, sobrepostos ou inacessíveis;
   - problemas em celular, tablet e computador, em retrato e paisagem, nos temas claro e escuro, com fonte ampliada e nos dois idiomas.
5. Monte o **ambiente que abre e usa o aplicativo de verdade**, sem intervenção humana e com um só comando em Docker:
   - prefira um emulador Android; esta máquina tem `/dev/kvm`. Ele precisa de uma compilação x86-64 separada, só para testes, porque hoje o app só inclui ARM. O APK de uso continua como está. Se não for viável, use o app para Linux com tela virtual (`xvfb`), antecipando da Fase 4 apenas o necessário;
   - percorra todas as telas em celular e tablet. As demais configurações do item 4 são testadas em combinações representativas, não em todas as possíveis;
   - acione os controles e verifique o **resultado** da ação, não só a ausência de erro. Comece pelo editor, pelos arquivos e pelo cofre;
   - capture imagens das telas para comparação automática e **olhe as imagens**, pois um elemento feio ou fora do lugar pode não gerar erro;
   - simule traços de caneta e toque: escrever, apagar, desfazer, selecionar, dar zoom, salvar, fechar e reabrir;
   - gere um inventário de telas e controles com o que já tem teste. Controle novo ou alterado precisa de teste; os antigos são cobertos aos poucos, até a Fase 8.
6. Crie testes de proteção para o que já funciona, antes de qualquer correção: criar, salvar, reabrir, importar, exportar, cofre e backup. Registre também o desempenho atual do desenho e da abertura de notas grandes.
7. Registre a **regra permanente do README** nas instruções para IA (`CLAUDE.md`), nos padrões de documentação e na skill de documentação. Ela vale para todo trabalho futuro, mesmo depois deste plano:
   - **Quando atualizar:** sempre que uma mudança afetar o que o README descreve, como funcionalidades, comandos, requisitos, instalação, plataformas ou erros comuns. A atualização faz parte da própria mudança, que não está concluída sem ela.
   - **Para quem escrever:** uma pessoa à vontade com computador e terminal, mas que não conhece Android, Flutter nem este projeto. Explique em uma frase os conceitos específicos dessas áreas (como a chave de assinatura), para que serve cada comando e quando ele importa. Não explique o básico de terminal, git ou instalação de programas; aponte para a documentação oficial. Seja conciso.
   - **Como conferir:** inclua a pergunta "o README precisa mudar?" na lista de revisão de toda mudança e no modelo de pull request. Automatize o que for possível, como falhar se um comando do `Makefile` não estiver no README, se houver links quebrados ou se as versões em inglês e português tiverem seções diferentes.
   - **Como validar:** siga os passos do README exatamente como escritos, sem usar conhecimento que não esteja nele.
8. Renomeie o README atual para `README.pt-BR.md`, crie a versão em inglês em `README.md` e traduza para o inglês o restante da documentação em português, exceto este plano. Traduza também os comentários e as mensagens de `Makefile`, `compose.yaml` e `docker/`. Atualize todos os links e as referências, inclusive as deste plano, aos arquivos renomeados.

### Como definir o padrão de código

1. Meça como o código de `lib/` faz hoje: nomes, imports, organização, estado, erros, logs, comentários e testes.
2. O que a **maioria** faz é o padrão. Documente-o com exemplos reais do projeto.
3. Só o que destoa da maioria será alterado, na Fase 3.
4. Se uma regra do `analysis_options.yaml` contraria a maioria do código, mude a regra, não o código.
5. A maioria não vale quando a prática causa bugs, como o `catch` vazio. Nesse caso, defina a prática correta e registre o motivo.
6. Sem maioria clara, escolha a opção que exige menos mudanças.

Medições de 2026-12-22 em `lib/`, como ponto de partida:

| Aspecto | O que o código faz hoje | Padrão |
|---|---|---|
| Imports internos | 1039 com `package:saber/`, 6 relativos | `package:` |
| Texto entre aspas | Cerca de 98% com aspas simples | Aspas simples |
| Nomes de arquivos | Todos em `snake_case`, menos 5 | `snake_case` |
| Estado | `StatefulWidget`, `ValueNotifier` e `stows`; nenhuma biblioteca de estado | Manter; não introduzir biblioteca |
| Logs | 60 `Logger`, 14 `print` | `Logger` |
| Licença no topo do arquivo | 285 de 289 com SPDX | SPDX em todos |
| Formatação | `dart format` alteraria 263 de 387 arquivos | Não formatar tudo de uma vez: formate só os arquivos alterados, em commit separado |
| `omit_obvious_property_types` e `unnecessary_breaks` | 685 e 267 ocorrências contrárias às regras | Meça os dois estilos e desligue a regra se a maioria a contrariar |

**Pronto quando:** todos os itens existirem no repositório, estiverem documentados, o aplicativo for aberto e usado automaticamente, e as verificações rodarem com um só comando. A regra do README deve estar nos três lugares indicados e ter verificação automática.

## Fase 2: Validação dos padrões

**Objetivo:** provar que as instruções da Fase 1 funcionam na prática.

1. Revise tudo em busca de contradições, ambiguidades, lacunas e comandos que não funcionam.
2. Execute todos os comandos documentados.
3. Usando somente as instruções registradas, realize pelo menos uma tarefa pequena de código, uma de interface e uma de documentação. Se possível, use um agente sem o contexto da conversa.
4. Em uma cópia descartável do repositório (`git worktree`), que nunca entra na branch de trabalho, introduza erros de propósito, como um botão sem ação, um elemento sobreposto, uma nota salva pela metade, um erro silencioso e um comando novo ausente do README, e confirme que as verificações os detectam. Depois, apague a cópia.
5. Corrija as instruções e repita, no máximo três vezes. Registre o que restar.

**Pronto quando:** as tarefas de teste cumprirem os padrões sem orientação extra e os erros propositais forem detectados.

## Fase 3: Auditoria do código atual

**Objetivo:** adequar o código existente aos padrões e corrigir seus erros.

1. Registre o estado inicial: compilação, testes, análise estática e problemas conhecidos. Para cada teste que já falhava, descubra se o errado é o teste ou o app, usando o comportamento no app como referência, e corrija o que estiver errado. Ao corrigir cada uma, retire-a da lista de falhas conhecidas da Fase 1.
2. Comece pelo que pode causar perda de notas: `file_manager.dart`, `vault_adapter.dart`, backup e salvamento do editor. Analise ali cada `catch` vazio.
3. Procure bugs, imprecisões, falhas de segurança, riscos de perda de dados, problemas de desempenho e defeitos de interface em todo o código. Divida `lib/` em módulos, registre quais já foram revisados e passe por cada um uma vez.
4. Registre cada problema com local, gravidade, situação e como reproduzir. Confirme que é real antes de corrigir: suspeita sem reprodução ou prova no código não justifica mudança.
5. Corrija por ordem de gravidade. Cada bug corrigido deve ganhar um teste que o reproduza, sempre que viável.
6. Adeque o código aos padrões sem alterar o comportamento, em etapas separadas:
   1. o que destoa do padrão da maioria, com correções automáticas quando forem seguras, uma regra por commit;
   2. avisos da análise estática;
   3. textos fixos para o sistema de tradução;
   4. mudanças de estrutura, só onde houver testes e benefício claro. O restante fica registrado como dívida técnica, com a regra de adequar cada parte quando ela for alterada.
7. Separe refatorações e correções em commits diferentes.

**Pronto quando:** todos os módulos tiverem sido revisados, as verificações passarem e todos os problemas encontrados estiverem corrigidos ou registrados com justificativa.

## Fase 4: Windows e Linux

**Objetivo:** o mesmo aplicativo deve funcionar em Android, Windows e Linux.

1. Identifique o que depende do Android: código nativo, plugins, permissões, caminhos de arquivos e gestos.
2. Adicione as duas plataformas sem alterar o comportamento no Android: rode os testes do Android a cada etapa. Onde um recurso não existir, implemente uma alternativa. Se for impossível, faça o aplicativo informar isso claramente, sem falhar.
3. Adapte a interface para mouse, teclado, atalhos, caneta e janelas redimensionáveis.
4. Garanta que uma nota criada em uma plataforma abra corretamente nas outras.
5. Automatize a compilação e a geração dos instaláveis. O Linux deve usar o Docker existente. O Windows precisa ser compilado em Windows: use CI gratuita, como o GitHub Actions, ou alternativa equivalente.

**Pronto quando:** Android e Linux compilarem e passarem nos testes localmente, a compilação do Windows estiver automatizada (confirmada após o push) e houver uma tabela documentada dos recursos de cada plataforma.

## Fase 5: Samsung Notes

**Objetivo:** facilitar a migração do Samsung Notes para este aplicativo e, se possível, usar os dois de forma sincronizada.

O aplicativo já importa arquivos `.sdocx` (veja `lib/data/samsung_notes/`).

Há um arquivo real de exemplo em `test/` (`Over_the_Horizon_261010_011234.sdocx`). Se ele não cobrir algum tipo de conteúdo, peça em "Pendências do dono" que ele exporte uma nota com esse conteúdo e siga com o que há. Não afirme suporte ao que não foi testado com um arquivo real.

1. Avalie o que a importação atual preserva e perde: traços, cores, texto, imagens, PDFs, áudio, pastas e datas.
2. Crie um assistente de migração simples que importe muitas notas de uma vez, mostre o progresso, evite duplicatas e apresente um relatório final do que foi ou não convertido. Nunca altere os arquivos originais.
3. Investigue se a sincronização entre os dois aplicativos é tecnicamente possível, em uma ou nas duas direções.
   - Se for, implemente a opção mais segura.
   - Se não for, explique o motivo com evidências e implemente a melhor alternativa, como importar automaticamente os arquivos novos ou alterados de uma pasta.

**Pronto quando:** for possível migrar várias notas em poucos toques, com um relatório claro, e a viabilidade da sincronização estiver documentada.

## Fase 6: Aba de tutoriais

**Objetivo:** permitir que qualquer pessoa, mesmo sem experiência, aprenda a usar todo o aplicativo de forma simples e rápida.

1. Faça um inventário de **todas** as funcionalidades a partir do código, incluindo as criadas nas fases anteriores.
2. Crie uma aba de tutoriais dentro do aplicativo, com:
   - um tutorial claro e detalhado por funcionalidade: para que serve, como acessar, passo a passo e dicas;
   - imagens, animações ou demonstrações interativas quando ajudarem;
   - organização por categorias, busca e um guia de primeiros passos;
   - visual bonito, consistente com o aplicativo e adaptado a celular, tablet e computador;
   - funcionamento offline.
3. Crie uma verificação automática que compare o inventário com os tutoriais e falhe se alguma funcionalidade ficar sem tutorial.
4. Execute os passos de cada tutorial no aplicativo real, pelo ambiente da Fase 1, e corrija o que não corresponder.

**Pronto quando:** 100% das funcionalidades do inventário tiverem tutorial verificado, nos dois idiomas.

## Fase 7: Sincronização com a nuvem

**Objetivo:** se o tablet quebrar, for perdido ou roubado, o dono deve conseguir recuperar as notas em outro aparelho.

1. Estude como o Saber original sincroniza e o que ainda resta disso neste código.
2. Compare as soluções **gratuitas** e escolha a melhor sem consultar o dono. Verifique na documentação oficial, na data da execução, preço, espaço e limites. Critérios, em ordem:
   1. segurança contra perda de dados;
   2. gratuidade permanente, sem cartão e sem período de teste;
   3. pouca configuração para o usuário;
   4. espaço suficiente para notas com PDFs e imagens;
   5. funcionamento em Android, Windows e Linux;
   6. privacidade e independência de um único fornecedor.
3. Registre a comparação e o motivo da escolha. Isole o provedor atrás de uma interface, para que possa ser trocado.
4. A solução deve:
   - sincronizar automaticamente em segundo plano, sem travar a escrita;
   - funcionar offline e enviar as alterações quando houver conexão;
   - preservar as duas versões em caso de conflito, sem sobrescrever em silêncio;
   - manter histórico ou lixeira, para que uma exclusão ou um arquivo corrompido não elimine a única cópia;
   - verificar a integridade dos arquivos e retomar envios interrompidos;
   - proteger os dados, inclusive os do cofre criptografado;
   - mostrar com clareza a última sincronização, o que está pendente e os erros;
   - avisar antes que o espaço gratuito acabe;
   - nunca propagar uma perda: se o aparelho estiver vazio, corrompido ou com muitas exclusões repentinas, parar e perguntar antes de alterar a nuvem;
   - vir desligada por padrão e fazer uma cópia local de segurança antes da primeira sincronização;
   - restaurar tudo em um aparelho novo com poucos passos.
5. Teste, contra um servidor simulado ou local em Docker, queda de conexão, fechamento durante o envio, conflito entre aparelhos, falta de espaço, credencial expirada e restauração completa.
6. Documente os limites da proteção, como alterações offline ainda não enviadas, e o que acontece se a senha do cofre for esquecida.
7. Se for preciso criar conta ou credencial, registre o passo a passo em "Pendências do dono".
8. Crie os tutoriais da sincronização na aba feita na Fase 6, inclusive como restaurar as notas em um aparelho novo.

**Pronto quando:** os tutoriais existirem e um teste de ponta a ponta apagar os dados locais, restaurar tudo do servidor de teste e confirmar que as notas são idênticas. O teste com a conta real entra nas pendências.

## Fase 8: Verificação final e entrega

1. Revise o README e toda a documentação em busca de falhas e inconsistências entre as fases.
2. Execute todas as verificações e os testes a partir de um clone limpo do repositório.
3. Compile as versões de Android e Linux e confira a de Windows na CI. Se o push ainda não foi feito, registre-a como "aguardando CI" e entregue o restante. No Android, teste a instalação limpa e a atualização por cima da fase anterior.
4. Aplique o protocolo de interface da Fase 1 a todas as telas: cada botão, menu, diálogo e gesto deve funcionar e estar no lugar correto.
5. Entregue ao dono:
   - um resumo do que mudou em cada fase;
   - os resultados dos testes e das compilações;
   - as limitações e pendências conhecidas;
   - onde baixar cada versão e um roteiro curto de teste;
   - o comando de push e o link para abrir o pull request para a `main`.
6. **Pare e aguarde a aprovação do dono.** Só faça o merge na `main` depois que ele aprovar explicitamente.
