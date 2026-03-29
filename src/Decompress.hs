module Decompress
  ( decompress
  , decode
  ) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.Word (Word8)
import Data.Bits (testBit)

import Format (dataOffset, decodeHeader)
import HuffmanTree (HuffmanTrieNode(..), buildHuffmanTrieNode)

unpackBits :: ByteString -> [Bool]
unpackBits = concatMap byteBits . ByteString.unpack
  where
    byteBits :: Word8 -> [Bool]
    byteBits b = [testBit b i | i <- [7, 6 .. 0]]

decode :: HuffmanTrieNode -> Int -> ByteString -> [Word8]
decode tree originalSize bs = go tree (unpackBits bs) originalSize
  where
    go :: HuffmanTrieNode -> [Bool] -> Int -> [Word8]
    go _              _        0    = []
    go (Leaf _ s)     bits     left = s : go tree bits (left - 1)
    go (Node _ _ l r) (b:bits) left = go (if b then r else l) bits left
    go (Node {}) []       _    = []

decompress :: FilePath -> FilePath -> IO ()
decompress inPath outPath = do
  content <- ByteString.readFile inPath
  let (origSize, freqs) = decodeHeader content
      dataBytes         = ByteString.drop dataOffset content
  case buildHuffmanTrieNode freqs of
    Nothing   -> ByteString.writeFile outPath ByteString.empty
    Just tree -> ByteString.writeFile outPath (ByteString.pack (decode tree origSize dataBytes))
