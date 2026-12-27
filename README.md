# Troco Miúdo

Tycoon casual de feira brasileira em pixel art, para Android. Comece com uma moeda e uma banca de frutas, atenda à mão, contrate a equipe e fature mais no próximo fim de semana.

**APK:** https://github.com/rafavini03-rgb/troco_miudo/releases/latest/download/troco-miudo.apk

Feito em Godot 4.7.2 com GDScript e renderizador Compatibility. Não usa internet nem pede permissões.

## Onde fica cada coisa

| Pasta | Conteúdo |
| --- | --- |
| `dados/jogo.json` | Preços, produtos, tempos, graus e multiplicadores do fim de semana |
| `nucleo` | Regras, economia, pesquisa e salvamento, sem nada de tela |
| `cena` | Rua, painel, janelas e sons, que só mostram o que está no núcleo |
| `arte`, `som` | Gerados por `ferramentas/arte.py` e `ferramentas/som.py` |
| `testes` | `rodar.gd` testa as regras; `fotos.gd` grava as telas |
| `loja` | Ícone e texto da release |

Para Windows e Linux, o núcleo e a cena já servem como estão (o mouse funciona como o toque). Faltam os presets de exportação e uma disposição para tela larga em `cena/principal.gd`.

## Testar

```
godot --headless --import
godot --headless -s testes/rodar.gd
godot --headless -s ferramentas/ritmo.gd -- 1 20    # joga sozinho 20 semanas, para calibrar preços
```

## Publicar

Suba `config/version` no `project.godot` (padrão X.Y.Z), atualize `loja/novidades.md` e envie para `main`. O GitHub testa, gera o APK assinado, joga uma semana inteira em um emulador e publica a release `vX.Y.Z`. Com a versão repetida, só os testes rodam. Para ensaiar sem publicar, envie para o ramo `teste`: ele faz tudo menos a release e deixa as telas do emulador no registro.

A assinatura usa os segredos `ANDROID_CHAVE_BASE64` e `ANDROID_SENHA`. O identificador `br.com.addes.trocomiudo` e a chave não podem mudar: o Android recusaria a atualização. O workflow confere os dois contra a versão no ar.
