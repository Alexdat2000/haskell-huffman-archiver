module HuffmanTree
  ( HuffmanTrieNode(..)
  , buildHuffmanTrieNode
  , buildCodeTable
  , buildCodes
  ) where

import Data.Array (Array, accumArray)
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Word (Word8)

data HuffmanTrieNode
  = Leaf
      { frequency :: !Int
      , symbol    :: !Word8
      }
  | Node
      { frequency  :: !Int
      , minSymbol  :: !Word8
      , leftChild  :: !HuffmanTrieNode
      , rightChild :: !HuffmanTrieNode
      }
  deriving stock (Show, Eq)

instance Ord HuffmanTrieNode where
  compare a b = compare (nodeSortKey a) (nodeSortKey b)

nodeSortKey :: HuffmanTrieNode -> (Int, Word8)
nodeSortKey (Leaf f s)     = (f, s)
nodeSortKey (Node f m _ _) = (f, m)

getMinSymbol :: HuffmanTrieNode -> Word8
getMinSymbol (Leaf _ s)     = s
getMinSymbol (Node _ m _ _) = m

buildCodeTable :: HuffmanTrieNode -> Array Int [Bool]
buildCodeTable (Leaf _ s) =
  accumArray (\_ x -> x) [] (0, 255) [(fromIntegral s, [False])]
buildCodeTable root =
  accumArray (\_ x -> x) [] (0, 255) (go [] root)
  where
    go :: [Bool] -> HuffmanTrieNode -> [(Int, [Bool])]
    go acc (Leaf _ s)     = [(fromIntegral s, reverse acc)]
    go acc (Node _ _ l r) = go (False : acc) l ++ go (True : acc) r

buildCodes :: [(Word8, Int)] -> Array Int [Bool]
buildCodes freqs = case buildHuffmanTrieNode freqs of
  Nothing   -> accumArray (\_ x -> x) [] (0, 255) []
  Just tree -> buildCodeTable tree

buildHuffmanTrieNode :: [(Word8, Int)] -> Maybe HuffmanTrieNode
buildHuffmanTrieNode entries =
  build (Set.fromList [Leaf f s | (s, f) <- entries, f > 0])
  where
    build :: Set HuffmanTrieNode -> Maybe HuffmanTrieNode
    build pq = do
      (a, pq1) <- Set.minView pq
      case Set.minView pq1 of
        Nothing       -> Just a
        Just (b, pq2) -> build $
          Set.insert (Node (frequency a + frequency b)
                           (min (getMinSymbol a) (getMinSymbol b))
                           a b)
                     pq2
