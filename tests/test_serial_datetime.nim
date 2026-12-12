## Runs the test deck in TRNSYS, which loads the installed Type3800: run `nimble deploy` first.
## Needs trnrun on PATH (`py -m pip install trnrun`, then add its trnrun\bin folder to PATH).

import std/[os, osproc, unittest]

const
  TrnExe = "C:/TRNSYS18/Exe/TrnEXE64.exe"
  Deck = currentSourcePath().changeFileExt("dck")

suite "TRNSYS deck":
  test "runs without errors":
    let trnrun = findExe("trnrun")
    if trnrun.len == 0:
      checkpoint "trnrun not found on PATH: run `py -m pip install trnrun`, then add its trnrun\\bin folder to PATH"
    require trnrun.len > 0
    # trnrun exits non-zero on fatal errors in the .log, which TrnEXE's own exit code does not report.
    check execCmd(quoteShellCommand([trnrun, Deck, "--trnexePath:" & TrnExe,
      "--watchTimeout:120000", "--killOnTimeout:true", "--severity:Fatal"])) == 0
