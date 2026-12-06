module Main (main) where

import System.Exit (exitFailure, exitSuccess)
import System.IO (hSetEncoding, stdout, utf8)

import Board
import Model
import Render
import Rules
import TestData

type Test = (String, Bool)

errorOf :: Either MoveError a -> Maybe MoveError
errorOf = either Just (const Nothing)

tryMove :: Color -> Board -> Move -> Either MoveError GameState
tryMove col b = applyMove (GameState b col)

normalCases :: [Test]
normalCases =
  [ ("tabuleiro inicial: 12 peças de cada cor e 7 jogadas para as brancas",
      countPieces White initialBoard == 12
      && countPieces Black initialBoard == 12
      && length (legalMoves initialState) == 7)
  , ("captura dupla é encontrada",
      jumpChains doubleJumpBoard (5, 0) == [Move (5, 0) [(3, 2), (1, 4)]])
  , ("captura é obrigatória: só sobram capturas",
      legalMoves (GameState mustCaptureBoard White) == [Move (5, 0) [(3, 2)]])
  , ("captura dupla remove as duas peças e passa a vez",
      case tryMove White doubleJumpBoard (Move (5, 0) [(3, 2), (1, 4)]) of
        Right gs -> countPieces Black (board gs) == 0
                    && pieceAt (1, 4) (board gs) == Just (Piece White Man)
                    && turn gs == Black
        Left _   -> False)
  , ("peão que chega à última linha é promovido",
      case tryMove White promotionBoard (Move (1, 2) [(0, 1)]) of
        Right gs -> pieceAt (0, 1) (board gs) == Just (Piece White King)
        Left _   -> False)
  , ("sequência de jogadas válida (com captura forçada)",
      case playMoves initialState openingScript of
        Right gs -> countPieces Black (board gs) == 11 && turn gs == Black
        Left _   -> False)
  , ("render: 9 linhas, 12 peças de cada cor e texto para os erros",
      let s = renderBoard initialBoard
      in length (lines s) == 9
         && length (filter (== 'o') s) == 12
         && length (filter (== 'x') s) == 12
         && not (null (renderError MustCapture)))
  ]

edgeCases :: [Test]
edgeCases =
  [ ("peão na borda tem 1 jogada e dama no centro tem 4",
      simpleMoves edgeBoard (4, 7) == [Move (4, 7) [(3, 6)]]
      && length (legalMoves (GameState kingBoard White)) == 4)
  , ("salto bloqueado: sem jogadas, por isso o adversário ganha",
      null (legalMoves (GameState blockedJumpBoard White))
      && winner (GameState blockedJumpBoard White) == Just Black)
  ]

errorCases :: [Test]
errorCases =
  [ ("origem vazia -> NoPieceAtSource; peça do adversário -> NotYourPiece",
      errorOf (applyMove initialState (Move (3, 0) [(2, 1)])) == Just NoPieceAtSource
      && errorOf (applyMove initialState (Move (2, 1) [(3, 2)])) == Just NotYourPiece)
  , ("destino ocupado -> DestinationOccupied; andar para trás -> IllegalDirection",
      errorOf (applyMove initialState (Move (6, 1) [(5, 2)])) == Just DestinationOccupied
      && errorOf (tryMove White lonelyManBoard (Move (4, 3) [(5, 4)])) == Just IllegalDirection)
  , ("ignorar captura ou captura incompleta -> MustCapture",
      errorOf (tryMove White mustCaptureBoard (Move (5, 4) [(4, 3)])) == Just MustCapture
      && errorOf (tryMove White doubleJumpBoard (Move (5, 0) [(3, 2)])) == Just MustCapture)
  ]

report :: String -> [Test] -> IO Int
report title tests = do
  putStrLn ("== " ++ title ++ " ==")
  mapM_ (\(name, ok) -> putStrLn ((if ok then "  [ok]   " else "  [FALHA] ") ++ name)) tests
  return (length (filter (not . snd) tests))

main :: IO ()
main = do
  hSetEncoding stdout utf8
  failures <- sum <$> sequence
    [ report "Casos normais" normalCases
    , report "Casos limite" edgeCases
    , report "Situações de erro" errorCases ]
  if failures == 0 then putStrLn "\nTodos os testes passaram." >> exitSuccess
                   else putStrLn ("\nTestes falhados: " ++ show failures) >> exitFailure