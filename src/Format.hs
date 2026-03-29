module Format
  ( dataOffset
  , encodeHeader
  , decodeHeader
  ) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.Array (Array, (!))
import Data.Word (Word8)
import Data.Bits (shiftL, shiftR, (.&.))

dataOffset :: Int
dataOffset = 1028

writeInt32LE :: Int -> [Word8]
writeInt32LE n =
  [ fromIntegral  (n              .&. 0xFF)
  , fromIntegral ((n `shiftR`  8) .&. 0xFF)
  , fromIntegral ((n `shiftR` 16) .&. 0xFF)
  , fromIntegral ((n `shiftR` 24) .&. 0xFF)
  ]

readInt32LE :: ByteString -> Int -> Int
readInt32LE bs off =
      fromIntegral (ByteString.index bs  off)
  +   fromIntegral (ByteString.index bs (off + 1)) `shiftL`  8
  +   fromIntegral (ByteString.index bs (off + 2)) `shiftL` 16
  +   fromIntegral (ByteString.index bs (off + 3)) `shiftL` 24

encodeHeader :: Int -> Array Int Int -> ByteString
encodeHeader origSize freqArr = ByteString.pack $
  writeInt32LE origSize
  ++ concatMap (\i -> writeInt32LE (freqArr ! i)) [0..255]

decodeHeader :: ByteString -> (Int, [(Word8, Int)])
decodeHeader bs = (origSize, freqs)
  where
    origSize = readInt32LE bs 0
    freqs :: [(Word8, Int)]
    freqs    = [ (fromIntegral i, readInt32LE bs (4 + i * 4))
               | i <- [0..255 :: Int]
               , readInt32LE bs (4 + i * 4) > 0
               ]
