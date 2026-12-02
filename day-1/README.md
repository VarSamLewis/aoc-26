# Day 1

```sh
cd day-1
nix develop            # enter the Elixir shell
```

## Compile and run

Compile both approaches:

```sh
elixirc approach_1.ex approach_2.ex
```

Run the compiled modules:

```sh
elixir -pa . -e 'IO.inspect(Solver1.run("input_1.txt"))'
elixir -pa . -e 'IO.inspect(Solver2.run("input_1.txt"))'
```

Or compile and run one at a time:

```sh
elixirc approach_1.ex
elixir -pa . -e 'IO.inspect(Solver1.run("input_1.txt"))'

elixirc approach_2.ex
elixir -pa . -e 'IO.inspect(Solver2.run("input_1.txt"))'
```

`elixirc` produces `.beam` files. `elixir -pa .` loads them from the current directory.
