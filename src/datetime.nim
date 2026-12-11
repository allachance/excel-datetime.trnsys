## Conversion of TRNSYS simulation time to Excel serial dates.

import std/math
from std/times import isLeapYear

type SerialMode* = enum
  smAccumulate = 1 ## Time accumulates over multiple years from the reference year.
  smLoop = 2 ## Time loops within the reference year.

const
  HoursPerYear = 8760.0
  ExcelEpoch = 693593 ## Days from 0001-01-01 to 1899-12-30 (Gregorian).
  March1 = 59 ## Zero-based day of a non-leap year.

func excelSerialDatetime*(time: float, mode: SerialMode, referenceYear: int): float =
  ## Excel serial datetime of simulation `time` (hours). TRNSYS years have no
  ## February 29, so it is skipped when the calendar year is a leap year.
  let
    year =
      case mode
      of smAccumulate: referenceYear + int(time / HoursPerYear)
      of smLoop: referenceYear
    priorYears = year - 1
    januaryFirst =
      365 * priorYears + priorYears div 4 - priorYears div 100 + priorYears div 400 - ExcelEpoch
    hourOfYear = time mod HoursPerYear
    dayOfYear = int(hourOfYear / 24.0)
    leapDay = ord(isLeapYear(year) and dayOfYear >= March1)

  result = float(januaryFirst + dayOfYear + leapDay) + (hourOfYear mod 24.0) / 24.0
