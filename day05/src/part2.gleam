import day05
import gleam/bit_array
import gleam/int
import gleam/io
import gleam/list
import gleam/set

@external(erlang, "day05_ffi", "read_file")
fn read_file(path: String) -> Result(BitArray, Nil)

@external(erlang, "day05_ffi", "get_args")
fn get_args() -> List(String)

pub fn main() -> Nil {
  let path = case get_args() {
    [first, ..] -> first
    _ -> "input.txt"
  }
  let assert Ok(content) = read_file(path)
  let assert Ok(text) = bit_array.to_string(content)

  let total =
    text
    |> day05.parse
    |> day05.reachable_limited(9999)
    |> set.to_list
    |> list.fold(0, fn(sum, value) { sum + value })

  io.println(int.to_string(total))
}
