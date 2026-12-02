result = 
  "input_1.txt"
  |> File.stream!()
  |> Stream.map(&String.trim_trailing(&1, "\n"))
  |> Enum.frequencies()
  |> Enum.sort_by(fn {_value, freq} -> freq end, :desc)
  |> Enum.take(3)
  |> Enum.map(fn {value, _freq} -> String.to_integer(value) end)
  |> Enum.product()

IO.inspect(result)

