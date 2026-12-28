# Evidências da versão 0.1

**Ambiente:** Windows 11 Pro x64, Intel Core Ultra 7 258V, Intel Arc 140V, 32 GB, tela de 2880×1800 a 60 Hz. Godot 4.8 estável. 27/12/2026.

“Automático” é o executor de testes sem janela. “EXE” é o jogo extraído do ZIP numa pasta fora do projeto, recebendo teclas de verdade na própria janela.

## Resultados

| Área | Prova | Esperado | Observado | Status |
|---|---|---|---|---|
| Inicialização | Importar o pacote de fontes em pasta limpa e rodar `estrutura` | Sem erro | ZIP de fontes extraído, importado em 7 s, 10 de 10 | APROVADO |
| Inicialização | Todos os recursos carregam | 100% | Todos, sem erro de script | APROVADO |
| Navegação | Título → jogo → créditos → feira, por teclado | Controle devolvido | Devolvido, nos dois finais | APROVADO |
| Movimento | Pulo variável | Toque curto menor | 47 px segurando, 18 px no toque | APROVADO |
| Movimento | Tolerância na borda e memória do pulo | 0,10 s e 0,12 s | Aceita 1 e 3 quadros, recusa 9; aceita a 14 px, recusa a 90 px | APROVADO |
| Movimento | Paredes, teto baixo, quina, prancha | Sem atravessar nem prender | Quina desvia com 3 px e bloqueia com 9 px | APROVADO |
| Movimento | Dash diagonal | Mesma distância | 54,1 / 54,0 / 53,8 px | APROVADO |
| Movimento | Telhas que cedem | Aviso antes da queda | 40 quadros de aviso; voltam ao lugar | APROVADO |
| Movimento | Laço com parede no caminho | Recusa | Recusa | APROVADO |
| Movimento | 30, 60 e 120 FPS | Mesma trajetória | Trajetória idêntica em 26 pontos | APROVADO |
| Salas | Partida inteira com comandos normais | Sem teleporte nem proteção | 12 salas, 3 min 16 s, nenhuma repetição | APROVADO |
| Salas | Passagens de volta e entradas | Ida e volta, sem dano ao chegar | 10 passagens nos dois sentidos; toda entrada segura por 2,5 s | APROVADO |
| Moradores | Seis conversas, antes e depois da água | Devolvem o controle | 14 conversas | APROVADO |
| Moradores | Teclado e controle na mesma fala, pular, retomar, dois moradores juntos | Uma conversa por vez | Certo; controle por eventos simulados | APROVADO |
| Missão | Pedido antes, matriz antes, missão ignorada | Chapéu uma vez; final muda | Certo; chapéu mantido após recarregar | APROVADO |
| Missão | Compra do remendo | Só com moeda, uma vez | 1 troca em 5 conversas | APROVADO |
| Inimigos | Cada família acerta um ataque | Um coração | 8 → 6 meios corações | APROVADO |
| Chefe | Três etapas, cair em cada uma e repetir | Uma marca por abertura; sem projétil órfão | Certo; controle volta em 0,50 s (tempo simulado) | APROVADO |
| Chefe | Sair antes da trava e voltar | Vitória guardada | Trava disponível | APROVADO |
| Saves | Arquivo cortado, cópia boa, versão antiga e futura | Nunca perde progresso | Recupera a cópia; guarda o arquivo ruim | APROVADO |
| Saves | Reabrir em outro processo (EXE) | Continuar funciona | Voltou à sala 01A | APROVADO |
| Configurações | Vídeo desfaz sozinho | 12 s | 12,0 s | APROVADO |
| Configurações | Remapear com conflito, Esc, restaurar | Recusa e restaura | Certo | APROVADO |
| Telas (EXE) | 1280×720, 1366×768, 1920×1080, tela cheia | Pixel inteiro | Certo; bordas pretas em 1366×768 e em 2880×1800, próprias da escala inteira | APROVADO |
| Som | Emenda dos loops em duas voltas | Sem estalo | Salto na emenda dentro da faixa normal de cada faixa | APROVADO, por medida |
| Som (EXE) | O jogo entrega som ao Windows | Pico acima de zero | 0,29 no título e 0,50 no jogo | APROVADO, por medida |
| Efeitos | Doze ligados e desligados | Diferença visível | Ver EFEITOS.md | APROVADO |
| Distribuição | Ícone e versão do EXE | Presentes | Presentes, 0.1.0.0 | APROVADO |
| Desempenho (EXE) | FPS a 1920×1080, sem sincronia | 60 ou mais | Tabela abaixo | APROVADO |

### Desempenho

| Sala | Efeitos completos (mediana / mínimo) | Econômicos (mediana / mínimo) |
|---|---|---|
| 01B | 307 / 300 | não medido |
| 02A | 290 / 284 | 318 / 308 |
| 03D | 300 / 299 | 320 / 297 |

Leituras de 3 a 4 segundos por caso, com Severino parado na entrada da sala. Com sincronia ligada, uma única leitura de 60 FPS. Servem para mostrar folga, não como teste de resistência.

## Falhas encontradas e corrigidas

| Falha | Correção | Reteste |
|---|---|---|
| Shaders de personagem e folhagem escureciam a cor duas vezes | Cor de modulação separada da textura | APROVADO |
| Comando do lenço se perdia durante a recarga do chicote | Memória de 0,10 s | APROVADO |
| Shader de metal com amostrador inválido no renderizador Compatibility | Leituras feitas direto no fragmento | APROVADO |
| Ponteiro parado sobre o menu roubava a seleção inicial (visto no EXE) | Só o movimento do ponteiro seleciona | APROVADO |
| Caixa de conversa cobria os personagens (visto no EXE) | A caixa sobe quando eles estão embaixo | APROVADO |
| “m” parecia “rn” (visto no EXE) | Letra redesenhada | APROVADO |
| Preferências incompletas geravam avisos | Valor padrão silencioso | APROVADO |

## Não executado

| Prova | Motivo |
|---|---|
| Partida completa por uma pessoa | Tudo foi jogado por robô e por teclas enviadas à janela. Dificuldade, ritmo e diversão não foram avaliados. |
| Controle físico | Só eventos simulados de botão. |
| Audição da trilha e dos efeitos | Afinação, volume e emendas foram medidos; ninguém ouviu. |
| Máquina Windows sem ferramentas de desenvolvimento | O EXE rodou fora do projeto, mas no mesmo computador. |
| Outras placas de vídeo e monitores acima de 60 Hz | Só há este equipamento. |

## Capturas do jogo exportado

`evidencias/01_titulo.png`, `02_primeira_travessia.png`, `03_conversa.png`, `04_configuracoes.png`, `05_duelo.png` e `06_vila_apos_vitoria.png`. Para as quatro últimas, montei saves que abrem direto na cena; a imagem é o jogo exportado rodando. Os conceitos de arte são as pranchas em `referencias/` e não se misturam com estas capturas.
