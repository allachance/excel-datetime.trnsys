import std/unittest

import ../src/datetime

suite "Excel serial date":
  test "matches the reference simulation output":
    check excelSerialDatetime(0.25, smAccumulate, 2025) == 45658.010416666664
    check excelSerialDatetime(167.75, smAccumulate, 2025) == 45664.989583333336
    check excelSerialDatetime(8759.75, smAccumulate, 2025) == 46022.989583333336

  test "accumulates or loops past the reference year":
    check excelSerialDatetime(8760.0, smAccumulate, 2025) == 46023.0 # 2026-01-01
    check excelSerialDatetime(8760.0, smLoop, 2025) == 45658.0 # 2025-01-01

  test "skips February 29 in leap years":
    check excelSerialDatetime(58 * 24.0, smLoop, 2024) == 45350.0 # 2024-02-28
    check excelSerialDatetime(59 * 24.0, smLoop, 2024) == 45352.0 # 2024-03-01
    check excelSerialDatetime(59 * 24.0, smLoop, 2100) == 73110.0 # 2100-03-01, not a leap year
