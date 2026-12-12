import std/strutils

# Package
version = "0.3.0"
author = "Alex Lachance"
description = "Converts TRNSYS simulation time into Excel serial datetimes"
license = "MIT"
srcDir = "src"

# Dependencies
requires "nim >= 2.2.12"

# Config
type
  Mode = object
    name: string
    flags: seq[string]
    dirPrefix: string

  Arch = object
    name: string ## trn.toml table: x64 is TRNSYS 18 64-bit, x86 is TRNSYS 18 32-bit and TRNSYS 17.
    cpu: string
    target: string
    trnLib: string
    tmfFile: string

const
  dllName = "type3800"
  dllFile = dllName & ".dll"
  dllDir = "build/dll"
  cacheDir = "build/nimcache"
  distDir = "dist"
  proformaDir = "build/proformas"
  studioCategory = "Utility (Addons)/Excel Serial Datetime"
  zigcc = "scripts/zigcc.bat"

  releaseMode = Mode(name: "release", flags: @["-d:release", "--opt:speed"], dirPrefix: "ReleaseDLLs")
  debugMode = Mode(name: "debug", flags: @["-d:debug", "--linedir:on"], dirPrefix: "DebugDLLs")

  x64 = Arch(name: "x64", cpu: "amd64", target: "x86_64-windows-gnu", trnLib: "C:/TRNSYS18/Exe/TRNDll64.lib", tmfFile: "Type3800_x64.tmf")
  x86 = Arch(name: "x86", cpu: "i386", target: "x86-windows-gnu", trnLib: "C:/Trnsys17/Exe/TRNDll.lib", tmfFile: "Type3800_x86.tmf")

# Build
proc compileDll(mode: Mode, arch: Arch) =
  let dir = dllDir & "/" & arch.name & "/" & mode.dirPrefix

  if not fileExists(zigcc):
    quit("Missing zig cc wrapper: " & zigcc)
  if not fileExists(arch.trnLib):
    quit("Missing TRNSYS import library: " & arch.trnLib)

  mkDir dir

  var args: seq[string]
  args.add "nim c"
  args.add "--app:lib"
  args.add "--os:windows"
  args.add "--cpu:" & arch.cpu
  args.add "--cc:clang"
  args.add "--clang.exe:" & zigcc
  args.add "--clang.linkerexe:" & zigcc
  args.add "--passC:--target=" & arch.target
  args.add "--passL:--target=" & arch.target
  args.add "--passL:" & arch.trnLib
  args.add "--nimcache:" & cacheDir & "/" & arch.name & "/" & mode.name
  args.add "--out:" & dir & "/" & dllFile
  args.add mode.flags
  args.add srcDir & "/" & dllName & ".nim"

  exec args.join(" ")

proc compileAllDlls() =
  if dirExists(dllDir):
    rmDir dllDir

  for arch in [x64, x86]:
    compileDll(releaseMode, arch)
    compileDll(debugMode, arch)

proc buildPackage() =
  if "version = \"" & version & "\"" notin readFile("trn.toml"):
    quit("trn.toml version must match type3800.nimble: " & version)
  if dirExists(distDir):
    rmDir distDir
  if dirExists(proformaDir):
    rmDir proformaDir

  # trn mirrors each arch's folder into Studio/Proformas, where subfolders are the categories.
  for arch in [x64, x86]:
    let dir = proformaDir & "/" & arch.name & "/" & studioCategory
    mkDir dir
    cpFile "proformas/Type3800.bmp", dir & "/Type3800.bmp"
    cpFile "proformas/" & arch.tmfFile, dir & "/Type3800.tmf"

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
  exec "trn install " & distDir & "/excel_datetime-" & version & "-x64.trnpkg"

task release64, "Build the 64-bit release DLL":
  compileDll(releaseMode, x64)

task debug64, "Build the 64-bit debug DLL":
  compileDll(debugMode, x64)

task release32, "Build the 32-bit release DLL":
  compileDll(releaseMode, x86)

task debug32, "Build the 32-bit debug DLL":
  compileDll(debugMode, x86)
