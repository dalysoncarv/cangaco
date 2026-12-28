# Cangaço

Aventura de plataforma em pixel art no sertão fantástico. Severino sai atrás de uma lata d'água e acaba devolvendo três rios ao mapa.

![Tela de título](docs/imagens/titulo.png)

- **20 fases**, da Laje das Cabras ao sertão verde, com história completa e final
- **6 chefes**: Coronel de Ferro, Chefe do Deserto, Mandacaru-Rei, Sebastião do Bigode Grosso, Santa da Serra e o Senhor do Deserto
- Pulo, dash com fôlego, lenço que puxa e chicoteia, e uma Luger
- Capangas de escudo: a tábua racha a cada tiro e quebra se você teimar
- Vila do Forró Sem Fim, com forrós originais em 8 bits
- Teclado ou controle, modo Assistida e aba Conforto (câmera calma, letra grande, menos movimento)

| | |
|---|---|
| ![Sertão](docs/imagens/sertao.png) | ![Vila](docs/imagens/vila.png) |
| ![Trem](docs/imagens/trem.png) | ![Santa da Serra](docs/imagens/santa.png) |
| ![Senhor do Deserto](docs/imagens/senhor.png) | ![Epílogo](docs/imagens/epilogo.png) |

## Jogar

Baixe `Cangaco_1.0_Windows.zip` em **Releases**, extraia a pasta inteira e abra `Cangaco.exe`. Windows 10 ou 11 de 64 bits, placa de vídeo com OpenGL 3.3, sem instalação e sem internet. O executável não tem assinatura digital, então o SmartScreen pode avisar na primeira vez.

| Ação | Teclado | Controle |
|---|---|---|
| Andar e mirar | A D W S ou setas | analógico ou direcional |
| Pular | Espaço | A |
| Dash | Shift | X |
| Lenço | J | RT |
| Atirar | K ou clique | RB |
| Conversar | E | Y |
| Pausar | Esc | Menu |

## Abrir o projeto

Feito em [Godot 4.8](https://godotengine.org), com GDScript. As músicas em WAV não ficam no repositório porque são grandes; um script refaz todas a partir do código em `fontes_de_audio/v6`.

```powershell
powershell -ExecutionPolicy Bypass -File ferramentas\som_v6.ps1 tudo
godot --headless --path jogo --import
godot --path jogo
```

Testes (37 grupos, 141 verificações, com pastas de progresso próprias):

```powershell
godot --headless --path jogo --fixed-fps 60 --script res://testes/executar.gd
```

| Pasta | O que tem |
|---|---|
| `jogo/` | o projeto do Godot; as salas são texto em `cenarios/salas_fonte` |
| `fontes_de_arte/`, `fontes_de_audio/` | o código que desenha as imagens e sintetiza os sons |
| `ferramentas/` | scripts de arte, som e construção |
| `docs/` | estado do projeto e registros de teste |

## Licença

O conteúdo do jogo (desenhos, músicas, falas e código) ainda não tem licença aberta: todos os direitos reservados. O Godot Engine usa a licença MIT; os avisos estão em `licencas/`.

A história é fábula. As falas não são registros históricos.
