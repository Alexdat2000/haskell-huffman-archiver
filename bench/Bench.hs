{-# LANGUAGE NumericUnderscores #-}

module Main (main) where

import Compress (compress)
import Criterion.Main
import Data.ByteString qualified as B
import Decompress (decompress)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)

-- should compress completely
uniform100k :: B.ByteString
uniform100k = B.replicate 100_000 0x42

-- should compress partially
sparse100k :: B.ByteString
sparse100k = B.pack . take 100_000 $ cycle [0, 1]

-- should not compress
cyclic100k :: B.ByteString
cyclic100k = B.pack . take 100_000 $ cycle [0 .. 255]

compressToBytes :: B.ByteString -> IO B.ByteString
compressToBytes input =
  withSystemTempDirectory "huffman-bench" $ \dir -> do
    let src = dir </> "src"
        arc = dir </> "arc"
    B.writeFile src input
    compress src arc
    B.readFile arc

benchCompress :: B.ByteString -> Benchmarkable
benchCompress input = nfIO $
  withSystemTempDirectory "huffman-bench" $ \dir -> do
    B.writeFile (dir </> "src") input
    compress (dir </> "src") (dir </> "arc")

benchDecompress :: B.ByteString -> IO Benchmarkable
benchDecompress input = do
  arcBytes <- compressToBytes input
  pure $
    nfIO $
      withSystemTempDirectory "huffman-bench" $ \dir -> do
        B.writeFile (dir </> "arc") arcBytes
        decompress (dir </> "arc") (dir </> "dst")

reportRatio :: String -> B.ByteString -> IO ()
reportRatio label input = do
  arcBytes <- compressToBytes input
  let origSz = B.length input
      arcSz = B.length arcBytes
      pct = (100 * arcSz + origSz `div` 2) `div` origSz
  putStrLn $
    label
      ++ ":  "
      ++ show origSz
      ++ " B  →  "
      ++ show arcSz
      ++ " B"
      ++ "  ("
      ++ show pct
      ++ "% of original)"

main :: IO ()
main = do
  putStrLn "Compression ratios"
  reportRatio "uniform" uniform100k
  reportRatio "cyclic"  cyclic100k
  reportRatio "sparse"  sparse100k
  putStrLn ""

  decUniform <- benchDecompress uniform100k
  decCyclic <- benchDecompress cyclic100k
  decSparse <- benchDecompress sparse100k

  defaultMain
    [ bgroup
        "compress"
        [ bench "uniform" (benchCompress uniform100k),
          bench "cyclic"  (benchCompress cyclic100k),
          bench "sparse"  (benchCompress sparse100k)
        ],
      bgroup
        "decompress"
        [ bench "uniform" decUniform,
          bench "cyclic"  decCyclic,
          bench "sparse"  decSparse
        ]
    ]
