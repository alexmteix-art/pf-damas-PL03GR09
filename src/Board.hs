module Board
  ( -- * Construction
    initialBoard
  , emptyBoard
    -- * Geometry
  , inBounds
  , isDarkSquare
    -- * Queries
  , opponent
  , pieceAt
  , isEmpty
  , piecesOf
  , countPieces
    -- * Updates
  , movePiece
  , removePiece
  , placePiece
  ) where

import qualified Data.Map.Strict as Map
import Model

-- um tabuleiro vazio (sem peças)
emptyBoard :: Board
emptyBoard = Map.empty

-- o outro jogador
opponent :: Color -> Color
opponent White = Black
opponent Black = White

-- dentro do "tabuleiro" (grid de 8x8)
inBounds :: Position -> Bool
inBounds (r, c) = r >= 0 && r <= 7 && c >= 0 && c <= 7

-- peças ocupam apenas as casas escuras, em que linha + coluna é ímpar
isDarkSquare :: Position -> Bool
isDarkSquare (r, c) = odd (r + c)

-- pretas ocupam as linhas 0, 1 e 2, brancas ocupam as linhas 5, 6 e 7
startingColor :: Int -> Maybe Color
startingColor r
  | r <= 2    = Just Black
  | r >= 5    = Just White
  | otherwise = Nothing

-- 12 peças por jogador
initialBoard :: Board
initialBoard = Map.fromList
  [ ((r, c), Piece col Man)
  | r <- [0 .. 7]
  , c <- [0 .. 7]
  , isDarkSquare (r, c)
  , Just col <- [startingColor r]   -- mantem apenas as linhas com peças
  ]

-- vê se há uma peça na posição, devolve Nothing se não houver
pieceAt :: Position -> Board -> Maybe Piece
pieceAt = Map.lookup

-- vê se a posição está vazia no tabuleiro
isEmpty :: Position -> Board -> Bool
isEmpty pos b = not (Map.member pos b)

-- todas as peças de uma cor no tabuleiro, com a posição
piecesOf :: Color -> Board -> [(Position, Piece)]
piecesOf col = Map.toList . Map.filter ((== col) . color)

-- quantas peças tem de uma cor no tabuleiro
countPieces :: Color -> Board -> Int
countPieces col = length . piecesOf col

-- move de src para dst, devolve Nothing se src estiver vazio
movePiece :: Position -> Position -> Board -> Maybe Board
movePiece src dst b = do
  p <- Map.lookup src b
  Just (Map.insert dst p (Map.delete src b))

-- remove a peça do tabuleiro, não faz nada se estiver vazio (usado para capturar peças)
removePiece :: Position -> Board -> Board
removePiece = Map.delete

-- coloca uma peça no tabuleiro, substituindo qualquer peça existente na posição (usado para promover peças)
placePiece :: Position -> Piece -> Board -> Board
placePiece = Map.insert