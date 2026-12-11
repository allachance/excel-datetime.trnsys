## TRNSYS Type3800: outputs the simulation time as an Excel serial datetime.

import bindings/trnsys
import datetime

proc TYPE3800() {.cdecl, exportc: "TYPE3800", dynlib.} =
  ## TRNSYS entry point, called by the kernel at each simulation phase.
  # ------------------------------------------------------------
  # VERSION
  # ------------------------------------------------------------
  if getIsVersionSigningTime() != 0:
    setTypeVersion(17)
    return

  # ------------------------------------------------------------
  # END OF TIMESTEP / END OF SIMULATION
  # ------------------------------------------------------------
  if getIsLastCallOfSimulation() != 0 or getIsEndOfTimestep() != 0:
    # Parameters are read on every call because a deck may hold several Type3800 units.
    let
      mode = if int(getParameterValue(1)) == ord(smLoop): smLoop else: smAccumulate
      referenceYear = int(getParameterValue(2))
      simulationTime = getSimulationTime()
      serialDatetime = excelSerialDatetime(simulationTime, mode, referenceYear)

    setOutputValue(1, serialDatetime)
    return

  # ------------------------------------------------------------
  # INITIALIZATION
  # ------------------------------------------------------------
  if getIsFirstCallOfSimulation() != 0:
    setNumberOfParameters(2)
    setNumberOfInputs(0)
    setNumberOfDerivatives(0)
    setNumberOfOutputs(1)
    setIterationMode(3)
    setNumberStoredVariables(0, 0)
    setNumberOfDiscreteControls(0)
    return

  # ------------------------------------------------------------
  # START OF SIMULATION
  # ------------------------------------------------------------
  if getIsStartTime() != 0:
    if int(getParameterValue(1)) notin 1..2:
      foundBadParameter(1, "Fatal", "Mode must be 1 or 2")

    if int(getParameterValue(2)) notin 1901..3000:
      foundBadParameter(2, "Fatal", "Reference year must be between 1901 and 3000")

    setOutputValue(1, 0.0)
    return

  # ------------------------------------------------------------
  # RE-READ PARAMETERS
  # ------------------------------------------------------------
  if getIsReReadParameters() != 0:
    discard

  # ------------------------------------------------------------
  # MAIN CODE
  # ------------------------------------------------------------
  # This type has no main calculation.
