# Os doze recursos visuais da 0.1

Nenhum deles é cálculo físico 3D. Cada um pode ser visto ligado e desligado na cena interna `jogo/testes/laboratorio/laboratorio.tscn`, que não vai no jogo distribuído. As imagens estão em `evidencias/efeitos/`.

| Nº | Recurso | Tipo | Como foi feito | Onde aparece | Prova |
|---|---|---|---|---|---|
| 01 | Ruído procedural | Aproximação por shader | Variação por coordenada do mundo com semente fixa e Bayer 4×4, em `terreno.gdshader` | Paredes e chão | APROVADO: com a câmera andando 26 a 31 px, 0,00% dos pixels da parede mudaram |
| 02 | Mapa de normais | Nativo + desenhado | `CanvasTexture` com normal desenhada, iluminada por `PointLight2D` | Pedra e rebites | APROVADO, visual |
| 03 | Rugosidade | Aproximação por shader | `metal.gdshader` muda largura e força do realce; pedra 0,8 e metal 0,12 | Argolas, comporta, portões, sino | APROVADO, visual |
| 04 | Oclusão ambiente | Desenhado | Sombra de contato pintada nos tiles; sombra nos pés varia com a altura | Todas as salas | APROVADO, visual |
| 05 | Sombras suaves | Nativo | `LightOccluder2D` em pranchas, bancas e toldos, com filtro PCF | Vila e vale | APROVADO, visual |
| 06 | Espalhamento subsuperficial | Aproximação por shader | Máscara de espessura; só pontas finas recebem cor quente, em `folhagem.gdshader` | Cactos, tecidos, folhas | APROVADO, visual |
| 07 | Reflexão planar | Aproximação por shader | Cópia da tela espelhada abaixo da linha d'água, com 1 a 2 px de ondulação, em `agua.gdshader` | Açude de Ferro (03D) | APROVADO, visual: sem HUD e sem reflexo fora da margem |
| 08 | Cáusticas | Aproximação por shader | Dois padrões lentos com dois níveis de luz, só na pedra submersa | Açude | APROVADO, visual |
| 09 | Contorno de Fresnel | Aproximação por shader | 1 px na borda voltada para a fonte de luz, em `personagem.gdshader` | Severino e figuras | APROVADO, visual |
| 10 | Névoa | Desenhado + shader | Camadas translúcidas, feixes e poeira com paralaxe | Vale dos Corvos | APROVADO, visual |
| 11 | Brilho emissivo | Desenhado | Núcleo nítido com halo aditivo curto | Lampiões, brasas, cristal | APROVADO, visual |
| 12 | Tons inspirados em ACES | Aproximação por shader | Rampa artística com compressão de realces, em `tons.gdshader`. **Não é ACES real** | Mundo inteiro, menos a interface | APROVADO, visual |

“Visual” quer dizer: comparei as capturas ligado e desligado; não há medida numérica.

O perfil **Econômico** desliga as sombras dinâmicas e o reflexo da água e reduz a névoa de três planos para um. A geometria e os avisos de perigo não mudam.
