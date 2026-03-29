module Main (main) where

import Options.Applicative

import Compress (compress)
import Decompress (decompress)

data Mode
  = CompressMode   FilePath FilePath
  | DecompressMode FilePath FilePath
  deriving stock (Show)

argArchive :: Parser FilePath
argArchive = strArgument (help "Archive file path")

argFile :: Parser FilePath
argFile = strArgument (help "Input or output file path")

compressParser :: Parser Mode
compressParser =
  flag' () (short 'c' <> help "Compress FILE into ARCHIVE")
  *> (CompressMode <$> argArchive <*> argFile)

decompressParser :: Parser Mode
decompressParser =
  flag' () (short 'd' <> help "Decompress ARCHIVE into FILE")
  *> (DecompressMode <$> argArchive <*> argFile)

modeParser :: Parser Mode
modeParser = compressParser <|> decompressParser

main :: IO ()
main = do
  mode <- execParser $
    info (helper <*> modeParser)
      ( fullDesc
     <> progDesc "Huffman archiver: compress or decompress a single file"
     <> header   "archiver - Huffman archiver" )
  case mode of
    CompressMode   archive file -> compress   file archive
    DecompressMode archive file -> decompress archive file
