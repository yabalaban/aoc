# Advent of Code

My Advent of Code solutions, organized by year. The language changes with the season, from Python and Swift to OCaml and Ravel.

| Year | Language | Solutions |
| --- | --- | --- |
| 2026 | Ravel | [Days 1–3](2026/) |
| 2025 | OCaml, Ravel | [OCaml days 1–9](2025/lib/) · [Ravel ports of days 1 and 5](2025/ravel/) |
| 2024 | Python | [Days 1–25](2024/) |
| 2023 | Swift | [Days 1–25](2023/Sources/2023/), with notebooks for [day 24, part 2](2023/day24pt2.ipynb) and [day 25](2023/day25.ipynb) |
| 2016 | Python | [Day 1 · No Time for a Taxicab](2016/day1.py) |
| 2015 | Python | [Day 1 · Not Quite Lisp](2015/day1.py) |

## Run the 2026 solutions

Build the `ravel` CLI from the current `main` branch of [Ravel](https://github.com/yabalaban/ravel-lang#run-the-examples) and make it available on your `PATH`. Day 3 uses the grid enumeration and pair helpers from that branch.

Put your puzzle inputs in `2026/input/day1.txt`, `2026/input/day2.txt`, and `2026/input/day3.txt`. Git ignores these files. From the root of this repository, run the solution you want:

```sh
ravel run 2026/day1_dusty_shed.rl
ravel run 2026/day2_fulminating_farmland.rl
ravel run 2026/day3_foggy_forest.rl
```

Each command prints both part answers as JSON.

## Run the 2025 Ravel ports

Put your inputs in `2025/ravel/input/day1.txt` and `2025/ravel/input/day5.txt`. Git ignores this input directory.

```sh
ravel run 2025/ravel/day1_safe_secret.rl
ravel run 2025/ravel/day5_cafeteria.rl
```

- **Day 1** uses Ravel's existing dial-rotation example. A text pattern parses the direction and distance, and one fold computes both answers.
- **Day 5** parses both input sections directly and checks membership with nested `count` and `any` queries. The union calculation tracks the rightmost covered ID and counts only newly covered IDs. The sort key `{ ((lo, _)) => lo }` destructures one tuple argument.
