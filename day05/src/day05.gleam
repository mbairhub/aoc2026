import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

pub type Button {
  Append(value: Int)
  Multiply(value: Int)
  Divide(value: Int)
  Replace(from: String, to: String)
  Octal
  Backspace
}

pub fn parse(text: String) -> List(Button) {
  text
  |> string.split(" ")
  |> list.filter_map(parse_button)
}

fn parse_button(raw: String) -> Result(Button, Nil) {
  case string.trim(raw) {
    "" -> Error(Nil)
    "[" <> rest -> parse_inner(string.drop_end(rest, 1))
    _ -> Error(Nil)
  }
}

fn parse_inner(inner: String) -> Result(Button, Nil) {
  case inner {
    "bksp" -> Ok(Backspace)
    "oct" -> Ok(Octal)
    "*" <> n -> int.parse(n) |> result.map(Multiply)
    "/" <> n -> int.parse(n) |> result.map(Divide)
    other ->
      case string.split_once(other, "->") {
        Ok(#(from, to)) -> Ok(Replace(from, to))
        Error(Nil) -> int.parse(other) |> result.map(Append)
      }
  }
}

pub fn press(value: Int, button: Button) -> Int {
  case button {
    Append(n) ->
      case value {
        0 -> n
        _ -> value * pow10(decimal_digits(n)) + n
      }
    Multiply(n) -> value * n
    Divide(n) -> value / n
    Backspace ->
      case value < 10 {
        True -> 0
        False -> value / 10
      }
    Octal -> octal(value)
    Replace(from, to) ->
      value
      |> int.to_string
      |> string.replace(from, to)
      |> parse_digits
  }
}

pub fn reachable(buttons: List(Button), max_presses: Int) -> set.Set(Int) {
  by_depth(buttons, max_presses, set.from_list([0]), [0])
}

fn by_depth(
  buttons: List(Button),
  remaining: Int,
  reached: set.Set(Int),
  frontier: List(Int),
) -> set.Set(Int) {
  case remaining {
    0 -> reached
    _ -> {
      let #(reached, frontier) = expand(press, buttons, reached, frontier, [])
      by_depth(buttons, remaining - 1, reached, frontier)
    }
  }
}

pub fn reachable_limited(buttons: List(Button), limit: Int) -> set.Set(Int) {
  let step = fn(value: Int, button: Button) {
    let next = press(value, button)
    case next > limit {
      True -> value
      False -> next
    }
  }
  until_stuck(step, buttons, set.from_list([0]), [0])
}

fn until_stuck(
  step: fn(Int, Button) -> Int,
  buttons: List(Button),
  reached: set.Set(Int),
  frontier: List(Int),
) -> set.Set(Int) {
  case frontier {
    [] -> reached
    _ -> {
      let #(reached, frontier) = expand(step, buttons, reached, frontier, [])
      until_stuck(step, buttons, reached, frontier)
    }
  }
}

fn expand(
  step: fn(Int, Button) -> Int,
  buttons: List(Button),
  reached: set.Set(Int),
  frontier: List(Int),
  fresh: List(Int),
) -> #(set.Set(Int), List(Int)) {
  case frontier {
    [] -> #(reached, list.reverse(fresh))
    [value, ..rest] -> {
      let #(reached, fresh) =
        list.fold(buttons, #(reached, fresh), fn(acc, button) {
          let #(reached, fresh) = acc
          let next = step(value, button)
          case set.contains(reached, next) {
            True -> acc
            False -> #(set.insert(reached, next), [next, ..fresh])
          }
        })
      expand(step, buttons, reached, rest, fresh)
    }
  }
}

fn parse_digits(digits: String) -> Int {
  case int.parse(digits) {
    Ok(value) -> value
    Error(Nil) -> 0
  }
}

fn decimal_digits(n: Int) -> Int {
  case n < 10 {
    True -> 1
    False -> 1 + decimal_digits(n / 10)
  }
}

fn pow10(n: Int) -> Int {
  case n {
    0 -> 1
    _ -> 10 * pow10(n - 1)
  }
}

fn octal(value: Int) -> Int {
  case value {
    0 -> 0
    _ -> do_octal(value, 0, 1)
  }
}

fn do_octal(value: Int, acc: Int, place: Int) -> Int {
  case value {
    0 -> acc
    _ -> do_octal(value / 8, acc + place * { value % 8 }, place * 10)
  }
}
