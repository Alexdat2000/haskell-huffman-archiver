module Compress
  ( compress
  ) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.Array ((!))
import Data.Word (Word8)
import Data.Bits (shiftL, (.|.))

import Format (encodeHeader)
import Frequencies (byteFreqs)
import HuffmanTree (buildCodes)

packBits :: [Bool] -> ByteString
packBits = output . foldl step ([], 0, 0)
  where
    step :: ([Word8], Word8, Int) -> Bool -> ([Word8], Word8, Int)
    step (out, acc, n) b =
      let acc' = (acc `shiftL` 1) .|. if b then 1 else 0
      in if n == 7
           then (acc' : out, 0, 0)
           else (out, acc', n + 1)

    output :: ([Word8], Word8, Int) -> ByteString
    output (out, _,   0) = ByteString.pack (reverse out)
    output (out, acc, n) = ByteString.pack (reverse (acc `shiftL` (8 - n) : out))

compress :: FilePath -> FilePath -> IO ()
compress inPath outPath = do
  input <- ByteString.readFile inPath
  let freqArr  = byteFreqs input
      origSize = ByteString.length input
      header   = encodeHeader origSize freqArr
      freqs    = [(fromIntegral i, freqArr ! i) | i <- [0..255], freqArr ! i > 0] :: [(Word8, Int)]
      codeTable = buildCodes freqs
      bits      = concatMap (\b -> codeTable ! fromIntegral b) (ByteString.unpack input)
  ByteString.writeFile outPath (header `ByteString.append` packBits bits)
