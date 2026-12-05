module TestData
  ( -- * Normal cases
    doubleJumpBoard
  , promotionBoard
  , mustCaptureBoard
  , openingScript
    -- * Edge cases
  , edgeBoard
  , kingBoard
  , blockedJumpBoard
  , lonelyManBoard
  ) where

import qualified Data.Map.Strict as Map
import Model


white, black, whiteKing :: Piece
white     = Piece White Man
black     = Piece Black Man
whiteKing = Piece White King

-- brancas em (5,0), pretas em (4,1) e (2,3): a branca pode capturar as duas pretas
doubleJumpBoard :: Board
doubleJumpBoard = Map.fromList [((5, 0), white), ((4, 1), black), ((2, 3), black)]

-- brancas em (1,2) e pretas em (6,1): a branca pode se mover para (0,1) e ser promovida
promotionBoard :: Board
promotionBoard = Map.fromList [((1, 2), white), ((6, 1), black)]

-- brancas em (5,0) e (5,4), pretas em (4,1): a branca em (5,0) deve capturar a preta em (4,1)
mustCaptureBoard :: Board
mustCaptureBoard = Map.fromList [((5, 0), white), ((5, 4), white), ((4, 1), black)]

-- uma sequência de movimentos que abre o jogo: brancas jogam primeiro, capturam uma peça preta e passam a vez
openingScript :: [Move]
openingScript =
  [ Move (5, 2) [(4, 3)]
  , Move (2, 1) [(3, 2)]
  , Move (4, 3) [(2, 1)]
  ]

-- uma peça branca na borda do tabuleiro, com apenas uma jogada possível
edgeBoard :: Board
edgeBoard = Map.fromList [((4, 7), white)]

-- o rei branco no centro do tabuleiro, com 4 jogadas possíveis
kingBoard :: Board
kingBoard = Map.fromList [((4, 3), whiteKing)]

-- black pieces at (4,1) and (3,2) block the jump of a white piece at (5,0), so the white player has no legal moves and loses
blockedJumpBoard :: Board
blockedJumpBoard = Map.fromList [((5, 0), white), ((4, 1), black), ((3, 2), black)]

-- um peão branco sozinho no tabuleiro, com apenas uma jogada possível
lonelyManBoard :: Board
lonelyManBoard = Map.fromList [((4, 3), white)]