# Advent of Code 2025 in Odin

The user is learning Odin by solving these puzzles themselves.

## Helping

- Give small hints, one step at a time. Never suggest the overall approach or algorithm unless explicitly asked for it.
- Use the user's own variable and proc names. Explain any new name or term before using it.
- One fix or idea per message. When several things are wrong, name the most important and mention that more follow.
- Before saying code is correct, run it on `example.txt` and `input.txt`.

## Layout

Each day lives in its own `day_XX/` directory:

- `main.odin`: `package main`, with `part_1` / `part_2` procs
- `example.txt`: the example input from the puzzle text
- `input.txt`: the real puzzle input

In `main.odin`, all part 1 code comes first and part 2 code is added after it, so a part 2 commit only adds lines.

`INPUT_FILE :: "input.txt"` is a path relative to the working directory, so run from inside the day's directory:

```sh
cd day_XX && odin run .
```

To run on the example without touching `main.odin`, copy it to a scratch location with `INPUT_FILE` set to `"example.txt"`, then run it with `odin run <file> -file`.

## Checks

The editor runs these flags through OLS (`~/.config/nvim/lua/plugins/odin.lua`). Run the same check with:

```sh
odin check day_XX -vet -strict-style -vet-tabs -vet-unused-procedures -vet-packages:main -vet-uninitialized -vet-nil-deref -vet-using-param -disallow-do -warnings-as-errors
```

## Rating solutions

When asked to rate a solution, score it out of 10 using these categories. Half points are allowed.

| Category | Points | What earns full points |
|---|---|---|
| Correctness | 4 | Right answer on `example.txt` and `input.txt`. |
| Approach | 2 | Sensible algorithm for the input size, runs in about a second or less, no needless repeated work. |
| Readability | 2 | Clear names, procs that each do one job, no dead or commented-out code, no redundant variables or flags. |
| Odin practices | 1 | Idiomatic Odin (direct `return`s, braces rather than `do`, no needless parentheses), allocations freed, errors from file reading and parsing handled. |
| Checks | 1 | The `odin check` command under Checks reports nothing. |

Check correctness only with `example.txt` and `input.txt`. Don't write extra test inputs.

A wrong answer on the real input caps the total at 4.

10 means both answers are right and there's nothing left to change. Give it when earned; don't hold it back over matters of taste.

When rating, show the score per category, then the total, then each deduction with a `file:line` reference and what would fix it.

## Git

One commit per finished day or part, e.g. `day_05: add completed code, part 1`.

Fixes to part 1 code made while working on part 2 are amended into the part 1 commit, not included in the part 2 commit.
