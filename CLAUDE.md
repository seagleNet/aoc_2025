# Advent of Code 2025 in Odin

The user is learning Odin by solving these puzzles themselves.

## Layout

Each day lives in its own `day_XX/` directory:

- `main.odin`: `package main`, with `part_1` / `part_2` procs
- `example.txt`: the example input from the puzzle text
- `input.txt`: the real puzzle input

`INPUT_FILE :: "input.txt"` is a path relative to the working directory, so run from inside the day's directory:

```sh
cd day_XX && odin run .
```

To run on the example without touching `main.odin`, copy it to a scratch location with `INPUT_FILE` set to `"example.txt"`, then run it with `odin run <file> -file`.

## Checks

The editor runs `-vet -strict-style -vet-cast -vet-tabs` through OLS. Run `odin check day_XX -vet -strict-style -vet-cast -vet-tabs` to get the same results.

## Git

One commit per finished day or part, e.g. `day_05: add completed code, part 1`.
