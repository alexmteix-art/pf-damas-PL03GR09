module Rules
  ( Move(..)
    -- * Initial state
  , initialState
    -- * Move generation
  , forwardDirs
  , simpleMoves
  , jumpChains
  , captureMoves
  , legalMoves
  , selectMoves
  , movesFrom
  , isCapture
  , capturedSquares
    -- * Validation and execution (Either)
  , validateMove
  , applyMove
  , playMoves
    -- * Game status and statistics (folds)
  , winner
  , promotionRow
  , pieceValue
  , material
  , countKings
  , materialBalance
  ) where

import Control.Monad (foldM, unless)
import Board
import Model


-- as peças brancas começam sempre primeiro
initialState :: GameState
initialState = GameState initialBoard White


-- direção do movimento de uma peça (na diagonal para a frente ou para trás também se for dama)
forwardDirs :: Piece -> [(Int, Int)]
forwardDirs (Piece _ King)    = [(-1, -1), (-1, 1), (1, -1), (1, 1)]
forwardDirs (Piece White Man) = [(-1, -1), (-1, 1)]
forwardDirs (Piece Black Man) = [(1, -1), (1, 1)]

step :: Position -> (Int, Int) -> Position
step (r, c) (dr, dc) = (r + dr, c + dc)

-- movimentos simples (sem capturas) a partir de uma posição, se houver uma peça lá
simpleMoves :: Board -> Position -> [Move]
simpleMoves b pos = case pieceAt pos b of
  Nothing -> []
  Just p  -> [ Move pos [dst]
             | d <- forwardDirs p
             , let dst = step pos d
             , inBounds dst
             , isEmpty dst b ]

-- saltos possíveis a partir de uma posição, se houver uma peça lá
jumpsFrom :: Board -> Piece -> Position -> [(Position, Position)]
jumpsFrom b p pos =
  [ (over, land)
  | d <- forwardDirs p
  , let over = step pos d
        land = step over d
  , inBounds land
  , Just q <- [pieceAt over b]
  , color q == opponent (color p)
  , isEmpty land b ]

-- múltiplos saltos (recursividade)
-- caso base: não há mais saltos possíveis, devolve a posição final
-- caso recursivo: há saltos possíveis, devolve a lista de posições finais
chains :: Board -> Piece -> Position -> [[Position]]
chains b p pos =
  [ land : rest
  | (over, land) <- jumpsFrom b p pos
  , let further = chains (removePiece over b) p land
  , rest <- if null further then [[]] else further ]

-- capturas (uma ou mais) a partir de uma posição, se houver uma peça lá
jumpChains :: Board -> Position -> [Move]
jumpChains b pos = case pieceAt pos b of
  Nothing -> []
  Just p  -> [ Move pos landings
             | landings <- chains (removePiece pos b) p pos ]

-- quadrados ocupados por peças da cor do jogador a mover
mySquares :: GameState -> [Position]
mySquares gs = map fst (piecesOf (turn gs) (board gs))

-- todas as capturas possíveis para o jogador a mover (uma ou mais capturas)
captureMoves :: GameState -> [Move]
captureMoves gs = concatMap (jumpChains (board gs)) (mySquares gs)

-- todos os movimentos simples possíveis para o jogador a mover (sem capturas)
plainMoves :: GameState -> [Move]
plainMoves gs = concatMap (simpleMoves (board gs)) (mySquares gs)

-- movimentos legais (capturas são obrigatórias, se houver)
legalMoves :: GameState -> [Move]
legalMoves gs
  | null caps = plainMoves gs
  | otherwise = caps
  where caps = captureMoves gs

-- seleciona os movimentos legais
selectMoves :: (Move -> Bool) -> GameState -> [Move]
selectMoves p = filter p . legalMoves

-- movimentos legais de uma peça
movesFrom :: Position -> GameState -> [Move]
movesFrom pos = selectMoves ((== pos) . from)

-- quadrados capturados por um movimento (uma ou mais capturas, vazio se for um movimento simples)
capturedSquares :: Move -> [Position]
capturedSquares m =
  [ midpoint a b | (a, b) <- zip stops (drop 1 stops), isJump a b ]
  where
    stops = from m : path m
    isJump (r1, c1) (r2, c2) = abs (r2 - r1) == 2 && abs (c2 - c1) == 2
    midpoint (r1, c1) (r2, c2) = ((r1 + r2) `div` 2, (c1 + c2) `div` 2)

-- captura pelo menos uma peça
isCapture :: Move -> Bool
isCapture = not . null . capturedSquares


-- verifica se um movimento é legal, devolve o próprio movimento se for legal, ou um erro caso contrário
validateMove :: GameState -> Move -> Either MoveError Move
validateMove gs m = do
  p <- maybe (Left NoPieceAtSource) Right (pieceAt (from m) b)
  unless (color p == turn gs) (Left NotYourPiece)
  unless (m `elem` legalMoves gs) (Left reason)
  Right m
  where
    b = board gs
    caps = captureMoves gs
    destinationTaken = any (\d -> not (isEmpty d b)) (take 1 (path m))
    mustCapture      = not (null caps) && m `notElem` caps
    reason
      | destinationTaken = DestinationOccupied
      | mustCapture      = MustCapture
      | otherwise        = IllegalDirection

-- linha de promoção de uma peça (linha 0 para brancas, linha 7 para pretas)
promotionRow :: Color -> Int
promotionRow White = 0
promotionRow Black = 7

-- posição de promoção de uma peça
promoteAt :: Position -> Board -> Board
promoteAt pos b = case pieceAt pos b of
  Just (Piece col Man) | fst pos == promotionRow col ->
    placePiece pos (Piece col King) b
  _ -> b

-- valida e aplica um movimento, devolve o novo estado do jogo ou um erro caso o movimento seja ilegal
applyMove :: GameState -> Move -> Either MoveError GameState
applyMove gs m = do
  _  <- validateMove gs m
  b1 <- maybe (Left NoPieceAtSource) Right (movePiece (from m) dst cleared)
  Right (GameState (promoteAt dst b1) (opponent (turn gs)))
  where
    cleared = foldr removePiece (board gs) (capturedSquares m)
    dst     = last (from m : path m)

-- aplica uma lista de movimentos, devolve o novo estado do jogo ou um erro caso algum movimento seja ilegal
playMoves :: GameState -> [Move] -> Either MoveError GameState
playMoves = foldM applyMove



-- o jogador que não tem movimentos legais perde
winner :: GameState -> Maybe Color
winner gs
  | null (legalMoves gs) = Just (opponent (turn gs))
  | otherwise            = Nothing

pieceValue :: Piece -> Int
pieceValue (Piece _ Man)  = 1
pieceValue (Piece _ King) = 2


material :: Color -> Board -> Int
material col = foldr ((+) . pieceValue . snd) 0 . piecesOf col


countKings :: Color -> Board -> Int
countKings col = length . filter ((== King) . kind . snd) . piecesOf col


materialBalance :: Board -> Int
materialBalance b = material White b - material Black b