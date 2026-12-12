I'm inferring the puzzle from your code: count squares whose four corners are all `#`, axis-aligned in part 1, and also tilted in part 2. The main improvements:

**1. Store points, not a grid.** `preprocess_input` returns a lazy `Stream`, so the whole parse reruns for every size. You also do a lot of `Enum.at` on lists (O(n) each) and call `String.to_atom` on every character, which creates atoms needlessly. A `MapSet` of `#` coordinates fixes all of that.

**2. Describe a square by its edge vector.** Your `rotation` bounding-box trick is correct, but you slide a window over every position of every size just to check four cells. A square is fully determined by one corner and one edge vector `(a, b)`. The other two corners are the first two shifted by `(-b, a)`. Requiring `a > 0` and `b >= 0` counts each square exactly once, because the four rotations of the edge vector include exactly one with `a > 0, b >= 0`. Part 1 is the `b == 0` case, and part 2 is every `b >= 0`, which matches your rotation 0 through `size - 2`.

**3. Drop the special case.** Your `is_square(lists, 0, _)` clause is just the general clause with `rotation = 0`, so it's redundant.

```elixir
defmodule Day3 do
  def run(input) do
    points = parse(input)

    IO.inspect(count_squares(points, :axis_aligned), label: "part 1")
    IO.inspect(count_squares(points, :all), label: "part 2")
  end

  @spec parse(String.t()) :: MapSet.t({integer(), integer()})
  def parse(input) do
    for {line, y} <- input |> String.split("\n", trim: true) |> Enum.with_index(),
        {?#, x} <- line |> String.to_charlist() |> Enum.with_index(),
        into: MapSet.new(),
        do: {x, y}
  end

  @spec count_squares(MapSet.t(), :axis_aligned | :all) :: non_neg_integer()
  def count_squares(points, mode) do
    list = MapSet.to_list(points)

    for {x0, y0} <- list,
        {x1, y1} <- list,
        edge_ok?(x1 - x0, y1 - y0, mode),
        MapSet.member?(points, {x1 - (y1 - y0), y1 + (x1 - x0)}),
        MapSet.member?(points, {x0 - (y1 - y0), y0 + (x1 - x0)}),
        reduce: 0 do
      n -> n + 1
    end
  end

  defp edge_ok?(a, b, :axis_aligned), do: a > 0 and b == 0
  defp edge_ok?(a, b, :all), do: a > 0 and b >= 0
end
```

**Notes**
- This is O(P²) in the number of `#` points. It's very fast on sparse grids. If the grid is dense, loop over `(x0, y0, a, b)` bounded by the grid size instead, which is O(P · size²) but never touches empty cells.
- Parallelism (`Task.async_stream`) is no longer needed, but if you want it, chunk `list` for the outer generator and sum the partial counts.
- Smaller cleanups in your original: `Enum.count(& &1)` instead of `Enum.count(fn x -> x == true end)`, the `@spec`s are off (`fun()` for `rotation`, `charlist()` for a string input), and the `IO.inspect` calls inside the pipeline would be better removed or put behind a debug flag.

If I've misread the puzzle (for example, if the tilted squares are defined differently), send me the rules and I'll adjust the edge check.


# Step-by-step breakdown

## 1. The problem

Given a grid of `.` and `#`, count squares whose four corners are all `#`.
- **Part 1:** only squares with sides parallel to the grid.
- **Part 2:** tilted squares as well.

Here is a tilted square on a 4×4 grid (x goes right, y goes down):

```
     x: 0 1 2 3
y=0     . # . .      corner A = (1,0)
y=1     . . . #      corner B = (3,1)
y=2     # . . .      corner D = (0,2)
y=3     . . # .      corner C = (2,3)
```

To trace it, start at A, go 2 right and 1 down to reach B, then turn 90° and go 1 left and 2 down to reach C, and so on. Every square is "a step, turn 90°, repeat".

## 2. The bounds (what limits the search)

| Bound | Meaning |
|---|---|
| `W`, `H` | Grid width and height. Every corner must be inside it. |
| `P` | Number of `#` cells. Only these can be corners. |
| `(x0, y0)` | The starting corner. |
| `(a, b)` | The first edge, `a` steps across and `b` steps down. `a >= 1`, `b >= 0`. |

`b = 0` means a flat square (part 1). `b > 0` means a tilted one (part 2). The restriction `a >= 1, b >= 0` makes each square get counted once rather than four times (once per corner it could start from).

## 3. Data structures

**Your original:** a lazy `Stream` of lists of atoms.
- `Enum.at` on a list is O(n).
- A `Stream` re-parses everything each time you consume it.
- Every character becomes an atom.

**Proposed:** a `MapSet` of `{x, y}` for `#` cells only.
- "Is this cell a `#`?" is `MapSet.member?/2`, which is effectively O(1).
- It is parsed once.
- Empty cells cost nothing.

## 4. The algorithm, per approach

### A. Your original: slide a window

For each size, slide a size×size window over the grid and check its four corners (or, for tilted squares, the four points on its edges).

- Work: about `W · H · size` windows in total, each with several list lookups.
- Downside: you visit every position, even ones that can't work.

### B. Proposed: pairs of `#` points

1. Pick a `#` as the starting corner, `(x0, y0)`.
2. Pick another `#` as the second corner, `(x1, y1)`.
3. Compute `a = x1 - x0` and `b = y1 - y0`.
4. Skip the pair unless `a > 0` and `b >= 0` (and `b == 0` for part 1).
5. The other two corners are now fixed:
   - third: `(x1 - b, y1 + a)`
   - fourth: `(x0 - b, y0 + a)`
6. If both are in the `MapSet`, count 1.

The "turn 90°" step is `(a, b) → (-b, a)`, which is where the `-b` and `+a` come from.

- Work: `P²` pairs, each with two O(1) lookups.
- Best when `#` is sparse.

### C. Alternative: walk every start and edge (dense grids)

Loop over start and edge directly, and use the grid edges to limit the loops:

```elixir
for y0 <- 0..(h - 1),
    x0 <- 0..(w - 1),
    MapSet.member?(points, {x0, y0}),
    a <- 1..(w - 1 - x0)//1,
    b <- 0..min(x0, h - 1 - y0 - a)//1,
    MapSet.member?(points, {x0 + a, y0 + b}),
    MapSet.member?(points, {x0 + a - b, y0 + b + a}),
    MapSet.member?(points, {x0 - b, y0 + a}),
    reduce: 0 do
  n -> n + 1
end
```

Where those loop limits come from (they keep all four corners inside the grid):

| Corner | Must satisfy | Gives bound |
|---|---|---|
| second `(x0+a, y0+b)` | `x0 + a <= W-1` | `a <= W-1-x0` |
| fourth `(x0-b, y0+a)` | `x0 - b >= 0` | `b <= x0` |
| third `(x0+a-b, y0+a+b)` | `y0 + a + b <= H-1` | `b <= H-1-y0-a` |

(For part 1, use `b = 0` only.)

- Work: roughly `P · W · H` at worst, but it never visits an impossible square.
- Best when `#` is dense.

## 5. Which to choose

| Situation | Use |
|---|---|
| Few `#` cells | B |
| Mostly `#` | C |
| Not sure | B, then time it |

Both use the same idea: **pick a corner and an edge, and the rest of the square is forced**, so you only do lookups instead of scanning windows.