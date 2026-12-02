defmodule Solver2 do
  def run(path \\ "input_1.txt") do
    table = :ets.new(:counts, [:set, :private])

    try do
      path
      |> File.read!()
      |> :binary.split("\n", [:global, :trim_all])
      |> Enum.each(fn bin ->
        n = :erlang.binary_to_integer(bin)
        :ets.update_counter(table, n, {2, 1}, {n, 0})
      end)

      {t1, t2, t3} =
        :ets.foldl(
          fn {val, freq}, {t1, t2, t3} ->
            cond do
              freq > elem(t1, 1) -> {{val, freq}, t1, t2}
              freq > elem(t2, 1) -> {t1, {val, freq}, t2}
              freq > elem(t3, 1) -> {t1, t2, {val, freq}}
              true -> {t1, t2, t3}
            end
          end,
          {{0, 0}, {0, 0}, {0, 0}},
          table
        )

      elem(t1, 0) * elem(t2, 0) * elem(t3, 0)
    after
      :ets.delete(table)
    end
  end
end
