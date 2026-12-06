# Jogo de Damas em Haskell

Trabalho prático de Programação Funcional — grupo **PL03 GR09** (Alexandre Teixeira, Rodrigo Alves, Gonçalo Silva).

## Descrição

Implementação das regras do jogo de damas (tabuleiro 8×8, 12 peças por jogador) em Haskell. O tabuleiro é um `Map` de posições para peças (só as casas ocupadas) e as regras são funções puras.

O estado atual do projeto corresponde à **Fase 2**: a lógica do jogo está implementada e testada, há um módulo de apresentação em texto (`Render`) e uma demonstração em terminal. A interface interativa completa e a persistência em ficheiros ficam para a Fase 3.

### Regras implementadas

- Peões avançam na diagonal (brancas para a linha 0, pretas para a linha 7); damas movem-se uma casa nas quatro diagonais.
- Capturas simples e **múltiplas** (encadeadas), com **captura obrigatória**: a jogada tem de completar a cadeia de saltos.
- **Promoção** a dama ao chegar à última linha.
- Validação de jogadas com mensagens de erro explícitas.
- Fim de jogo: perde quem não tiver jogadas legais (incluindo não ter peças).
- Estatísticas: material de cada cor (peão = 1, dama = 2), número de damas e balanço.

### Variante adotada

- Os peões só capturam para a frente.
- Se um peão chegar à última linha a meio de uma captura múltipla, continua a saltar como peão e só é promovido no fim da jogada.

## Requisitos

GHC e cabal.

## Compilar, executar e testar

```
cabal build            # compila a biblioteca, o executável e a demonstração
cabal run checkers     # corre a demonstração em terminal
cabal test             # corre os testes (normais, limite e erro)
```

## Estrutura

```
src/Model.hs      tipos de dados (Color, Kind, Piece, Board, GameState, Move, MoveError)
src/Board.hs      construção, consulta e atualização do tabuleiro
src/Rules.hs      jogadas, capturas, validação, aplicação de jogadas, estatísticas
src/Render.hs     tabuleiro, jogadas e mensagens de erro em texto (funções puras)
src/TestData.hs   posições de teste (casos normais e casos limite)
app/Main.hs       ÚNICO módulo com IO: demonstração
test/Spec.hs      testes automáticos
docs/             relatório da Fase 1
frontend/         protótipo visual (HTML/CSS/JS), ainda não ligado ao Haskell
```

Dependências: `Model <- Board <- Rules <- Render / Main`. O núcleo (`Model`, `Board`, `Rules`) e o `Render` não têm IO.

## Decisões de programação funcional

| Conceito | Onde |
|---|---|
| Tipos algébricos e records | `Model`: `Color`, `Kind`, `Piece`, `GameState`, `Move`, `MoveError` |
| Pattern matching | `forwardDirs`, `pieceValue`, `promotionRow`, `renderPiece`, `renderError` |
| Recursão | `chains` (capturas múltiplas): caso base sem saltos, caso recursivo após cada salto |
| Funções de ordem superior | `selectMoves` (recebe um predicado), `movesFrom`, `foldM applyMove` |
| Pipelines e composição | `legalMoves`, `movesFrom = selectMoves ((== pos) . from)`, `countKings`, `piecesOf` |
| Folds | `material` (`foldr`), `capturedSquares` aplicada com `foldr removePiece`, `playMoves` (`foldM`) |
| `Maybe` | `pieceAt`, `movePiece`, `winner` |
| `Either` | `validateMove`, `applyMove`, `playMoves` devolvem `Either MoveError` |
| Separação núcleo / IO | só `app/Main.hs` imprime; `Render` devolve `String` |

## Testes

`cabal test` corre 12 testes em três grupos:

- **Casos normais (7):** tabuleiro inicial, captura dupla, captura obrigatória, aplicação de uma captura, promoção a dama, sequência de jogadas com `playMoves` e apresentação em texto (`Render`).
- **Casos limite (2):** peça na borda e dama no centro; salto bloqueado e fim de jogo.
- **Situações de erro (3):** os cinco `MoveError` (`NoPieceAtSource`, `NotYourPiece`, `DestinationOccupied`, `IllegalDirection` e `MustCapture`, incluindo captura incompleta).

## Próximos passos (Fase 3)

- Interface interativa em terminal.
- Leitura e escrita de partidas em ficheiro, com parsing e validação.
