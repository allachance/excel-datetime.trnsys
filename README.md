# excel-datetime.trnsys

TRNSYS component (Type3800) that converts simulation time into the Excel Serial Datetime format.

## Purpose

Type3800 bridges TRNSYS simulation outputs with spreadsheet tools such as Microsoft Excel by converting TRNSYS simulation time into Excel’s serial datetime format. This makes it easier to analyze, graph, and post-process TRNSYS results directly in Excel.

## Requirements

- TRNSYS 18 (64-bit)


## Installation

### With trn

Install with [trn](https://github.com/allachance/trn):

```powershell
trn install https://github.com/allachance/excel-datetime.trnsys
```

It installs as `excel-datetime`. To update it later:

```powershell
trn update excel-datetime
```

### Manual

1. Download the `.trnpkg` file from
   [GitHub Releases](https://github.com/allachance/excel-datetime.trnsys/releases).
2. Change its extension to `.zip` and extract it.
3. Copy the `Studio` and `UserLib` folders into your TRNSYS directory
   (`C:\TRNSYS18` by default).

### After installing

Restart TRNSYS Studio, then find the component under:

**Utility (Addons) > Excel Serial Datetime**.

## Configuration

### Parameters

- _`Mode`_ (`integer`, default: `1`)

  How multi-year simulations are handled:
  - `1`: time accumulates across years
  - `2`: time loops within the reference year

- _`Reference Year`_ (`integer`, default: `2025`)

  Simulation starting year. It must be between `1901` and `3000`.

### Output

- _`Serial Date`_ (`number`, days)

  Serial number compatible with Excel datetime.

> [!NOTE]  
> TRNSYS years always have 8,760 hours, so February 29 is never simulated.
> In a leap year, the output jumps from February 28 to March 1. To avoid this gap,
> choose a non-leap reference year. 

## Usage

### In TRNSYS

Connect `Serial Date` to a printer such as Type 25, alongside your other outputs.
See the [example deck](Examples/serial-datetime.dck).

### In Excel

To display `Serial Date` as a datetime in Excel, change the cell format. The value stays a number, so sorting, charts and calculations still work:

1. Select the `Serial Date` column and press `Ctrl+1`.
2. Under **Number** > **Custom**, enter this in **Type**:

```text
yyyy-mm-dd hh:mm:ss
```
