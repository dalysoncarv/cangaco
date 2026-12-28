# Cangaço Celeste · estado do projeto

**Versão:** 1.0.0, “O sertão verde”
**Data:** 27/12/2026
**Motor:** Godot 4.8 estável (`4.8.stable.official.6b1d9928d`), GDScript tipado, renderizador Compatibility
**Situação:** jogável do título aos créditos e de volta à feira. Exportado e executado no Windows 11 x64.

## Cenas prontas

| Fase | Salas |
|---|---|
| 1 · O Sertão Esquecido | 01A Laje das Cabras, 01B Bomba Seca, 01C Cerca de Espinho, 01D Varal de Notícias |
| 2 · Vila do Sertão | 02A Feira de Sábado, 02B Telhas Soltas, 02C Beco da Bica, 02D Sino Mudo |
| 3 · Vale dos Corvos | 03A Poleiros, 03B Ponte das Fitas, 03C Casa da Comporta, 03D Açude de Ferro |
| 4 a 9 | duas salas cada (A e B) |
| 10 · Vila do Forró Sem Fim | 10A |
| 11 · A Noite do Rapto | 11A Praça do Forró, 11B Rua da Igreja |
| 12 · Estrada da Caatinga | 12A Curva do Telégrafo, 12B Lajedo do Boi |
| 13 · O Trem do Algodão | 13A Teto dos Vagões, 13B Vagão do Bigode |
| 14 · Garganta dos Rifles | 14A Boca da Garganta, 14B Passagem Fechada |
| 15 · Fazenda Bigode Grosso | 15A Cerca de Arame, 15B Pátio do Casarão |
| 16 · O Casarão | 16A Corredor dos Retratos, 16B Salão do Bigode |
| 17 · Montanha Solitária | 17A Degraus de Luz, 17B Capela do Sol (Santa da Serra) |
| 18 · A Mina Escondida | 18A Trilhos no Escuro, 18B O Cofre dos Nomes |
| 19 · A Torre do Cangaceiro | 19A Sete Andares, 19B O Grande Sinal |
| 20 · O Horizonte Final | 20A Os Três Arcos, 20B O Fim do Sertão (Senhor do Deserto), 20C O Sertão Verde |

Também prontos: título, mapa, configurações, pausa, créditos, seis moradores, três famílias de inimigos, Coronel de Ferro, missão “O avesso da feira”, chapéu de ponto dourado, remendo da feira, atalho da escada e feira transformada depois da água.

As vinte fases são jogáveis do começo ao fim. Não há mapas vazios.

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Andar e mirar | A D W S ou setas | analógico esquerdo ou direcional |
| Pular | Espaço | A |
| Dash | Shift | X |
| Lenço | J | RT |
| Interagir | E | Y |
| Pausar | Esc | Menu |
| Recomeçar a sala | R | Voltar, segurando |

## Como reproduzir

Na raiz do projeto, em PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File ferramentas\construir.ps1 -Completo
```

O script localiza o editor em `ferramentas\godot` ou no PATH, ou aceita `-Godot <caminho>`. Ele confere a versão, importa, testa, exporta, copia as licenças e monta os dois ZIPs. Para na primeira falha. Exige os modelos de exportação 4.8 instalados e Python para os ZIPs. Registros em `build/registro/`.

Só os testes: `godot --headless --path jogo --fixed-fps 60 --script res://testes/executar.gd`. Aceita grupos depois de `--`: `estrutura fisica saves historia salas combate menus`.

Abrir no editor: importe `jogo/project.godot`.
Mudar uma sala: edite `jogo/cenarios/salas_fonte/NNX.sala` e rode `godot --headless --path jogo --script res://scripts/autoria/assar.gd`.
Refazer arte ou som: `python fontes_de_arte/<arquivo>.py` ou `python fontes_de_audio/<arquivo>.py <grupo>`. Precisa de NumPy, Pillow e SoundFile.

## Testes

Resumo: 141 casos automáticos APROVADOS, 0 FALHARAM, mais a partida completa e a comparação de cadência. Tabela completa em [EVIDENCIAS.md](EVIDENCIAS.md). Efeitos visuais em [EFEITOS.md](EFEITOS.md).

## Arquivos alterados nesta versão

Tudo é novo, pois o projeto começou do zero. Os pontos de entrada são:

- `jogo/scripts/mundo.gd` (salas, câmera, interação), `jogo.gd` (partida e cenas), `salvar.gd`, `config.gd`, `som.gd`, `capitulo01.gd` (eventos da história)
- `jogo/personagens/severino/severino.gd` (movimento) e `jogo/personagens/chefes/coronel.gd`
- `jogo/dialogos/` (falas) e `jogo/dados/` (campanha, moradores, créditos)
- `jogo/testes/` e `ferramentas/construir.ps1`

## Bloqueios e lacunas

- **Pranchas ausentes.** O pedido cita a prancha “zebra 16-bit” e uma imagem conceitual extra que não vieram nos anexos. A arte seguiu as três pranchas recebidas e o texto.
- **Licença do conteúdo.** Falta a autoria escolher. Até lá, `licencas/LEIA-ME_LICENCAS.txt` diz “todos os direitos reservados”.
- **Executável sem assinatura digital.** O SmartScreen pode avisar na primeira abertura.
- **Não validado:** ver o fim de [EVIDENCIAS.md](EVIDENCIAS.md).

## Versão 1.0

- Fases 17 a 20, dois chefes finais e epílogo. Arte em `fontes_de_arte/v6/FundosFinal.cs` e `BonecosFinal.cs`; som em `fontes_de_audio/v6/SonsFinal.cs`.
- Entidades novas: degrau de luz, carrinho de mina, estaca, espelho do sol, facho, onda, farol e elevador.
- Escudo que racha e quebra com tiros, barricada que guarda a leva, câmera calma e aba Conforto.
- Músicas importadas em QOA: o pacote do jogo fica bem menor, sem mudar as fontes em WAV.
- Testes: `testes/executar.gd`, 37 grupos e 141 verificações. A travessia automática das fases ignora dano: prova que dá para passar, não mede dificuldade.
- Falta uma pessoa jogar as fases 17 a 20 inteiras com controle físico para afinar a dificuldade.

## Versão 0.6

- Arte das fases 4 a 10 gerada por `ferramentas/arte_v6.ps1` (fontes em `fontes_de_arte/v6`).
- Sons e músicas novos gerados por `ferramentas/som_v6.ps1` (fontes em `fontes_de_audio/v6`). As músicas são composições originais; nenhuma é cópia de banda existente.
- Testes: `testes/executar.gd`, 95 verificações. A travessia automática das fases 4 a 9 ignora dano de inimigo: prova que dá para passar, não mede dificuldade.
- Salas novas: 04A a 09B e 10A, em `cenarios/salas_fonte`.

## Retomada em 27/12/2026

- A versão em Blender/UPBGE (`Cangaco_25D`) foi cancelada. Esta, em Godot, é a oficial.
- Editor usado: `Ferramentas/godot/Godot_v4.8-stable_win64_console.exe`, na pasta principal.
- O título mostrava "Versão 0.6"; agora lê a versão de `project.godot`.
- Testes: 110 aprovados, 0 falharam.
