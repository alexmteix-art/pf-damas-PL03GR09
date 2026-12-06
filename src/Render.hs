-- Apresentação em texto do jogo (funções puras: devolvem String, não imprimem).
-- Quem imprime é o Main, o único módulo com IO.
module Render
  ( renderColor
  , renderPiece
  , renderPosition
  , renderMove
  , renderBoard
  , renderState
  , renderError
  ) where

import Data.List (intercalate)
import Board
import Model

-- nome do jogador
renderColor :: Color -> String
renderColor White = "Brancas"
renderColor Black = "Pretas"

-- símbolo de uma peça: minúscula = peão, maiúscula = dama
renderPiece :: Piece -> Char
renderPiece (Piece White Man)  = 'o'
renderPiece (Piece White King) = 'O'
renderPiece (Piece Black Man)  = 'x'
renderPiece (Piece Black King) = 'X'

renderPosition :: Position -> String
renderPosition (r, c) = "(" ++ show r ++ "," ++ show c ++ ")"

-- jogada como caminho: origem -> salto -> salto ...
renderMove :: Move -> String
renderMove m = intercalate " -> " (map renderPosition (from m : path m))

-- uma casa: a peça, '.' se for escura e estiver vazia, ' ' se for clara
renderSquare :: Board -> Position -> Char
renderSquare b pos = case pieceAt pos b of
  Just p                     -> renderPiece p
  Nothing | isDarkSquare pos -> '.'
          | otherwise        -> ' '

-- tabuleiro com índices de linha e coluna
renderBoard :: Board -> String
renderBoard b = unlines (header : map row [0 .. 7])
  where
    header = "   " ++ unwords (map show [0 .. 7 :: Int])
    row r  = show r ++ "  " ++ unwords [ [renderSquare b (r, c)] | c <- [0 .. 7] ]

-- tabuleiro e jogador a mover
renderState :: GameState -> String
renderState gs = renderBoard (board gs) ++ "Vez de: " ++ renderColor (turn gs) ++ "\n"

-- mensagem de erro para cada MoveError
renderError :: MoveError -> String
renderError NoPieceAtSource   = "não há nenhuma peça na casa de origem"
renderError NotYourPiece      = "essa peça pertence ao adversário"
renderError DestinationOccupied = "a casa de destino está ocupada"
renderError IllegalDirection  = "movimento ilegal para essa peça"
renderError MustCapture       = "há captura obrigatória (ou a captura está incompleta)"
