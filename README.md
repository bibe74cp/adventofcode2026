# adventofcode2026 - Advent of Code 2026 in T-SQL

> When all you have is a hammer, everything looks like a nail.

Solutions to the [Advent of Code 2026](https://adventofcode.com/2026) puzzles, written entirely in T-SQL and run on SQL Server 2025 in Docker.

Last year's (almost complete) solutions are in [bibe74cp/adventofcode2025](https://github.com/bibe74cp/adventofcode2025).

## About Advent of Code

[Advent of Code](https://adventofcode.com/2026/about) is an Advent calendar of small programming puzzles created by [Eric Wastl](https://was.tl/). The puzzles suit a range of skill levels and can be solved in any programming language (or, here, in a query language).

- Every puzzle is built to have a solution that runs in about 15 seconds on decade-old hardware, so no special machine is needed.
- Each puzzle has two parts. Part 2 unlocks once Part 1 is solved, and each part earns one star (shown as `*` on the calendar).
- Puzzles unlock every day starting **December 1st at midnight EST (UTC-5)**, which is 06:00 CET.
- The 2026 edition has **fewer days than the original 25**: the event keeps starting on December 1st, with a daily release that ends in mid-December (as in 2025, when it ran for 12 days). Check the [calendar](https://adventofcode.com/2026) for the current number of puzzles.
- The 2026 calendar is an ASCII-art scene with a small train / locomotive theme.
- The global leaderboard has been removed. [Private leaderboards](https://adventofcode.com/2026/leaderboard/private) are still available, each with the rules set by its owner.
- The official stance on AI is "No": the puzzles are meant to be solved by humans.
- Login is via OAuth (GitHub, Google, Twitter/X, Reddit), so credentials are never shared with Advent of Code.

### Useful links

| Page | URL |
| --- | --- |
| Calendar | <https://adventofcode.com/2026> |
| About / FAQ | <https://adventofcode.com/2026/about> |
| Events | <https://adventofcode.com/2026/events> |
| AoC++ (support) | <https://adventofcode.com/2026/support> |
| Sponsors | <https://adventofcode.com/2026/sponsors> |
| Private leaderboards | <https://adventofcode.com/2026/leaderboard/private> |
| Stats | <https://adventofcode.com/2026/stats> |
| Shop | <https://adventofcode.com/2026/shop> |

## Puzzles

| Day | Title | Script | Part 1 | Part 2 |
| --- | --- | --- | --- | --- |
| [1](https://adventofcode.com/2026/day/1) | Dusty Shed | [`AdventOfCode2026_01_day1.sql`](AdventOfCode2026_01_day1.sql) | :star: | :star: |
| [2](https://adventofcode.com/2026/day/2) | | [`AdventOfCode2026_02_day2.sql`](AdventOfCode2026_02_day2.sql) | | |

## Project structure

```text
.
├── AdventOfCode2026.slnx            SSMS solution
├── AdventOfCode2026.ssmssqlproj     SSMS SQL scripts project
├── AdventOfCode2026_00_setup.sql    Creates the database and the [input] schema
├── AdventOfCode2026_01_day1.sql     Day 1 solution
├── AdventOfCode2026_NN_dayN.sql     One script per day, in numeric order
├── docker-compose.yml               SQL Server 2025 container
└── inputs/                          Puzzle inputs and samples (mounted as /var/aoc)
    ├── sample_DNNPn.txt
    └── input_DNNPn.txt
```

## How it works

1. Create a `.env` file (it is git-ignored) with the SA password:

   ```text
   MSSQL_SA_PASSWORD=<a strong password>
   ```

2. Start SQL Server:

   ```sh
   docker compose up -d
   ```

   The `inputs/` folder is mounted into the container as `/var/aoc`, so there is no need to copy files in.

3. Save each day's puzzle input as `inputs/input_DNNPn.txt` and, optionally, the example as `inputs/sample_DNNPn.txt` (for example `input_D01P1.txt`).

4. Open `AdventOfCode2026.slnx` in SSMS 22 (or the `.ssmssqlproj` in any SSMS version), connect to `localhost` as `sa` and run `AdventOfCode2026_00_setup.sql` once.

5. Run the script for the day you want. Each script:
   - loads the data with `BULK INSERT` into an `input.dayNN` table;
   - switches between the sample and the real input by toggling the `/* ... --*/` comment around the two `BULK INSERT` statements;
   - returns the answers as `response1` / `response2` rows.

## Puzzle inputs and puzzle text

Advent of Code is *free to use, not free to copy*. Per the [about page](https://adventofcode.com/2026/about), public repositories should include neither the puzzle text nor personal puzzle inputs. This repo therefore only contains the solutions, and the files in `inputs/` should be replaced with your own inputs.

## Disclaimer

This is a personal, for-fun project. It is not affiliated with Advent of Code or Eric Wastl.
