import std/strutils

# Package
version = "0.2.0"
author = "Alex Lachance"
description = "Converts TRNSYS simulation time into Excel serial datetimes"
license = "MIT"
srcDir = "src"

# Dependencies
requires "nim >= 2.2.12"

# Config
type Mode = object
  name: string
  flags: seq[string]
  dirPrefix: string

const
  dllName = "type3800"
  dllFile = dllName & ".dll"
  dllDir = "build/dll"
  cacheDir = "build/nimcache"
  distDir = "dist"
  proformaDir = "build/proformas"
  studioCategory = "Utility (Addons)/Excel Serial Datetime"
  zigcc = "scripts/zigcc.bat"
  target = "x86_64-windows-gnu"
  trnLib = "C:/TRNSYS18/Exe/TRNDll64.lib"

  releaseMode = Mode(name: "release", flags: @["-d:release", "--opt:speed"], dirPrefix: "ReleaseDLLs")
  debugMode = Mode(name: "debug", flags: @["-d:debug", "--linedir:on"], dirPrefix: "DebugDLLs")

# Build
proc compileDll(mode: Mode) =
  let dir = dllDir & "/" & mode.dirPrefix

  if not fileExists(zigcc):
    quit("Missing zig cc wrapper: " & zigcc)
  if not fileExists(trnLib):
    quit("Missing TRNSYS import library: " & trnLib)

  mkDir dir

  var args: seq[string]
  args.add "nim c"
  args.add "--app:lib"
  args.add "--os:windows"
  args.add "--cpu:amd64"
  args.add "--cc:clang"
  args.add "--clang.exe:" & zigcc
  args.add "--clang.linkerexe:" & zigcc
  args.add "--passC:--target=" & target
  args.add "--passL:--target=" & target
  args.add "--passL:" & trnLib
  args.add "--nimcache:" & cacheDir & "/" & mode.name
  args.add "--out:" & dir & "/" & dllFile
  args.add mode.flags
  args.add srcDir & "/" & dllName & ".nim"

  exec args.join(" ")

proc compileAllDlls() =
  if dirExists(dllDir):
    rmDir dllDir

  compileDll(releaseMode)
  compileDll(debugMode)

proc buildPackage() =
  if dirExists(distDir):
    rmDir distDir
  if dirExists(proformaDir):
    rmDir proformaDir

  # trn mirrors this folder into Studio/Proformas, where subfolders are the categories.
  cpDir "proformas", proformaDir & "/" & studioCategory

  exec "trn build"

# Tasks
task bin, "Build all DLLs":
  compileAllDlls()

task dist, "Build all DLLs and the trn package":
  compileAllDlls()
  buildPackage()

task deploy, "Build the trn package and install it":
  compileAllDlls()
  buildPackage()
  exec "trn install " & distDir & "/excel-serial-datetime-" & version & "-trnsys18-x64.trnpkg"

task release64, "Build the 64-bit release DLL":
  compileDll(releaseMode)

task debug64, "Build the 64-bit debug DLL":
  compileDll(debugMode)
