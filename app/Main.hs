-- Único módulo com IO: demonstração do núcleo funcional (Model, Board, Rules).
module Main (main) where

import Control.Monad (foldM)
import System.IO (hSetEncoding, stdout, utf8)

import Model
import Render
import Rules
import TestData

titulo :: String -> IO ()
titulo t = putStrLn ("\n=== " ++ t ++ " ===")

-- aplica uma jogada e mostra o resultado; em caso de erro mantém o estado
jogar :: GameState -> Move -> IO GameState
jogar gs m = do
  putStrLn ("\nJogada: " ++ renderMove m)
  case applyMove gs m of
    Left err  -> putStrLn ("  Erro: " ++ renderError err) >> return gs
    Right gs' -> putStr (renderState gs') >> return gs'

estatisticas :: Board -> String
estatisticas b = unwords
  [ "Material (brancas/pretas):", show (material White b) ++ "/" ++ show (material Black b)
  , "| Damas:", show (countKings White b) ++ "/" ++ show (countKings Black b)
  , "| Balanço:", show (materialBalance b)
  ]

main :: IO ()
main = do
  hSetEncoding stdout utf8
  putStrLn "Jogo de Damas em Haskell - demonstração (Fase 2)"
  putStrLn "o/x = peões brancos/pretos, O/X = damas, . = casa escura vazia"

  titulo "1. Tabuleiro inicial"
  putStr (renderState initialState)
  putStrLn ("Jogadas legais para as brancas: " ++ show (length (legalMoves initialState)))
  putStrLn (estatisticas (board initialState))

  titulo "2. Sequência de jogadas (a última é uma captura obrigatória)"
  final <- foldM jogar initialState openingScript
  putStrLn (estatisticas (board final))

  titulo "3. Captura dupla (cadeia de saltos)"
  _ <- jogar (GameState doubleJumpBoard White) (Move (5, 0) [(3, 2), (1, 4)])

  titulo "4. Promoção a dama"
  _ <- jogar (GameState promotionBoard White) (Move (1, 2) [(0, 1)])

  titulo "5. Jogadas inválidas (Either MoveError)"
  _ <- jogar initialState (Move (3, 0) [(2, 1)])
  _ <- jogar initialState (Move (2, 1) [(3, 2)])
  _ <- jogar initialState (Move (6, 1) [(5, 2)])
  _ <- jogar (GameState mustCaptureBoard White) (Move (5, 4) [(4, 3)])

  titulo "6. Fim de jogo (Maybe Color)"
  let bloqueado = GameState blockedJumpBoard White
  putStr (renderState bloqueado)
  putStrLn ("Vencedor: " ++ maybe "ninguém (jogo em curso)" renderColor (winner bloqueado))
