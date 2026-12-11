## Runs the test deck in TRNSYS, which loads the installed Type3800: run `nimble deploy` first.

import std/[os, osproc, strutils, unittest]

import ../src/datetime

const
  TrnExe = "C:/TRNSYS18/Exe/TrnEXE64.exe"
  Deck = currentSourcePath().changeFileExt("dck")
  Output = Deck.changeFileExt("out")

suite "TRNSYS deck":
  test "prints the serial dates of both modes":
    removeFile(Output) # A failed run must not pass on an old file.
    require execCmd(quoteShellCommand([TrnExe, Deck, "/n", "/h"])) == 0

    var rows = 0
    for line in lines(Output):
      let fields = line.splitWhitespace()
      # The time 0 row holds the initial output value rather than a converted date.
      if fields.len == 3 and fields[0] != "TIME" and parseFloat(fields[0]) > 0.0:
        let time = parseFloat(fields[0])
        check parseFloat(fields[1]) == excelSerialDatetime(time, smAccumulate, 2024)
        check parseFloat(fields[2]) == excelSerialDatetime(time, smLoop, 2024)
        inc rows
    check rows == 8784
